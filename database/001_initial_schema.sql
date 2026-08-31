BEGIN;

CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TYPE catalog_item_type AS ENUM (
  'equipment',
  'kit',
  'consumable',
  'personnel',
  'transport',
  'delivery',
  'service'
);

CREATE TYPE price_unit AS ENUM (
  'item_day',
  'shift',
  'hour',
  'kilometer',
  'trip',
  'fixed'
);

CREATE TYPE quantity_mode AS ENUM (
  'fixed',
  'per_guests',
  'per_area',
  'per_stage',
  'manual'
);

CREATE TYPE estimate_status AS ENUM (
  'draft',
  'calculated',
  'manager_review',
  'approved',
  'rejected',
  'expired'
);

CREATE TYPE import_status AS ENUM ('running', 'completed', 'failed');

CREATE TABLE categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE,
  name text NOT NULL,
  parent_id uuid REFERENCES categories(id) ON DELETE RESTRICT,
  sort_order integer NOT NULL DEFAULT 100,
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (code = lower(code)),
  CHECK (sort_order >= 0)
);

CREATE TABLE import_batches (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  source_filename text NOT NULL,
  source_checksum text,
  status import_status NOT NULL DEFAULT 'running',
  rows_total integer NOT NULL DEFAULT 0,
  rows_inserted integer NOT NULL DEFAULT 0,
  rows_updated integer NOT NULL DEFAULT 0,
  rows_skipped integer NOT NULL DEFAULT 0,
  error_message text,
  created_at timestamptz NOT NULL DEFAULT now(),
  completed_at timestamptz,
  CHECK (rows_total >= 0 AND rows_inserted >= 0 AND rows_updated >= 0 AND rows_skipped >= 0)
);

CREATE TABLE catalog_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  item_id text NOT NULL UNIQUE,
  active boolean NOT NULL DEFAULT true,
  item_type catalog_item_type NOT NULL DEFAULT 'equipment',
  category_id uuid NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
  subcategory text,
  brand text,
  model text,
  name text NOT NULL,
  description text,
  system_family text,
  compatibility_group text,
  use_tags text[] NOT NULL DEFAULT '{}',
  available_count numeric(12,3),
  stock_unit text NOT NULL DEFAULT 'шт',
  rental_price_day1_rub numeric(12,2) NOT NULL DEFAULT 0,
  rental_price_next_day_rub numeric(12,2),
  billing_unit price_unit NOT NULL DEFAULT 'item_day',
  spec_summary text,
  original_name text,
  source_row integer,
  normalization_status text,
  source_url text,
  imported_from uuid REFERENCES import_batches(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (length(btrim(item_id)) > 0),
  CHECK (length(btrim(name)) > 0),
  CHECK (available_count IS NULL OR available_count >= 0),
  CHECK (rental_price_day1_rub >= 0),
  CHECK (rental_price_next_day_rub IS NULL OR rental_price_next_day_rub >= 0),
  CHECK (
    (item_type IN ('equipment', 'kit', 'consumable') AND available_count IS NOT NULL)
    OR item_type NOT IN ('equipment', 'kit', 'consumable')
  )
);

COMMENT ON COLUMN catalog_items.item_id IS 'Stable identifier from Excel; used for idempotent upsert.';
COMMENT ON COLUMN catalog_items.available_count IS 'Total stock currently available for selection. NULL means capacity is managed manually.';
COMMENT ON COLUMN catalog_items.rental_price_day1_rub IS 'Price for one billing unit for the first day/shift/trip.';

CREATE TABLE alternative_groups (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE,
  name text NOT NULL,
  description text,
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (code = lower(code))
);

CREATE TABLE alternative_group_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  alternative_group_id uuid NOT NULL REFERENCES alternative_groups(id) ON DELETE CASCADE,
  catalog_item_id uuid NOT NULL REFERENCES catalog_items(id) ON DELETE CASCADE,
  priority integer NOT NULL DEFAULT 100,
  quantity_multiplier numeric(10,3) NOT NULL DEFAULT 1,
  active boolean NOT NULL DEFAULT true,
  notes text,
  UNIQUE (alternative_group_id, catalog_item_id),
  CHECK (priority >= 0),
  CHECK (quantity_multiplier > 0)
);

CREATE TABLE bundle_templates (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE,
  name text NOT NULL,
  description text,
  event_type text,
  venue_type text,
  guests_min integer,
  guests_max integer,
  budget_min_rub numeric(12,2),
  budget_max_rub numeric(12,2),
  priority integer NOT NULL DEFAULT 100,
  active boolean NOT NULL DEFAULT true,
  version integer NOT NULL DEFAULT 1,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (code = lower(code)),
  CHECK (guests_min IS NULL OR guests_min >= 0),
  CHECK (guests_max IS NULL OR guests_max >= 0),
  CHECK (guests_min IS NULL OR guests_max IS NULL OR guests_min <= guests_max),
  CHECK (budget_min_rub IS NULL OR budget_min_rub >= 0),
  CHECK (budget_max_rub IS NULL OR budget_max_rub >= 0),
  CHECK (budget_min_rub IS NULL OR budget_max_rub IS NULL OR budget_min_rub <= budget_max_rub),
  CHECK (priority >= 0),
  CHECK (version > 0)
);

