BEGIN;

INSERT INTO bundle_templates (code, name, description, priority, active)
VALUES (
  'backline_basic',
  'Базовый бэклайн',
  'Барабанная установка, гитарный и басовый усилители. Состав и стоимость уточняются по райдеру.',
  100,
  true
)
ON CONFLICT (code) DO NOTHING;

INSERT INTO bundle_template_items (
  bundle_template_id, role_code, role_name, catalog_item_id, base_quantity, sort_order
)
SELECT bundle.id, entry.role_code, entry.role_name,
       (SELECT id FROM catalog_items WHERE item_id = entry.item_id), 1, entry.sort_order
FROM bundle_templates AS bundle
CROSS JOIN (VALUES
  ('drums', 'Барабанная установка', 'BAC-TAMA-STARCLASSIC', 10),
  ('guitar_amp', 'Гитарный усилитель', 'BAC-FENDER-TWIN-AMP', 20),
  ('bass_amp', 'Басовый усилитель', 'BAC-AMPEG-BA210-2-10', 30)
) AS entry(role_code, role_name, item_id, sort_order)
WHERE bundle.code = 'backline_basic'
ON CONFLICT (bundle_template_id, role_code) DO NOTHING;

COMMIT;
