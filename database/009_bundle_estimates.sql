BEGIN;

ALTER TABLE estimates ADD COLUMN website_request_id uuid UNIQUE;

CREATE TABLE website_estimate_requests (
  id uuid PRIMARY KEY,
  payload jsonb NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE FUNCTION insert_bundle_estimate_items() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  IF NOT (NEW.parsed_request ? 'bundleItems') THEN
    RETURN NEW;
  END IF;

  INSERT INTO estimate_items (
    estimate_id, catalog_item_id, role_code, item_name_snapshot, item_id_snapshot,
    quantity, unit_snapshot, unit_price_rub, duration_multiplier, billing_mode,
    uses_rental_coefficients, selection_reason, warnings, sort_order
  )
  SELECT NEW.id, i.catalog_item_id, i.role_code, i.item_name_snapshot, i.item_id_snapshot,
    i.quantity, i.unit_snapshot, i.unit_price_rub, i.duration_multiplier, i.billing_mode,
    i.uses_rental_coefficients, i.selection_reason, i.warnings, i.sort_order
  FROM jsonb_populate_recordset(NULL::estimate_items, NEW.parsed_request->'bundleItems') AS i;

  UPDATE estimates SET
    parsed_request = parsed_request - 'bundleItems',
    subtotal_rub = totals.subtotal,
    total_rub = greatest(0, totals.subtotal - NEW.discount_rub)
  FROM (
    SELECT coalesce(sum(line_total_rub), 0) AS subtotal
    FROM estimate_items WHERE estimate_id = NEW.id
  ) totals
  WHERE id = NEW.id;

  RETURN NEW;
END;
$$;

CREATE TRIGGER estimates_insert_bundle_items
  AFTER INSERT ON estimates
  FOR EACH ROW EXECUTE FUNCTION insert_bundle_estimate_items();

COMMIT;
