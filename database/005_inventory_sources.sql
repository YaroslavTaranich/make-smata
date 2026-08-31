BEGIN;

DO $$ BEGIN
  CREATE TYPE stock_source_type AS ENUM ('own', 'partner');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE stock_assignment_status AS ENUM ('unconfirmed', 'confirmed');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE stock_availability_status AS ENUM ('available', 'on_request', 'unavailable');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE stock_price_basis AS ENUM ('day1', 'shift', 'unit', 'km', 'person');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

ALTER TABLE catalog_items ADD COLUMN IF NOT EXISTS review_note text;

CREATE TABLE IF NOT EXISTS partners (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  partner_id text NOT NULL UNIQUE,
  name text NOT NULL,
  active boolean NOT NULL DEFAULT true,
  selection_rank integer NOT NULL DEFAULT 100,
  contact_person text,
  phone text,
  email text,
  notes text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (length(btrim(partner_id)) > 0),
  CHECK (length(btrim(name)) > 0),
  CHECK (selection_rank >= 0)
);

CREATE TABLE IF NOT EXISTS stock_sources (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  source_id text NOT NULL UNIQUE,
  catalog_item_id uuid NOT NULL REFERENCES catalog_items(id) ON DELETE CASCADE,
  source_type stock_source_type NOT NULL,
  source_assignment_status stock_assignment_status NOT NULL DEFAULT 'unconfirmed',
  partner_id uuid REFERENCES partners(id) ON DELETE RESTRICT,
  source_name text NOT NULL,
  available_count numeric(12,3) NOT NULL DEFAULT 0,
  stock_unit text NOT NULL DEFAULT 'шт',
  availability_status stock_availability_status NOT NULL DEFAULT 'available',
  base_price_rub numeric(12,2) NOT NULL DEFAULT 0,
  price_basis stock_price_basis NOT NULL DEFAULT 'day1',
  selection_rank integer NOT NULL DEFAULT 10,
  active boolean NOT NULL DEFAULT true,
  last_confirmed_on date,
  notes text,
  imported_from uuid REFERENCES import_batches(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE NULLS NOT DISTINCT (catalog_item_id, partner_id),
  CHECK (length(btrim(source_id)) > 0),
  CHECK (length(btrim(source_name)) > 0),
  CHECK (available_count >= 0),
  CHECK (base_price_rub >= 0),
  CHECK (selection_rank >= 0),
  CHECK (
    (source_type = 'own' AND partner_id IS NULL)
    OR (source_type = 'partner' AND partner_id IS NOT NULL)
  )
);

CREATE INDEX IF NOT EXISTS stock_sources_catalog_item_idx
  ON stock_sources (catalog_item_id);
CREATE INDEX IF NOT EXISTS stock_sources_selection_idx
  ON stock_sources (catalog_item_id, active, source_assignment_status, availability_status, selection_rank);
CREATE INDEX IF NOT EXISTS stock_sources_partner_idx
  ON stock_sources (partner_id) WHERE partner_id IS NOT NULL;

DROP TRIGGER IF EXISTS partners_set_updated_at ON partners;
CREATE TRIGGER partners_set_updated_at
BEFORE UPDATE ON partners
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

DROP TRIGGER IF EXISTS stock_sources_set_updated_at ON stock_sources;
CREATE TRIGGER stock_sources_set_updated_at
BEFORE UPDATE ON stock_sources
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE OR REPLACE FUNCTION refresh_catalog_item_availability(target_catalog_item_id uuid)
RETURNS void
LANGUAGE plpgsql
AS $$
DECLARE
  total_available numeric(12,3);
  preferred_price numeric(12,2);
  preferred_unit text;
BEGIN
  SELECT
    COALESCE(sum(available_count), 0),
    (array_agg(base_price_rub ORDER BY selection_rank, base_price_rub, source_id))[1],
    (array_agg(stock_unit ORDER BY selection_rank, base_price_rub, source_id))[1]
  INTO total_available, preferred_price, preferred_unit
  FROM stock_sources
  WHERE catalog_item_id = target_catalog_item_id
    AND active
    AND source_assignment_status = 'confirmed'
    AND availability_status = 'available'
    AND available_count > 0;

  UPDATE catalog_items
  SET available_count = total_available,
      rental_price_day1_rub = COALESCE(preferred_price, rental_price_day1_rub),
      stock_unit = COALESCE(preferred_unit, stock_unit),
      updated_at = now()
  WHERE id = target_catalog_item_id;
END;
$$;

CREATE OR REPLACE FUNCTION refresh_catalog_item_availability_trigger()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF TG_OP IN ('UPDATE', 'DELETE') THEN
    PERFORM refresh_catalog_item_availability(OLD.catalog_item_id);
  END IF;
  IF TG_OP IN ('INSERT', 'UPDATE')
     AND (TG_OP = 'INSERT' OR NEW.catalog_item_id IS DISTINCT FROM OLD.catalog_item_id) THEN
    PERFORM refresh_catalog_item_availability(NEW.catalog_item_id);
  END IF;
  RETURN COALESCE(NEW, OLD);
END;
$$;

DROP TRIGGER IF EXISTS stock_sources_refresh_catalog_item ON stock_sources;
CREATE TRIGGER stock_sources_refresh_catalog_item
AFTER INSERT OR UPDATE OR DELETE ON stock_sources
FOR EACH ROW EXECUTE FUNCTION refresh_catalog_item_availability_trigger();

COMMENT ON TABLE partners IS 'Rental partners whose stock can supplement the company warehouse.';
COMMENT ON TABLE stock_sources IS 'Own and partner availability and prices. Lower selection_rank is offered first.';
COMMENT ON COLUMN partners.selection_rank IS 'Default partner priority. Lower numbers are selected earlier.';
COMMENT ON COLUMN stock_sources.selection_rank IS 'Source priority. Own stock is normally 10; partners are 100 or greater.';
COMMENT ON COLUMN catalog_items.available_count IS 'Automatically aggregated from confirmed and available stock_sources.';
COMMENT ON COLUMN catalog_items.rental_price_day1_rub IS 'Automatically copied from the first selectable stock source for backward compatibility.';

COMMIT;