CREATE TABLE bundle_template_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  bundle_template_id uuid NOT NULL REFERENCES bundle_templates(id) ON DELETE CASCADE,
  role_code text NOT NULL,
  role_name text NOT NULL,
  catalog_item_id uuid REFERENCES catalog_items(id) ON DELETE RESTRICT,
  alternative_group_id uuid REFERENCES alternative_groups(id) ON DELETE RESTRICT,
  quantity_mode quantity_mode NOT NULL DEFAULT 'fixed',
  base_quantity numeric(12,3) NOT NULL DEFAULT 1,
  quantity_per_step numeric(12,3),
  step_size numeric(12,3),
  min_quantity numeric(12,3),
  max_quantity numeric(12,3),
  required boolean NOT NULL DEFAULT true,
  allow_manager_override boolean NOT NULL DEFAULT true,
  sort_order integer NOT NULL DEFAULT 100,
  notes text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (bundle_template_id, role_code),
  CHECK (role_code = lower(role_code)),
  CHECK ((catalog_item_id IS NOT NULL) <> (alternative_group_id IS NOT NULL)),
  CHECK (base_quantity >= 0),
  CHECK (quantity_per_step IS NULL OR quantity_per_step >= 0),
  CHECK (step_size IS NULL OR step_size > 0),
  CHECK (min_quantity IS NULL OR min_quantity >= 0),
  CHECK (max_quantity IS NULL OR max_quantity >= 0),
  CHECK (min_quantity IS NULL OR max_quantity IS NULL OR min_quantity <= max_quantity),
  CHECK (
    quantity_mode IN ('fixed', 'manual')
    OR (quantity_per_step IS NOT NULL AND step_size IS NOT NULL)
  ),
  CHECK (sort_order >= 0)
);

CREATE TABLE selection_rules (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE,
  name text NOT NULL,
  description text,
  priority integer NOT NULL DEFAULT 100,
  active boolean NOT NULL DEFAULT true,
  stop_processing boolean NOT NULL DEFAULT false,
  conditions jsonb NOT NULL DEFAULT '{}'::jsonb,
  actions jsonb NOT NULL DEFAULT '[]'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (code = lower(code)),
  CHECK (priority >= 0),
  CHECK (jsonb_typeof(conditions) = 'object'),
  CHECK (jsonb_typeof(actions) = 'array')
);

COMMENT ON COLUMN selection_rules.conditions IS 'Machine-readable predicates, e.g. {"venue_type":"outdoor","guests":{"gte":300}}.';
COMMENT ON COLUMN selection_rules.actions IS 'Ordered actions, e.g. [{"type":"add_role","alternative_group":"audio_delay","quantity":2}].';

CREATE TABLE item_dependencies (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  source_item_id uuid NOT NULL REFERENCES catalog_items(id) ON DELETE CASCADE,
  dependency_item_id uuid REFERENCES catalog_items(id) ON DELETE CASCADE,
  dependency_alternative_group_id uuid REFERENCES alternative_groups(id) ON DELETE CASCADE,
  quantity_per_source numeric(12,3) NOT NULL DEFAULT 1,
  required boolean NOT NULL DEFAULT true,
  notes text,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK ((dependency_item_id IS NOT NULL) <> (dependency_alternative_group_id IS NOT NULL)),
  CHECK (source_item_id <> dependency_item_id),
  CHECK (quantity_per_source > 0)
);

