BEGIN;

ALTER TABLE catalog_items
  ADD COLUMN IF NOT EXISTS uses_rental_coefficients boolean NOT NULL DEFAULT true;

ALTER TABLE estimate_items
  ADD COLUMN IF NOT EXISTS uses_rental_coefficients boolean NOT NULL DEFAULT true;

UPDATE catalog_items ci
SET uses_rental_coefficients = c.code NOT IN ('transport', 'personnel', 'consumable')
FROM categories c
WHERE c.id = ci.category_id;

UPDATE estimate_items ei
SET uses_rental_coefficients = ci.uses_rental_coefficients
FROM catalog_items ci
WHERE ci.id = ei.catalog_item_id;

UPDATE estimate_items ei
SET duration_multiplier = CASE
  WHEN ei.billing_mode = 'person_shift' THEN ei.duration_multiplier
  WHEN NOT ei.uses_rental_coefficients THEN 1
  WHEN e.duration_days <= 1 THEN 1
  WHEN e.duration_days = 2 THEN 1.6
  WHEN e.duration_days = 3 THEN 2.1
  ELSE 2.1 + (e.duration_days - 3) * 0.4
END
FROM estimates e
WHERE e.id = ei.estimate_id;

COMMENT ON COLUMN catalog_items.uses_rental_coefficients IS 'Apply rental scale: day 1 = 1.0, day 2 = 0.6, day 3 = 0.5, each later day = 0.4.';
COMMENT ON COLUMN estimate_items.uses_rental_coefficients IS 'Snapshot of whether multi-day rental coefficients apply to this estimate line.';

COMMIT;
