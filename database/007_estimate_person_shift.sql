BEGIN;

ALTER TABLE catalog_items
  ADD COLUMN IF NOT EXISTS estimate_billing_mode text NOT NULL DEFAULT 'standard';

ALTER TABLE estimate_items
  ADD COLUMN IF NOT EXISTS billing_mode text NOT NULL DEFAULT 'standard';

DO $$ BEGIN
  ALTER TABLE catalog_items
    ADD CONSTRAINT catalog_items_estimate_billing_mode_check
    CHECK (estimate_billing_mode IN ('standard', 'person_shift'));
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  ALTER TABLE estimate_items
    ADD CONSTRAINT estimate_items_billing_mode_check
    CHECK (billing_mode IN ('standard', 'person_shift'));
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

UPDATE catalog_items item
SET estimate_billing_mode = 'person_shift', updated_at = now()
FROM categories category
WHERE category.id = item.category_id
  AND category.code = 'personnel'
  AND item.subcategory = 'crew_service'
  AND (
    item.name ILIKE '%техник%'
    OR item.name ILIKE '%инженер%'
    OR item.name ILIKE '%оператор%'
    OR item.name ILIKE '%художник%'
  );

UPDATE estimate_items estimate_item
SET billing_mode = catalog_item.estimate_billing_mode,
    updated_at = now()
FROM catalog_items catalog_item
WHERE catalog_item.id = estimate_item.catalog_item_id;

COMMENT ON COLUMN catalog_items.estimate_billing_mode IS 'standard uses estimate duration; person_shift uses quantity as people and duration_multiplier as shifts.';
COMMENT ON COLUMN estimate_items.billing_mode IS 'Snapshot calculation mode. person_shift means people × shifts × rate.';

COMMIT;