CREATE TABLE estimates (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  public_id text NOT NULL UNIQUE DEFAULT ('EST-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 10))),
  status estimate_status NOT NULL DEFAULT 'draft',
  customer_name text,
  customer_email text,
  customer_phone text,
  original_request text NOT NULL,
  parsed_request jsonb NOT NULL DEFAULT '{}'::jsonb,
  event_date date,
  event_type text,
  venue_type text,
  guests_count integer,
  duration_days integer NOT NULL DEFAULT 1,
  budget_rub numeric(12,2),
  selected_bundle_id uuid REFERENCES bundle_templates(id) ON DELETE SET NULL,
  subtotal_rub numeric(12,2) NOT NULL DEFAULT 0,
  discount_rub numeric(12,2) NOT NULL DEFAULT 0,
  total_rub numeric(12,2) NOT NULL DEFAULT 0,
  warnings jsonb NOT NULL DEFAULT '[]'::jsonb,
  missing_requirements jsonb NOT NULL DEFAULT '[]'::jsonb,
  manager_notes text,
  model_provider text,
  model_name text,
  model_usage jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (length(btrim(original_request)) > 0),
  CHECK (guests_count IS NULL OR guests_count >= 0),
  CHECK (duration_days > 0),
  CHECK (budget_rub IS NULL OR budget_rub >= 0),
  CHECK (subtotal_rub >= 0),
  CHECK (discount_rub >= 0),
  CHECK (total_rub >= 0),
  CHECK (jsonb_typeof(parsed_request) = 'object'),
  CHECK (jsonb_typeof(warnings) = 'array'),
  CHECK (jsonb_typeof(missing_requirements) = 'array')
);

CREATE TABLE estimate_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  estimate_id uuid NOT NULL REFERENCES estimates(id) ON DELETE CASCADE,
  catalog_item_id uuid REFERENCES catalog_items(id) ON DELETE SET NULL,
  source_bundle_item_id uuid REFERENCES bundle_template_items(id) ON DELETE SET NULL,
  role_code text,
  item_name_snapshot text NOT NULL,
  item_id_snapshot text,
  quantity numeric(12,3) NOT NULL,
  unit_snapshot text NOT NULL,
  unit_price_rub numeric(12,2) NOT NULL,
  duration_multiplier numeric(10,3) NOT NULL DEFAULT 1,
  line_total_rub numeric(12,2) GENERATED ALWAYS AS
    (round(quantity * unit_price_rub * duration_multiplier, 2)) STORED,
  is_manual boolean NOT NULL DEFAULT false,
  selection_reason text,
  warnings jsonb NOT NULL DEFAULT '[]'::jsonb,
  sort_order integer NOT NULL DEFAULT 100,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (quantity > 0),
  CHECK (unit_price_rub >= 0),
  CHECK (duration_multiplier > 0),
  CHECK (jsonb_typeof(warnings) = 'array'),
  CHECK (sort_order >= 0)
);

CREATE TABLE inventory_reservations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  estimate_id uuid NOT NULL REFERENCES estimates(id) ON DELETE CASCADE,
  catalog_item_id uuid NOT NULL REFERENCES catalog_items(id) ON DELETE RESTRICT,
  starts_at timestamptz NOT NULL,
  ends_at timestamptz NOT NULL,
  quantity numeric(12,3) NOT NULL,
  active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (ends_at > starts_at),
  CHECK (quantity > 0)
);

CREATE INDEX catalog_items_active_category_idx ON catalog_items (category_id, subcategory) WHERE active;
CREATE INDEX catalog_items_item_type_idx ON catalog_items (item_type) WHERE active;
CREATE INDEX catalog_items_compatibility_group_idx ON catalog_items (compatibility_group) WHERE active;
CREATE INDEX catalog_items_use_tags_gin_idx ON catalog_items USING gin (use_tags);
CREATE INDEX alternative_group_items_priority_idx ON alternative_group_items (alternative_group_id, priority) WHERE active;
CREATE INDEX bundle_templates_match_idx ON bundle_templates (event_type, venue_type, guests_min, guests_max, priority) WHERE active;
CREATE INDEX bundle_template_items_bundle_sort_idx ON bundle_template_items (bundle_template_id, sort_order);
CREATE INDEX selection_rules_priority_idx ON selection_rules (priority) WHERE active;
CREATE INDEX selection_rules_conditions_gin_idx ON selection_rules USING gin (conditions);
CREATE INDEX estimates_created_at_idx ON estimates (created_at DESC);
CREATE INDEX estimates_status_idx ON estimates (status, created_at DESC);
CREATE INDEX estimate_items_estimate_idx ON estimate_items (estimate_id, sort_order);
CREATE INDEX inventory_reservations_lookup_idx ON inventory_reservations (catalog_item_id, starts_at, ends_at) WHERE active;

CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE TRIGGER categories_set_updated_at
BEFORE UPDATE ON categories
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER catalog_items_set_updated_at
BEFORE UPDATE ON catalog_items
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER alternative_groups_set_updated_at
BEFORE UPDATE ON alternative_groups
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER bundle_templates_set_updated_at
BEFORE UPDATE ON bundle_templates
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER bundle_template_items_set_updated_at
BEFORE UPDATE ON bundle_template_items
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER selection_rules_set_updated_at
BEFORE UPDATE ON selection_rules
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER estimates_set_updated_at
BEFORE UPDATE ON estimates
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER estimate_items_set_updated_at
BEFORE UPDATE ON estimate_items
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER inventory_reservations_set_updated_at
BEFORE UPDATE ON inventory_reservations
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

COMMIT;
