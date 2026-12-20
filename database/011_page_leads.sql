BEGIN;

-- All rows created before this migration came from published proposals.
ALTER TABLE website_estimate_requests
  ADD COLUMN form_variant text NOT NULL DEFAULT 'proposal'
    CHECK (form_variant IN ('proposal', 'short', 'extended')),
  ADD COLUMN status text CHECK (status IN ('new', 'in_progress', 'closed')),
  ADD COLUMN manager_notes text,
  ADD COLUMN updated_at timestamptz,
  ADD COLUMN bundle_status text NOT NULL DEFAULT 'published'
    CHECK (bundle_status IN ('published', 'none', 'captured', 'unavailable', 'empty')),
  ADD COLUMN bundle_snapshot jsonb,
  ADD COLUMN captured_at timestamptz;

-- Historical rows have no known manager status. Keep their original JSON intact.
ALTER TABLE website_estimate_requests ALTER COLUMN status SET DEFAULT 'new';
ALTER TABLE website_estimate_requests ALTER COLUMN updated_at SET DEFAULT now();
CREATE TRIGGER website_requests_updated_at
  BEFORE UPDATE ON website_estimate_requests
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE INDEX website_requests_created_idx ON website_estimate_requests (created_at DESC, id);
CREATE INDEX website_requests_status_idx ON website_estimate_requests (status, created_at DESC, id);

-- Read template and items in one statement so they share a database snapshot.
-- An unavailable template must not prevent storing the submitted contact.
CREATE FUNCTION capture_page_bundle() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  IF NEW.payload->>'bundleId' IS NULL THEN
    NEW.bundle_status := 'none';
    RETURN NEW;
  END IF;

  SELECT jsonb_build_object(
    'id', b.id, 'code', b.code, 'name', b.name, 'version', b.version,
    'event_type', b.event_type, 'description', b.description,
    'guests_min', b.guests_min, 'guests_max', b.guests_max,
    'items', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'roleCode', i.role_code, 'roleName', i.role_name,
        'catalogItemId', i.catalog_item_id, 'alternativeGroupId', i.alternative_group_id,
        'baseQuantity', i.base_quantity, 'quantityMode', i.quantity_mode,
        'stepSize', i.step_size, 'quantityPerStep', i.quantity_per_step,
        'minQuantity', i.min_quantity, 'maxQuantity', i.max_quantity,
        'required', i.required, 'sortOrder', i.sort_order
      ) ORDER BY i.sort_order, i.role_code)
      FROM bundle_template_items i WHERE i.bundle_template_id = b.id
    ), '[]'::jsonb)
  ) INTO NEW.bundle_snapshot
  FROM bundle_templates b
  WHERE b.id = (NEW.payload->>'bundleId')::uuid AND b.active;

  IF NOT FOUND THEN
    NEW.bundle_status := 'unavailable';
  ELSE
    NEW.captured_at := now();
    NEW.bundle_status := CASE WHEN NEW.bundle_snapshot->'items' = '[]'::jsonb
      THEN 'empty' ELSE 'captured' END;
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER website_requests_capture_bundle
  BEFORE INSERT ON website_estimate_requests
  FOR EACH ROW WHEN (NEW.form_variant <> 'proposal')
  EXECUTE FUNCTION capture_page_bundle();

CREATE TABLE website_lead_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  lead_id uuid NOT NULL REFERENCES website_estimate_requests(id) ON DELETE CASCADE,
  event_type text NOT NULL DEFAULT 'lead_received',
  created_at timestamptz NOT NULL DEFAULT now(),
  attempts integer NOT NULL DEFAULT 0 CHECK (attempts >= 0),
  next_attempt_at timestamptz DEFAULT now(),
  sent_at timestamptz,
  UNIQUE (lead_id, event_type)
);

CREATE INDEX website_lead_events_pending_idx ON website_lead_events (next_attempt_at)
  WHERE sent_at IS NULL;

CREATE FUNCTION enqueue_website_lead() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO website_lead_events (lead_id) VALUES (NEW.id);
  RETURN NEW;
END;
$$;

CREATE TRIGGER website_requests_enqueue
  AFTER INSERT ON website_estimate_requests
  FOR EACH ROW EXECUTE FUNCTION enqueue_website_lead();

COMMIT;
