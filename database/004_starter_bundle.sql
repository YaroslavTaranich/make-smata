BEGIN;

INSERT INTO alternative_groups (code, name, description)
VALUES
  ('pa_top_small_medium', 'Основная акустика, малый/средний формат', 'Топы для базовых мероприятий'),
  ('sub_small_medium', 'Сабвуферы, малый/средний формат', 'Сабвуферы для базовых мероприятий'),
  ('digital_mixer_basic', 'Цифровой микшер, базовый', 'Консоли по возрастанию стоимости'),
  ('wireless_handheld_basic', 'Ручной радиомикрофон', 'Готовые радиосистемы с ручным передатчиком'),
  ('moving_wash_basic', 'Wash-приборы', 'Приборы полного движения типа wash'),
  ('moving_spot_basic', 'Spot/Hybrid-приборы', 'Приборы полного движения типа spot/hybrid'),
  ('lighting_console_basic', 'Световая консоль', 'Пуль управления светом')
ON CONFLICT (code) DO NOTHING;

WITH candidates(group_code, item_id, priority) AS (
  VALUES
    ('pa_top_small_medium', 'AUD-NEXO-PS15-R2', 10),
    ('pa_top_small_medium', 'AUD-L-ACOUSTICS-ARCS-WIDE', 20),
    ('pa_top_small_medium', 'AUD-L-ACOUSTICS-ARCS-FOCUS', 30),
    ('sub_small_medium', 'AUD-NEXO-RS15', 10),
    ('sub_small_medium', 'AUD-L-ACOUSTICS-SB18M', 20),
    ('sub_small_medium', 'AUD-L-ACOUSTICS-SB18', 30),
    ('sub_small_medium', 'AUD-D-B-AUDIOTECHNIK-Q-SUB', 40),
    ('digital_mixer_basic', 'AUD-ALLEN-HEATH-QU-24', 10),
    ('digital_mixer_basic', 'AUD-ALLEN-HEATH-SQ-5', 20),
    ('digital_mixer_basic', 'AUD-ALLEN-HEATH-SQ-6', 30),
    ('wireless_handheld_basic', 'AUD-SENNHEISER-EW100G2-E945', 10),
    ('wireless_handheld_basic', 'AUD-SENNHEISER-EW100G2-845', 20),
    ('wireless_handheld_basic', 'AUD-SHURE-PGX-24-58', 30),
    ('wireless_handheld_basic', 'AUD-SHURE-SLX-BETA58', 40),
    ('wireless_handheld_basic', 'AUD-SHURE-QLXD-BETA58', 50),
    ('moving_wash_basic', 'LIG-MARTIN-MAC-101', 10),
    ('moving_wash_basic', 'LIG-MARTIN-MAC-AURA', 20),
    ('moving_wash_basic', 'LIG-ROBE-ROBIN-600-LEDWASH', 30),
    ('moving_wash_basic', 'LIG-MARTIN-MAC-QUANTUM-WASH', 40),
    ('moving_spot_basic', 'LIG-ROBE-POINTE', 10),
    ('moving_spot_basic', 'LIG-MARTIN-MAC-QUANTUM-PROFILE', 20),
    ('moving_spot_basic', 'LIG-MARTIN-MAC-AXIOM-HYBRID', 30),
    ('lighting_console_basic', 'LIG-HIGH-END-SYSTEMS-HEDGEHOG-4', 10),
    ('lighting_console_basic', 'LIG-HIGH-END-SYSTEMS-ROAD-HOG-4', 20),
    ('lighting_console_basic', 'LIG-MA-LIGHTING-GRANDMA2-FULL-SIZE', 30)
)
INSERT INTO alternative_group_items (alternative_group_id, catalog_item_id, priority)
SELECT groups.id, items.id, candidates.priority
FROM candidates
JOIN alternative_groups groups ON groups.code = candidates.group_code
JOIN catalog_items items ON items.item_id = candidates.item_id
ON CONFLICT (alternative_group_id, catalog_item_id) DO NOTHING;

INSERT INTO bundle_templates (
  code, name, description, event_type, venue_type,
  guests_min, guests_max, priority, active
) VALUES (
  'wedding_50_150_dj_basic',
  'Свадьба 50–150 гостей с DJ',
  'Первый тестовый комплект. Состав и приоритеты нужно утвердить менеджеру.',
  'wedding', 'indoor', 50, 150, 10, true
) ON CONFLICT (code) DO NOTHING;

WITH bundle AS (
  SELECT id FROM bundle_templates WHERE code = 'wedding_50_150_dj_basic'
), definitions(role_code, role_name, item_id, group_code, qty, sort_order, notes) AS (
  VALUES
    ('pa_top', 'Основная акустика', NULL, 'pa_top_small_medium', 2.0, 10, 'Модель выбирается по приоритету и остатку.'),
    ('subwoofer', 'Сабвуферы', NULL, 'sub_small_medium', 2.0, 20, NULL),
    ('digital_mixer', 'Цифровой микшер', NULL, 'digital_mixer_basic', 1.0, 30, NULL),
    ('host_microphone', 'Радиомикрофон ведущего', NULL, 'wireless_handheld_basic', 1.0, 40, NULL),
    ('dj_kit', 'DJ-комплект', 'DJ-PIONEER-DJ-2-CDJ-850-DJM-800-KIT', NULL, 1.0, 50, 'В комплекте 2 CD-проигрывателя и микшер.'),
    ('wash', 'Wash-приборы', NULL, 'moving_wash_basic', 4.0, 60, NULL),
    ('spot', 'Spot-приборы', NULL, 'moving_spot_basic', 4.0, 70, NULL),
    ('lighting_console', 'Световая консоль', NULL, 'lighting_console_basic', 1.0, 80, NULL),
    ('lighting_cabling', 'Коммутация света', 'LIG-GENERIC-LIGHTING-CABLING-KIT', NULL, 1.0, 90, 'Один комплект; менеджер может изменить цену.')
)
INSERT INTO bundle_template_items (
  bundle_template_id, role_code, role_name, catalog_item_id,
  alternative_group_id, quantity_mode, base_quantity, sort_order, notes
)
SELECT
  bundle.id,
  definitions.role_code,
  definitions.role_name,
  items.id,
  groups.id,
  'fixed',
  definitions.qty,
  definitions.sort_order,
  definitions.notes
FROM bundle
CROSS JOIN definitions
LEFT JOIN catalog_items items ON items.item_id = definitions.item_id
LEFT JOIN alternative_groups groups ON groups.code = definitions.group_code
ON CONFLICT (bundle_template_id, role_code) DO NOTHING;

COMMIT;

