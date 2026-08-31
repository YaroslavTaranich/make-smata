-- Generated from normalized_equipment_catalog.xlsx.inspect.ndjson. Do not edit manually.
BEGIN;

INSERT INTO categories (code, name) VALUES ('audio', 'audio') ON CONFLICT (code) DO NOTHING;
INSERT INTO categories (code, name) VALUES ('backline', 'backline') ON CONFLICT (code) DO NOTHING;
INSERT INTO categories (code, name) VALUES ('dj', 'dj') ON CONFLICT (code) DO NOTHING;
INSERT INTO categories (code, name) VALUES ('lighting', 'lighting') ON CONFLICT (code) DO NOTHING;
INSERT INTO categories (code, name) VALUES ('stage_accessory', 'stage_accessory') ON CONFLICT (code) DO NOTHING;

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-NEXO-RS15', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'subwoofer', 'NEXO', 'RS15', 'NEXO RS15 subwoofer',
  'NEXO RS Series', 'nexo_rs_nxamp', ARRAY['audio', 'subwoofer', 'nexo_rs_series']::text[],
  6, 'шт', 3200,
  '2×15 in; directional/cardioid-capable subwoofer', 39, 'Nexo RS15 акустическая система, сабвуфер 2000 вт',
  'verified', 'https://www.nexo-sa.com/wp-content/uploads/nexo_rs15_brochure.pdf'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-NEXO-PS15-R2', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'full_range_loudspeaker', 'NEXO', 'PS15-R2', 'NEXO PS15-R2 full-range loudspeaker',
  'NEXO PS R2', 'nexo_ps_r2_nxamp', ARRAY['audio', 'full_range_loudspeaker', 'nexo_ps_r2']::text[],
  8, 'шт', 2800,
  '15 in + 2 in; passive/active; monitor or PA', 40, 'Nexo PS 15 G2 акустическая система 1500 вт',
  'verified', 'https://www.nexo-sa.com/products/ps15-r2/'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-NEXO-NXAMP4X4', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'amplified_controller', 'NEXO', 'NXAMP4x4', 'NEXO NXAMP4x4 powered TDcontroller',
  'NEXO NXAMP', 'nexo_nxamp', ARRAY['audio', 'amplified_controller', 'nexo_nxamp']::text[],
  2, 'шт', 4500,
  '4-channel amplified loudspeaker controller', 41, 'Nexo NX-Amp 4x4, системный усилитель',
  'verified', 'https://www.nexo-sa.com/products/nxamp4x4/'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-L-ACOUSTICS-ARCS-FOCUS', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'constant_curvature_array', 'L-Acoustics', 'ARCS Focus', 'L-Acoustics ARCS Focus enclosure',
  'L-Acoustics ARCS WiFo', 'lacoustics_arcs_wifo', ARRAY['audio', 'constant_curvature_array', 'l-acoustics_arcs_wifo']::text[],
  4, 'шт', 3300,
  'Constant-curvature WST enclosure; stock confirmed separately from ARCS Wide', 43, 'L-Acoustics Focus/Wide , элемент компактного массива 750Вт, 140Db',
  'verified', 'https://www.l-acoustics.com/documentation/GLOBAL/EN/Preset%20Guide/preset_guide_EN.pdf'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-L-ACOUSTICS-ARCS-WIDE', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'constant_curvature_array', 'L-Acoustics', 'ARCS Wide', 'L-Acoustics ARCS Wide enclosure',
  'L-Acoustics ARCS WiFo', 'lacoustics_arcs_wifo', ARRAY['audio', 'constant_curvature_array', 'l-acoustics_arcs_wifo']::text[],
  4, 'шт', 3300,
  'Constant-curvature WST enclosure; stock confirmed separately from ARCS Focus', 43, 'L-Acoustics Focus/Wide , элемент компактного массива 750Вт, 140Db',
  'verified', 'https://www.l-acoustics.com/documentation/GLOBAL/EN/Preset%20Guide/preset_guide_EN.pdf'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-L-ACOUSTICS-SB18M', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'subwoofer', 'L-Acoustics', 'SB18m', 'L-Acoustics SB18m subwoofer',
  'L-Acoustics ARCS WiFo', 'lacoustics_arcs_wifo', ARRAY['audio', 'subwoofer', 'l-acoustics_arcs_wifo']::text[],
  6, 'шт', 3500,
  NULL, 44, 'L-Acoustics SB18m акустическая система, сабвуфер 1000 Вт',
  'verified', 'https://www.l-acoustics.com/documentation/GLOBAL/EN/Preset%20Guide/preset_guide_EN.pdf'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-L-ACOUSTICS-ARCS-WIFO-GROUND-STACK-KIT', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'rigging_accessory', 'L-Acoustics', 'ARCS WiFo ground stack kit', 'L-Acoustics ARCS WiFo ground stack kit',
  'L-Acoustics ARCS WiFo', 'lacoustics_arcs_wifo', ARRAY['audio', 'rigging_accessory', 'l-acoustics_arcs_wifo']::text[],
  2, 'шт', 650,
  NULL, 45, 'L-Acoustics Focus/Wibe , комплект для установки граундстэком',
  'verified', 'https://www.l-acoustics.com/documentation/GLOBAL/EN/Preset%20Guide/preset_guide_EN.pdf'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-L-ACOUSTICS-KARA', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'line_array_element', 'L-Acoustics', 'KARA', 'L-Acoustics KARA line source enclosure',
  'L-Acoustics KARA', 'lacoustics_kara', ARRAY['audio', 'line_array_element', 'l-acoustics_kara']::text[],
  10, 'шт', 4200,
  NULL, 46, 'L-Acoustics Kara, элемент линейного массива 750Вт, 140Db',
  'verified', 'https://www.l-acoustics.com/archives-product/'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-L-ACOUSTICS-KARA-II', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'line_array_element', 'L-Acoustics', 'KARA II', 'L-Acoustics KARA II line source enclosure',
  'L-Acoustics KARA II', 'lacoustics_kara_ii', ARRAY['audio', 'line_array_element', 'l-acoustics_kara_ii']::text[],
  10, 'шт', 5000,
  '2-way active WST enclosure; Panflex', 47, 'L-Acoustics Kara2, элемент линейного массива 750Вт, 140Db',
  'verified', 'https://www.l-acoustics.com/documentation/LOUDSPEAKERS/KARA%20II/EN/Product%20Spec%20Sheet/KARA_II_SP_EN_1.1.pdf'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-L-ACOUSTICS-SB28', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'subwoofer', 'L-Acoustics', 'SB28', 'L-Acoustics SB28 subwoofer',
  'L-Acoustics touring', 'lacoustics_drive', ARRAY['audio', 'subwoofer', 'l-acoustics_touring']::text[],
  4, 'шт', 3800,
  NULL, 48, 'L-Acoustics SB28 акустическая система, сабвуфер 2200Вт',
  'verified', 'https://www.l-acoustics.com/archives-product/'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-L-ACOUSTICS-SB18', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'subwoofer', 'L-Acoustics', 'SB18', 'L-Acoustics SB18 subwoofer',
  'L-Acoustics touring', 'lacoustics_drive', ARRAY['audio', 'subwoofer', 'l-acoustics_touring']::text[],
  6, 'шт', 3500,
  NULL, 49, 'L-Acoustics SB18 акустическая система, сабвуфер 1000 Вт',
  'verified', 'https://www.l-acoustics.com/documentation/GLOBAL/EN/Preset%20Guide/preset_guide_EN.pdf'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-L-ACOUSTICS-KARA-RIGGING-FRAME', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'rigging_frame', 'L-Acoustics', 'KARA rigging frame', 'L-Acoustics KARA rigging frame',
  'L-Acoustics KARA', 'lacoustics_kara', ARRAY['audio', 'rigging_frame', 'l-acoustics_kara']::text[],
  2, 'шт', 2800,
  NULL, 50, 'L-Acoustics рама для установки Kara',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-L-ACOUSTICS-KARA-RIGGING-FRAME-R51', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'rigging_frame', 'L-Acoustics', 'KARA rigging frame', 'L-Acoustics KARA rigging frame',
  'L-Acoustics KARA', 'lacoustics_kara', ARRAY['audio', 'rigging_frame', 'l-acoustics_kara']::text[],
  2, 'шт', 3000,
  NULL, 51, 'L-Acoustics рама для установки Kudo',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-L-ACOUSTICS-ARCS-WIFO-TILT-GROUND-STACK-KIT', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'rigging_accessory', 'L-Acoustics', 'ARCS WiFo Tilt ground stack kit', 'L-Acoustics ARCS WiFo Tilt ground stack kit',
  'L-Acoustics ARCS WiFo', 'lacoustics_arcs_wifo', ARRAY['audio', 'rigging_accessory', 'l-acoustics_arcs_wifo']::text[],
  2, 'шт', 650,
  NULL, 52, 'L-Acoustics Focus/Wide Tilt, комплект для установки граундстэком',
  'verified', 'https://www.l-acoustics.com/documentation/GLOBAL/EN/Preset%20Guide/preset_guide_EN.pdf'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-L-ACOUSTICS-LA4', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'amplified_controller', 'L-Acoustics', 'LA4', 'L-Acoustics LA4 amplified controller',
  'L-Acoustics drive', 'lacoustics_drive', ARRAY['audio', 'amplified_controller', 'l-acoustics_drive']::text[],
  2, 'шт', 3500,
  NULL, 53, 'L-Acoustics LA-4, системный усилитель',
  'verified', 'https://www.l-acoustics.com/archives-product/'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-L-ACOUSTICS-LA4X', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'amplified_controller', 'L-Acoustics', 'LA4X', 'L-Acoustics LA4X amplified controller',
  'L-Acoustics drive', 'lacoustics_drive', ARRAY['audio', 'amplified_controller', 'l-acoustics_drive']::text[],
  3, 'шт', 4000,
  '4×1000 W; 4×4 architecture', 54, 'L-Acoustics LA-4x, системный усилитель',
  'verified', 'https://www.l-acoustics.com/products/la4x/'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-L-ACOUSTICS-LA8', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'amplified_controller', 'L-Acoustics', 'LA8', 'L-Acoustics LA8 amplified controller',
  'L-Acoustics drive', 'lacoustics_drive', ARRAY['audio', 'amplified_controller', 'l-acoustics_drive']::text[],
  6, 'шт', 4500,
  NULL, 55, 'L-Acoustics LA-8, системный усилитель',
  'verified', 'https://www.l-acoustics.com/archives-product/'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-TURBOSOUND-IP2000', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'portable_column_pa', 'Turbosound', 'iP2000', 'Turbosound iP2000 powered column PA',
  'Turbosound iP', 'self_powered', ARRAY['audio', 'portable_column_pa', 'turbosound_ip']::text[],
  2, 'шт', 4500,
  'Powered column PA; 12 in subwoofer base; 16×2.75 in column drivers', 68, 'Turbosound IP 2000 акт. Система "компактный массив" 12"+16х2,5"',
  'verified', 'https://www.turbosound.com/en/products/0302-ACZ'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-D-B-AUDIOTECHNIK-D12', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'amplifier', 'd&b audiotechnik', 'D12', 'd&b D12 amplifier',
  'd&b D Series', 'db_d12_heritage', ARRAY['audio', 'amplifier', 'd&b_d_series']::text[],
  3, 'шт', 3500,
  NULL, 80, 'D&B D12 системный усилитель, мониторный Амп-рэк,',
  'verified', 'https://www.dbaudio.com/global/en/products/heritage/d12/'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-D-B-AUDIOTECHNIK-M4', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'stage_monitor', 'd&b audiotechnik', 'M4', 'd&b M4 stage monitor',
  'd&b M Series', 'db_m4_amplifier', ARRAY['audio', 'stage_monitor', 'd&b_m_series']::text[],
  4, 'шт', 3800,
  '2-way stage monitor; passive or 2-way active', 81, 'D&B M4 , Coaxial 15”+1.5”, монитор 400вт',
  'verified', 'https://www.dbaudio.com/global/en/products/series/monitors/m4/'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-D-B-AUDIOTECHNIK-Q-SUB', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'subwoofer', 'd&b audiotechnik', 'Q-SUB', 'd&b Q-SUB subwoofer',
  'd&b Q Series', 'db_d12_heritage', ARRAY['audio', 'subwoofer', 'd&b_q_series']::text[],
  2, 'шт', 2600,
  NULL, 82, 'D&B Q-Sub 18" акустическая система, сабвуфер 800 вт',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-ALLEN-HEATH-QU-24', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'digital_mixer', 'Allen & Heath', 'Qu-24', 'Allen & Heath Qu-24 digital mixer',
  'Allen & Heath Qu', 'ah_dsnake', ARRAY['audio', 'digital_mixer', 'allen_&_heath_qu']::text[],
  1, 'шт', 7000,
  '30-input / 24-output digital mixer; 48 kHz', 90, 'A&H Qu-24, пульт микшерн.цифровой',
  'verified', 'https://www.allen-heath.com/hardware/qu/qu-classic/qu-24/'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-ALLEN-HEATH-SQ-5', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'digital_mixer', 'Allen & Heath', 'SQ-5', 'Allen & Heath SQ-5 digital mixer',
  'Allen & Heath SQ', 'ah_slink', ARRAY['audio', 'digital_mixer', 'allen_&_heath_sq']::text[],
  1, 'шт', 8000,
  '48-channel / 36-bus digital mixer; 96 kHz', 91, 'A&H SQ-5, цифр.микшерная консоль',
  'verified', 'https://www.allen-heath.com/hardware/sq/sq-5/'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-ALLEN-HEATH-SQ-6', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'digital_mixer', 'Allen & Heath', 'SQ-6', 'Allen & Heath SQ-6 digital mixer',
  'Allen & Heath SQ', 'ah_slink', ARRAY['audio', 'digital_mixer', 'allen_&_heath_sq']::text[],
  1, 'шт', 9000,
  NULL, 92, 'A&H SQ-6, цифр.микшерная консоль',
  'normalized', 'https://www.allen-heath.com/hardware/sq/sq-5/'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-ALLEN-HEATH-AR2412', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'digital_stagebox', 'Allen & Heath', 'AR2412', 'Allen & Heath AR2412 audio rack',
  'Allen & Heath dSNAKE', 'ah_dsnake', ARRAY['audio', 'digital_stagebox', 'allen_&_heath_dsnake']::text[],
  1, 'шт', 3500,
  '24 inputs / 12 outputs; 48 kHz', 94, 'A&H AR-2412 - стейдж-рек цифровой 24in/12out, 48kHz',
  'verified', 'https://www.allen-heath.com/hardware/everything-i-o/'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-ALLEN-HEATH-AR84', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'digital_stagebox', 'Allen & Heath', 'AR84', 'Allen & Heath AR84 audio rack',
  'Allen & Heath dSNAKE', 'ah_dsnake', ARRAY['audio', 'digital_stagebox', 'allen_&_heath_dsnake']::text[],
  1, 'шт', 1500,
  '8 inputs / 4 outputs; 48 kHz', 95, 'A&H AB-84 - стейдж-рек цифровой 8in/4out, 48kHz',
  'verified', 'https://www.allen-heath.com/hardware/everything-i-o/'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-ALLEN-HEATH-DX168', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'digital_stagebox', 'Allen & Heath', 'DX168', 'Allen & Heath DX168 stagebox',
  'Allen & Heath DX', 'ah_dx_96k', ARRAY['audio', 'digital_stagebox', 'allen_&_heath_dx']::text[],
  1, 'шт', 3500,
  '16 inputs / 8 outputs; 96 kHz', 96, 'A&H DX-1608 - стейдж-рек цифровой 16in/8out, 96kHz',
  'verified', 'https://www.allen-heath.com/hardware/everything-i-o/'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-YAMAHA-CL5', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'digital_mixer', 'Yamaha', 'CL5', 'Yamaha CL5 digital mixing console',
  'Yamaha CL', 'yamaha_cl_rio_dante', ARRAY['audio', 'digital_mixer', 'yamaha_cl']::text[],
  1, 'шт', 25000,
  NULL, 97, 'Yamaha CL5, микшерная консоль управления',
  'verified', 'https://jp.yamaha.com/products/proaudio/interfaces/r_series_adda/index.html'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-YAMAHA-RIO3224-D', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'digital_stagebox', 'Yamaha', 'Rio3224-D', 'Yamaha Rio3224-D I/O rack',
  'Yamaha R Series', 'yamaha_cl_rio_dante', ARRAY['audio', 'digital_stagebox', 'yamaha_r_series']::text[],
  1, 'шт', 12000,
  '32 inputs / 16 analog outputs / 4 AES outputs; Dante', 98, 'Yamaha Rio3216, стейдж-рек,32in/12/4out',
  'verified', 'https://jp.yamaha.com/products/proaudio/interfaces/r_series_adda/index.html'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-YAMAHA-RIO1608-D', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'digital_stagebox', 'Yamaha', 'Rio1608-D', 'Yamaha Rio1608-D I/O rack',
  'Yamaha R Series', 'yamaha_cl_rio_dante', ARRAY['audio', 'digital_stagebox', 'yamaha_r_series']::text[],
  1, 'шт', 8000,
  '16 inputs / 8 outputs; Dante', 99, 'Yamaha Rio1608, стейдж-рек,16in/8out',
  'verified', 'https://jp.yamaha.com/products/proaudio/interfaces/r_series_adda/index.html'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-GENERIC-CAT-5-10', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'network_audio_cable', 'Generic', 'витая пара CAT-5 10м.', 'витая пара CAT-5 10м.',
  NULL, 'cat5e_audio_network', ARRAY['audio', 'network_audio_cable']::text[],
  1, 'шт', 300,
  NULL, 100, 'витая пара CAT-5 10м.',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-GENERIC-CAT-5-20', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'network_audio_cable', 'Generic', 'витая пара CAT-5 20м.', 'витая пара CAT-5 20м.',
  NULL, 'cat5e_audio_network', ARRAY['audio', 'network_audio_cable']::text[],
  1, 'шт', 400,
  NULL, 101, 'витая пара CAT-5 20м.',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-GENERIC-CAT-5-35', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'network_audio_cable', 'Generic', 'витая пара CAT-5 35м.', 'витая пара CAT-5 35м.',
  NULL, 'cat5e_audio_network', ARRAY['audio', 'network_audio_cable']::text[],
  1, 'шт', 600,
  NULL, 102, 'витая пара CAT-5 35м.',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-GENERIC-CAT-5-70', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'network_audio_cable', 'Generic', 'витая пара CAT-5 70м.', 'витая пара CAT-5 70м.',
  NULL, 'cat5e_audio_network', ARRAY['audio', 'network_audio_cable']::text[],
  1, 'шт', 800,
  NULL, 103, 'витая пара CAT-5 70м.',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-AKG-C430', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wired_instrument_microphone', 'AKG', 'C430', 'AKG C430 микрофон инструментальный',
  'AKG', 'analog_mic_xlr', ARRAY['audio', 'wired_instrument_microphone', 'akg']::text[],
  3, 'шт', 550,
  NULL, 104, 'AKG C430 микрофон инструментальный',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-AKG-D112', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wired_instrument_microphone', 'AKG', 'D112', 'AKG D112 микрофон инструментальный',
  'AKG', 'analog_mic_xlr', ARRAY['audio', 'wired_instrument_microphone', 'akg']::text[],
  1, 'шт', 750,
  NULL, 105, 'AKG D112 микрофон инструментальный',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SHURE-BETA52', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wired_instrument_microphone', 'Shure', 'Beta52', 'Shure Beta52 микрофон инструментальный',
  'Shure microphones', 'analog_mic_xlr', ARRAY['audio', 'wired_instrument_microphone', 'shure_microphones']::text[],
  2, 'шт', 900,
  NULL, 106, 'Shure Beta52 микрофон инструментальный',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SHURE-BETA57A', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wired_instrument_microphone', 'Shure', 'beta57A', 'Shure beta57A микрофон шнуровой',
  'Shure microphones', 'analog_mic_xlr', ARRAY['audio', 'wired_instrument_microphone', 'shure_microphones']::text[],
  1, 'шт', 600,
  NULL, 107, 'Shure beta57A микрофон шнуровой',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SHURE-SM81', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wired_instrument_microphone', 'Shure', 'SM81', 'Shure SM81 instrument microphone',
  'Shure microphones', 'analog_mic_xlr', ARRAY['audio', 'wired_instrument_microphone', 'shure_microphones']::text[],
  4, 'шт', 1200,
  'Small-diaphragm condenser instrument microphone', 108, 'Shure Beta81 микрофон инструментальный',
  'verified', 'https://service.shure.com/articles/en_US/Knowledge/which-microphone-should-i-use-on-selection-guides'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SHURE-BETA91', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wired_instrument_microphone', 'Shure', 'Beta91', 'Shure Beta91 микрофон инструментальный',
  'Shure microphones', 'analog_mic_xlr', ARRAY['audio', 'wired_instrument_microphone', 'shure_microphones']::text[],
  2, 'шт', 1100,
  NULL, 109, 'Shure Beta91 микрофон инструментальный',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SHURE-BETA98', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wired_instrument_microphone', 'Shure', 'Beta98', 'Shure Beta98 микрофон инструментальный',
  'Shure microphones', 'analog_mic_xlr', ARRAY['audio', 'wired_instrument_microphone', 'shure_microphones']::text[],
  3, 'шт', 1400,
  NULL, 110, 'Shure Beta98 микрофон инструментальный',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SHURE-SM57', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wired_instrument_microphone', 'Shure', 'SM57', 'Shure SM57 микрофон инструментальный',
  'Shure microphones', 'analog_mic_xlr', ARRAY['audio', 'wired_instrument_microphone', 'shure_microphones']::text[],
  8, 'шт', 500,
  NULL, 111, 'Shure SM57 микрофон инструментальный',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SENNHEISER-E-904', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wired_instrument_microphone', 'Sennheiser', 'e 904', 'Sennheiser e 904 instrument microphone',
  'Sennheiser evolution wired', 'analog_mic_xlr', ARRAY['audio', 'wired_instrument_microphone', 'sennheiser_evolution_wired']::text[],
  4, 'шт', 750,
  'Dynamic cardioid drum/percussion microphone', 112, 'Senheiser e904 микрофон инструментальный',
  'verified', 'https://www.sennheiser.com/en-us/catalog/products/microphones/e-904/e-904-500200'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SENNHEISER-E-906', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wired_instrument_microphone', 'Sennheiser', 'e 906', 'Sennheiser e 906 instrument microphone',
  'Sennheiser evolution wired', 'analog_mic_xlr', ARRAY['audio', 'wired_instrument_microphone', 'sennheiser_evolution_wired']::text[],
  2, 'шт', 800,
  NULL, 113, 'Senheiser e906 микрофон инструментальный',
  'verified', 'https://www.sennheiser.com/en-us/catalog/products/microphones/e-904/e-904-500200'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SHURE-BETA58', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wired_vocal_microphone', 'Shure', 'Beta58', 'Shure Beta58 микрофон вокальный',
  'Shure microphones', 'analog_mic_xlr', ARRAY['audio', 'wired_vocal_microphone', 'shure_microphones']::text[],
  8, 'шт', 600,
  NULL, 114, 'Shure Beta58 микрофон вокальный',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SHURE-SM58', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wired_vocal_microphone', 'Shure', 'SM58', 'Shure SM58 микрофон вокальный',
  'Shure microphones', 'analog_mic_xlr', ARRAY['audio', 'wired_vocal_microphone', 'shure_microphones']::text[],
  8, 'шт', 500,
  NULL, 115, 'Shure SM58 микрофон вокальный',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SENNHEISER-E-835', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wired_vocal_microphone', 'Sennheiser', 'e 835', 'Sennheiser e 835 vocal microphone',
  'Sennheiser evolution wired', 'analog_mic_xlr', ARRAY['audio', 'wired_vocal_microphone', 'sennheiser_evolution_wired']::text[],
  4, 'шт', 450,
  NULL, 116, 'Senheiser e835 микрофон вокальный',
  'verified', 'https://www.sennheiser.com/en-us/catalog/products/microphones/e-904/e-904-500200'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SENNHEISER-EW100G2-845', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wireless_microphone_system', 'Sennheiser', 'EW100G2/ 845', 'Sennheiser EW100G2/ 845 радиосистема (приемник+ручной передатчик )',
  'Sennheiser evolution wireless', 'analog_mic_xlr', ARRAY['audio', 'wireless_microphone_system', 'sennheiser_evolution_wireless']::text[],
  4, 'шт', 1500,
  NULL, 117, 'Sennheiser EW100G2/ 845 радиосистема (приемник+ручной передатчик )',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SENNHEISER-EW100G2-E945', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wireless_microphone_system', 'Sennheiser', 'EW100G2 /e945', 'Sennheiser EW100G2 /e945 радиосистема (приемник+ручной передатчик )',
  'Sennheiser evolution wireless', 'analog_mic_xlr', ARRAY['audio', 'wireless_microphone_system', 'sennheiser_evolution_wireless']::text[],
  4, 'шт', 1500,
  NULL, 118, 'Seenheiser EW100G2 /e945 радиосистема (приемник+ручной передатчик )',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SENNHEISER-EW100G2-ME3', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wireless_microphone_system', 'Sennheiser', 'EW100G2/ ME3', 'Sennheiser EW100G2/ ME3 радиосистема (приемник+напоясный передатчик )',
  'Sennheiser evolution wireless', 'analog_mic_xlr', ARRAY['audio', 'wireless_microphone_system', 'sennheiser_evolution_wireless']::text[],
  2, 'шт', 1800,
  NULL, 119, 'Sennheiser EW100G2/ ME3 радиосистема (приемник+напоясный передатчик )',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SENNHEISER-EW300G2-VT700', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wireless_microphone_system', 'Sennheiser', 'EW300G2/ VT700', 'Sennheiser EW300G2/ VT700 радиосистема (приемник+напоясный передатчик )',
  'Sennheiser evolution wireless', 'analog_mic_xlr', ARRAY['audio', 'wireless_microphone_system', 'sennheiser_evolution_wireless']::text[],
  6, 'шт', 2000,
  NULL, 120, 'Sennheiser EW300G2/ VT700 радиосистема (приемник+напоясный передатчик )',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SENNHEISER-EW100G2-GT', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wireless_microphone_system', 'Sennheiser', 'EW100G2/ GT', 'Sennheiser EW100G2/ GT радиосистема (приемник+напоясный передатчик )',
  'Sennheiser evolution wireless', 'analog_mic_xlr', ARRAY['audio', 'wireless_microphone_system', 'sennheiser_evolution_wireless']::text[],
  0, 'шт', 1300,
  NULL, 121, 'Sennheiser EW100G2/ GT радиосистема (приемник+напоясный передатчик )',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SHURE-PGX-24-58', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wireless_microphone_system', 'Shure', 'PGX 24/58', 'Shure PGX 24/58 радиосистема (приемник+ручной передатчик )',
  'Shure wireless', 'analog_mic_xlr', ARRAY['audio', 'wireless_microphone_system', 'shure_wireless']::text[],
  2, 'шт', 1800,
  NULL, 122, 'Shure PGX 24/58 радиосистема (приемник+ручной передатчик )',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SHURE-SLX-BETA58', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wireless_microphone_system', 'Shure', 'SLX/ beta58', 'Shure SLX/ beta58 радиосистема (приемник+ручной передатчик )',
  'Shure wireless', 'analog_mic_xlr', ARRAY['audio', 'wireless_microphone_system', 'shure_wireless']::text[],
  4, 'шт', 2200,
  NULL, 123, 'Shure SLX/ beta58 радиосистема (приемник+ручной передатчик )',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SHURE-UHF-R-B58', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wireless_microphone_system', 'Shure', 'UHF-R/b58', 'Shure UHF-R/b58,b87 радиосистема (приемник+ручной передатчик )',
  'Shure wireless', 'analog_mic_xlr', ARRAY['audio', 'wireless_microphone_system', 'shure_wireless']::text[],
  6, 'шт', 2000,
  NULL, 124, 'Shure UHF-R/b58,b87 радиосистема (приемник+ручной передатчик )',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SHURE-QLXD-BETA58', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wireless_microphone_system', 'Shure', 'QLXD/ beta58', 'Shure QLXD/ beta58 радиосистема (приемник+ручной передатчик )',
  'Shure wireless', 'analog_mic_xlr', ARRAY['audio', 'wireless_microphone_system', 'shure_wireless']::text[],
  11, 'шт', 4000,
  NULL, 125, 'Shure QLXD/ beta58 радиосистема (приемник+ручной передатчик )',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SHURE-ULXD', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wireless_microphone_system', 'Shure', 'ULXD приемник радиосистемы', 'Shure ULXD приемник радиосистемы, Р51',
  'Shure wireless', 'analog_mic_xlr', ARRAY['audio', 'wireless_microphone_system', 'shure_wireless']::text[],
  4, 'шт', 3500,
  NULL, 126, 'Shure ULXD приемник радиосистемы, Р51',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SHURE-ULXD-BETA58-51', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wireless_transmitter', 'Shure', 'ULXD/ beta58 (ручной передатчик ) Р51', 'Shure ULXD/ beta58 (ручной передатчик ) Р51',
  'Shure wireless', 'shure', ARRAY['audio', 'wireless_transmitter', 'shure_wireless']::text[],
  4, 'шт', 1500,
  NULL, 127, 'Shure ULXD/ beta58 (ручной передатчик ) Р51',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SHURE-ULXD-51', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wireless_transmitter', 'Shure', 'ULXD/ напоясный передатчик Р51', 'Shure ULXD/ напоясный передатчик Р51',
  'Shure wireless', 'shure', ARRAY['audio', 'wireless_transmitter', 'shure_wireless']::text[],
  4, 'шт', 1500,
  NULL, 128, 'Shure ULXD/ напоясный передатчик Р51',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SHURE', true, 'kit',
  (SELECT id FROM categories WHERE code = 'audio'),
  'rf_distribution_kit', 'Shure', 'антенны диверсные выносные + сплиттер (комплект)', 'Shure антенны диверсные выносные + сплиттер (комплект)',
  'Shure microphones', 'shure', ARRAY['audio', 'rf_distribution_kit', 'shure_microphones']::text[],
  1, 'шт', 2000,
  NULL, 129, 'Shure антенны диверсные выносные + сплиттер (комплект)',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'AUD-SHURE-BETA87', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'audio'),
  'wireless_microphone_system', 'Shure', 'beta87 сменный капсюль радиосистемы', 'Shure beta87 сменный капсюль радиосистемы',
  'Shure wireless', 'analog_mic_xlr', ARRAY['audio', 'wireless_microphone_system', 'shure_wireless']::text[],
  2, 'шт', 800,
  NULL, 130, 'Shure beta87 сменный капсюль радиосистемы',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-TAMA-STARCLASSIC', true, 'kit',
  (SELECT id FROM categories WHERE code = 'backline'),
  'drum_kit', 'Tama', 'Starclassic', 'Tama Starclassic - барабанная установка с комплектом стоек',
  'Tama', 'analog_backline', ARRAY['backline', 'drum_kit', 'tama']::text[],
  1, 'шт', 10000,
  NULL, 146, 'Tama StarClassic - барабанная установка с комплектом стоек',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-PREMIER-CABRIA', true, 'kit',
  (SELECT id FROM categories WHERE code = 'backline'),
  'drum_kit', 'Premier', 'Cabria', 'Premier Cabria - барабанная установка с комплектом стоек',
  'Premier', 'analog_backline', ARRAY['backline', 'drum_kit', 'premier']::text[],
  1, 'шт', 6000,
  NULL, 147, 'Premier Cabria - барабанная установка с комплектом стоек',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-MESA-BOOGIE-MESA-BOOGIE-TRIPLE-RECT-412', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'guitar_amp_cabinet', 'Mesa/Boogie', 'MESA Boogie Triple rect / 412', 'MESA Boogie Triple rect / 412, - кабинет гитарный',
  'Mesa/Boogie', 'analog_backline', ARRAY['backline', 'guitar_amp_cabinet', 'mesa/boogie']::text[],
  1, 'шт', 6000,
  NULL, 148, 'MESA Boogie Triple rect / 412, - кабинет гитарный',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-FENDER-HOT-ROD-DELUXE', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'guitar_amplifier', 'Fender', 'Hot Rod Deluxe', 'Fender Hot Rod Deluxe , 40W, - усилитель гитарный',
  'Fender', 'analog_backline', ARRAY['backline', 'guitar_amplifier', 'fender']::text[],
  3, 'шт', 2000,
  NULL, 149, 'Fender Hot Rod D''Lux , 40W, - усилитель гитарный',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-FENDER-TWIN-AMP', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'guitar_amplifier', 'Fender', 'Twin Amp', 'Fender Twin Amp, tube, 90W, - комбо гитарный',
  'Fender', 'analog_backline', ARRAY['backline', 'guitar_amplifier', 'fender']::text[],
  1, 'шт', 2600,
  NULL, 150, 'Fender Twin Amp, tube, 90W, - комбо гитарный',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-AMPEG-BA210-2-10', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'bass_amplifier', 'Ampeg', 'BA210 2*10', 'Ampeg BA210 2*10, 200W - усилитель басовый',
  'Ampeg', 'analog_backline', ARRAY['backline', 'bass_amplifier', 'ampeg']::text[],
  1, 'шт', 2000,
  NULL, 151, 'Ampeg BA210 2*10, 200W - усилитель басовый',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-SWR-BLACK-BEAUTY-15', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'bass_amplifier', 'SWR', 'Black Beauty 15"', 'SWR Black Beauty 15", 300W - усилитель басовый',
  'SWR', 'analog_backline', ARRAY['backline', 'bass_amplifier', 'swr']::text[],
  1, 'шт', 1800,
  NULL, 152, 'SWR Black Beauty 15", 300W - усилитель басовый',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-MARKBASS-STD-151-HF-15', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'bass_cabinet', 'Markbass', 'STD 151 HF 15"', 'Markbass STD 151 HF 15", 500W - кабинет басовый',
  'Markbass', 'analog_backline', ARRAY['backline', 'bass_cabinet', 'markbass']::text[],
  0, 'шт', 1700,
  NULL, 153, 'Mark Bass STD 151 HF 15", 500W - кабинет басовый',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-MARKBASS-STD-104-HF-4-10', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'bass_cabinet', 'Markbass', 'STD 104 HF 4*10', 'Markbass STD 104 HF 4*10, 500W - кабинет басовый',
  'Markbass', 'analog_backline', ARRAY['backline', 'bass_cabinet', 'markbass']::text[],
  1, 'шт', 2000,
  NULL, 154, 'Mark Bass STD 104 HF 4*10, 500W - кабинет басовый',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-MARKBASS-SD800', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'bass_amplifier', 'Markbass', 'SD800', 'Markbass SD800 - усилитель басовый 450/800W',
  'Markbass', 'analog_backline', ARRAY['backline', 'bass_amplifier', 'markbass']::text[],
  1, 'шт', 2600,
  NULL, 155, 'Mark Bass SD800 - усилитель басовый 450/800W',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-GENERIC', true, 'kit',
  (SELECT id FROM categories WHERE code = 'backline'),
  'microphone_kit', 'Generic', 'комплект инструментальных', 'комплект инструментальных микрофонов (эконом райдер)',
  NULL, 'analog_backline', ARRAY['backline', 'microphone_kit']::text[],
  1, 'шт', 1900,
  NULL, 156, 'комплект инструментальных микрофонов (эконом райдер)',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-ROLAND-RD700', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'keyboard', 'Roland', 'RD700', 'Roland RD700 - инструмент клавишн, взвешен.88кл',
  'Roland', 'analog_backline', ARRAY['backline', 'keyboard', 'roland']::text[],
  1, 'шт', 6500,
  NULL, 157, 'Roland RD700 - инструмент клавишн, взвешен.88кл',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-YAMAHA-MOTIF-XS6', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'keyboard', 'Yamaha', 'Motif XS6', 'Yamaha Motif XS6 - инструмент клавишн, 61кл',
  'Yamaha', 'analog_backline', ARRAY['backline', 'keyboard', 'yamaha']::text[],
  1, 'шт', 6000,
  NULL, 158, 'Yamaha Motif XS6 - инструмент клавишн, 61кл',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-NORD-CLAVIA-NORD-STAGE-2', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'keyboard', 'Nord', 'Clavia Nord Stage 2', 'Clavia Nord Stage 2 - инструмент клавишн, взвешен.88кл',
  'Nord', 'analog_backline', ARRAY['backline', 'keyboard', 'nord']::text[],
  1, 'шт', 7500,
  NULL, 159, 'Clavia Nord Stage 2 - инструмент клавишн, взвешен.88кл',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-MEINL-PROFESSIONAL-11-3-4-12-1-2', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'conga_set', 'Meinl', 'Professional конго 11 3/4" & 12 1/2"', 'Meinl Professional конго 11 3/4" & 12 1/2"',
  'Meinl', 'analog_backline', ARRAY['backline', 'conga_set', 'meinl']::text[],
  1, 'шт', 5500,
  NULL, 160, 'Meinl Professional конго 11 3/4" & 12 1/2"',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-MEINL', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'instrument_stand', 'Meinl', 'стойки для тарелок и перкусии (комплект)', 'Meinl стойки для тарелок и перкусии (комплект)',
  'Meinl', 'analog_backline', ARRAY['backline', 'instrument_stand', 'meinl']::text[],
  1, 'шт', 1800,
  NULL, 161, 'Meinl стойки для тарелок и перкусии (комплект)',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-LATIN-PERCUSSION-LP-ASPIRE-6-3-4-8', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'bongo_set', 'Latin Percussion', 'LP Aspire Бонго 6 3/4" & 8"', 'LP Aspire Бонго 6 3/4" & 8"',
  'Latin Percussion', 'analog_backline', ARRAY['backline', 'bongo_set', 'latin_percussion']::text[],
  1, 'шт', 2500,
  NULL, 162, 'LP Aspire Бонго 6 3/4" & 8"',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-LATIN-PERCUSSION-LP-ASPIRE-10-11', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'conga_set', 'Latin Percussion', 'LP Aspire Конго 10" & 11"', 'LP Aspire Конго 10" & 11"',
  'Latin Percussion', 'analog_backline', ARRAY['backline', 'conga_set', 'latin_percussion']::text[],
  1, 'шт', 4500,
  NULL, 163, 'LP Aspire Конго 10" & 11"',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-LATIN-PERCUSSION-LP', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'instrument_stand', 'Latin Percussion', 'LP стойки для перкусии (комплект)', 'LP стойки для перкусии (комплект)',
  'Latin Percussion', 'analog_backline', ARRAY['backline', 'instrument_stand', 'latin_percussion']::text[],
  1, 'шт', 1800,
  NULL, 164, 'LP стойки для перкусии (комплект)',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-YAMAHA-CYMBAL-STAND', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'backline_equipment', 'Yamaha', '- cymbal stand', 'Yamaha - cymbal stand',
  'Yamaha', 'analog_backline', ARRAY['backline', 'backline_equipment', 'yamaha']::text[],
  1, 'шт', 800,
  NULL, 165, 'Yamaha - cymbal stand',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-YAMAHA-TAMA', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'instrument_stand', 'Yamaha', '/ Tama стойки для тарелок (дополнительный комплект)', 'Yamaha/ Tama стойки для тарелок (дополнительный комплект)',
  'Yamaha', 'analog_backline', ARRAY['backline', 'instrument_stand', 'yamaha']::text[],
  1, 'шт', 1800,
  NULL, 166, 'Yamaha/ Tama стойки для тарелок (дополнительный комплект)',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-TAMA-IRON-COBRA-TWIN-HP900PSW', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'drum_pedal', 'Tama', 'Iron Cobra Twin HP900PSW Педаль для Бас-Бочки', 'Tama Iron Cobra Twin HP900PSW Педаль для Бас-Бочки',
  'Tama', 'analog_backline', ARRAY['backline', 'drum_pedal', 'tama']::text[],
  1, 'шт', 1500,
  NULL, 167, 'Tama Iron Cobra Twin HP900PSW Педаль для Бас-Бочки',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-TAMA', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'keyboard', 'Tama', 'стул барабан/клавиши винтовой', 'Tama стул барабан/клавиши винтовой',
  'Tama', 'analog_backline', ARRAY['backline', 'keyboard', 'tama']::text[],
  1, 'шт', 800,
  NULL, 168, 'Tama стул барабан/клавиши винтовой',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-SABIAN-SABIAN-B8', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'cymbal_set', 'Sabian', 'тарелки комплект сборный Sabian B8', 'тарелки комплект сборный Sabian B8, Zildjian Z',
  'Sabian', 'analog_backline', ARRAY['backline', 'cymbal_set', 'sabian']::text[],
  1, 'шт', 3000,
  NULL, 169, 'тарелки комлект сборный Sabian B8, Ziljian Z',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-SABIAN-SABIAN-HH', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'cymbal_set', 'Sabian', 'тарелки комплект Sabian HH', 'тарелки комплект Sabian HH',
  'Sabian', 'analog_backline', ARRAY['backline', 'cymbal_set', 'sabian']::text[],
  1, 'шт', 8000,
  NULL, 170, 'тарелки комлект Sabian HH',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'BAC-ZILDJIAN-A-CUSTOM', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'backline'),
  'cymbal_set', 'Zildjian', 'A-custom', 'Zildjian A-custom, комплект тарелок к барабанной установке',
  'Zildjian', 'analog_backline', ARRAY['backline', 'cymbal_set', 'zildjian']::text[],
  1, 'шт', 9000,
  NULL, 171, 'Ziljian A-custom, комплект тарелок к барабанной установке',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'STA-GENERIC-DRUM-ISOLATION-SCREEN', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'stage_accessory'),
  'drum_shield', 'Generic', 'drum isolation screen', 'Noname drum isolation screen',
  NULL, 'generic', ARRAY['stage_accessory', 'drum_shield']::text[],
  1, 'шт', 4500,
  NULL, 176, 'RoundSheld, звукоизоляционные экраны для ударных',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'STA-PEACE-DS-1', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'stage_accessory'),
  'drum_shield', 'PEACE', 'DS-1', 'PEACE DS-1, звукоизоляционный экран для ударных',
  'PEACE', 'peace', ARRAY['stage_accessory', 'drum_shield', 'peace']::text[],
  1, 'шт', 5500,
  NULL, 177, 'PEACE DS-1, звукоизоляционный экран для ударных',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'STA-KLARK-TEKNIK-DN-200', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'stage_accessory'),
  'di_box', 'Klark Teknik', 'DN 200', 'Klark Teknik DN 200, стерео директ- бокс активный',
  'Klark Teknik', 'klark_teknik', ARRAY['stage_accessory', 'di_box', 'klark_teknik']::text[],
  4, 'шт', 900,
  NULL, 178, 'Klark Teknik DN 200, стерео директ- бокс активный',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'STA-KLARK-TEKNIK-DN-100', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'stage_accessory'),
  'di_box', 'Klark Teknik', 'DN 100', 'Klark Teknik DN 100, моно директ- бокс активный',
  'Klark Teknik', 'klark_teknik', ARRAY['stage_accessory', 'di_box', 'klark_teknik']::text[],
  4, 'шт', 600,
  NULL, 179, 'Klark Teknik DN 100, моно директ- бокс активный',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'STA-ART-DPDB', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'stage_accessory'),
  'di_box', 'ART', 'DPDB', 'ART DPDB, стерео директ- бокс пассивный',
  'ART', 'art', ARRAY['stage_accessory', 'di_box', 'art']::text[],
  8, 'шт', 400,
  NULL, 180, 'ART DPDB, стерео директ- бокс пассивный',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'STA-GENERIC-FOH-CONTROL-KIT', true, 'kit',
  (SELECT id FROM categories WHERE code = 'stage_accessory'),
  'control_bundle', 'Generic', 'FOH control kit', 'FOH control kit',
  NULL, 'generic', ARRAY['stage_accessory', 'control_bundle']::text[],
  1, 'шт', 800,
  'Console-control kit; original composition: AirPort + iPad 4', 181, 'Aple Airport + i-pad4',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'STA-GENERIC-METAL-FAN-40-CM', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'stage_accessory'),
  'stage_fan', 'Generic', 'Metal Fan 40 cm', 'Metal stage fan 40 cm',
  NULL, 'generic', ARRAY['stage_accessory', 'stage_fan']::text[],
  4, 'шт', 400,
  'Combined physical stock: 4 units; duplicate source row 237 merged', 182, 'Metal Fan ''40cm, вентилятор сценический',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'STA-HERCULES-HEAVY-MUSIC-STAND', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'stage_accessory'),
  'music_stand', 'Hercules', 'heavy music stand', 'Hercules heavy music stand',
  'Hercules', 'hercules', ARRAY['stage_accessory', 'music_stand', 'hercules']::text[],
  6, 'шт', 500,
  NULL, 183, 'Herkules/ Proel пюпитр тяжелый',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'STA-GENERIC', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'stage_accessory'),
  'music_stand', 'Generic', 'Подсветка для пюпитра', 'Подсветка для пюпитра, прищепка, гибкая',
  NULL, 'generic', ARRAY['stage_accessory', 'music_stand']::text[],
  6, 'шт', 200,
  NULL, 184, 'Подсветка для пюпитра, прищепка, гибкая',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'STA-TASCAM-CD-01', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'stage_accessory'),
  'media_player', 'Tascam', 'CD-01 сд-проигрыватель', 'Tascam CD-01 сд-проигрыватель',
  'Tascam', 'tascam', ARRAY['stage_accessory', 'media_player', 'tascam']::text[],
  1, 'шт', 800,
  NULL, 185, 'Tascam CD-01 сд-проигрыватель',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'STA-GENERIC-2', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'stage_accessory'),
  'cable_protector', 'Generic', 'капы 2х канальные', 'капы 2х канальные, резина, 1м',
  NULL, 'generic', ARRAY['stage_accessory', 'cable_protector']::text[],
  4, 'шт', 350,
  NULL, 186, 'капы 2х канальные, резина, 1м',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'STA-DKC', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'stage_accessory'),
  'cable_protector', 'DKC', 'кабель-канал напольный', 'DKC кабель-канал напольный, ПВХ, 2 м',
  'DKC', 'dkc', ARRAY['stage_accessory', 'cable_protector', 'dkc']::text[],
  8, 'шт', 200,
  NULL, 187, 'DKC кабель-канал напольный, ПВХ, 2 м',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'STA-GENERIC-R188', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'stage_accessory'),
  'weather_cover', 'Generic', 'Чехол А/С уличный влагозащитный черный', 'Чехол А/С уличный влагозащитный черный',
  NULL, 'generic', ARRAY['stage_accessory', 'weather_cover']::text[],
  4, 'шт', 150,
  NULL, 188, 'Чехол А/С уличный влагозащитный черный',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'STA-GENERIC-R189', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'stage_accessory'),
  'control_desk_screen', 'Generic', 'ширма', 'ширма пультовая высота 1,2м длина - до 5м, (черн/белая)',
  NULL, 'generic', ARRAY['stage_accessory', 'control_desk_screen']::text[],
  1, 'шт', 6000,
  NULL, 189, 'ширма пультовая высота 1,2м длина - до 5м, (черн/белая)',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'DJ-PIONEER-DJ-2-CDJ-850-DJM-800-KIT', true, 'kit',
  (SELECT id FROM categories WHERE code = 'dj'),
  'dj_player_mixer_kit', 'Pioneer DJ', '2× CDJ-850 + DJM-800 kit', 'Pioneer DJ kit: 2× CDJ-850 + DJM-800',
  'DJ playback', 'dj_analog_audio', ARRAY['dj', 'dj_player_mixer_kit', 'dj_playback']::text[],
  1, 'шт', 6000,
  'Kit composition: 2 media players + 1 mixer', 192, 'Pionier CDJ850+DJM800, комплект Ди-джейского оборудования',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'DJ-PIONEER-DJ-PIONEER-CDJ-2000', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'dj'),
  'dj_media_player', 'Pioneer DJ', 'Pioneer CDj-2000', 'Pioneer CDj-2000',
  'DJ playback', 'dj_analog_audio', ARRAY['dj', 'dj_media_player', 'dj_playback']::text[],
  2, 'шт', 3000,
  NULL, 193, 'Pioneer CDj-2000',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'DJ-PIONEER-DJ-PIONEER-CDJ-2000-NXS2', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'dj'),
  'dj_media_player', 'Pioneer DJ', 'Pioneer CDj-2000 nxs2', 'Pioneer CDj-2000 nxs2',
  'DJ playback', 'dj_analog_audio', ARRAY['dj', 'dj_media_player', 'dj_playback']::text[],
  2, 'шт', 4500,
  NULL, 194, 'Pioneer CDj-2000 nxs2',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'DJ-PIONEER-DJ-PIONEER-CDJ-900', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'dj'),
  'dj_media_player', 'Pioneer DJ', 'Pioneer CDj-900', 'Pioneer CDj-900',
  'DJ playback', 'dj_analog_audio', ARRAY['dj', 'dj_media_player', 'dj_playback']::text[],
  2, 'шт', 2500,
  NULL, 195, 'Pioneer CDj-900',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'DJ-PIONEER-DJ-M-800', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'dj'),
  'dj_mixer', 'Pioneer DJ', 'M-800', 'Pioneer DJM-800',
  'DJ playback', 'dj_analog_audio', ARRAY['dj', 'dj_mixer', 'dj_playback']::text[],
  1, 'шт', 2500,
  NULL, 196, 'Pioneer DJM-800',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'DJ-PIONEER-DJ-M-900NXS', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'dj'),
  'dj_mixer', 'Pioneer DJ', 'M-900nxs', 'Pioneer DJM-900nxs',
  'DJ playback', 'dj_analog_audio', ARRAY['dj', 'dj_mixer', 'dj_playback']::text[],
  1, 'шт', 3500,
  NULL, 197, 'Pioneer DJM-900nxs',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'DJ-PIONEER-DJ-M-900NXS2', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'dj'),
  'dj_mixer', 'Pioneer DJ', 'M-900nxs2', 'Pioneer DJM-900nxs2',
  'DJ playback', 'dj_analog_audio', ARRAY['dj', 'dj_mixer', 'dj_playback']::text[],
  1, 'шт', 4500,
  NULL, 198, 'Pioneer DJM-900nxs2',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'DJ-PROEL-SPEAKER-STAND', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'dj'),
  'speaker_stand', 'Proel', 'speaker stand', 'Proel speaker stand',
  'Proel', 'dj_analog_audio', ARRAY['dj', 'speaker_stand', 'proel']::text[],
  1, 'шт', 150,
  NULL, 201, 'Proel стойка для АС',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-ROBE-ROBIN-600-LEDWASH', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'moving_wash', 'Robe', 'ROBIN 600 LEDWash', 'Robe ROBIN 600 LEDWash',
  'Robe lighting', 'dmx_fixture', ARRAY['lighting', 'moving_wash', 'robe_lighting']::text[],
  14, 'шт', 3000,
  NULL, 219, 'Robe Robin600 LED Wash RGBW 36*10W',
  'verified', 'https://eshop.robe.cz/'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-ROBE-POINTE', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'moving_hybrid', 'Robe', 'Pointe', 'Robe Pointe moving light',
  'Robe lighting', 'dmx_fixture', ARRAY['lighting', 'moving_hybrid', 'robe_lighting']::text[],
  14, 'шт', 2600,
  NULL, 220, 'Robe Pointer 12R прибор полного движения "голова"',
  'verified', 'https://eshop.robe.cz/'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-ROBE-ROBIN-LEDBEAM-150', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'moving_beam', 'Robe', 'ROBIN LEDBeam 150', 'Robe ROBIN LEDBeam 150',
  'Robe lighting', 'dmx_fixture', ARRAY['lighting', 'moving_beam', 'robe_lighting']::text[],
  6, 'шт', 2800,
  NULL, 221, 'Robe Robin LEDBeam 150',
  'verified', 'https://eshop.robe.cz/'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-MARTIN-MAC-QUANTUM-PROFILE', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'moving_profile', 'Martin', 'MAC Quantum Profile', 'Martin MAC Quantum Profile',
  'Martin lighting', 'dmx_fixture', ARRAY['lighting', 'moving_profile', 'martin_lighting']::text[],
  12, 'шт', 4000,
  NULL, 222, 'Martin MAC Quantum Profile spot прибор полного движения',
  'verified', 'https://www.martin.com/en/support_downloads/products.html'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-MARTIN-MAC-AXIOM-HYBRID', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'moving_hybrid', 'Martin', 'MAC Axiom Hybrid', 'Martin MAC Axiom Hybrid',
  'Martin lighting', 'dmx_fixture', ARRAY['lighting', 'moving_hybrid', 'martin_lighting']::text[],
  24, 'шт', 4500,
  'Beam/spot with diffused wash; 2–44° zoom', 223, 'Martin MAC Axiom Hybride spot-beam-wash прибор',
  'verified', 'https://www.martin.com/en-US/products/mac-axiom-hybrid'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-MARTIN-MAC-QUANTUM-WASH', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'moving_wash', 'Martin', 'MAC Quantum Wash', 'Martin MAC Quantum Wash',
  'Martin lighting', 'dmx_fixture', ARRAY['lighting', 'moving_wash', 'martin_lighting']::text[],
  14, 'шт', 4000,
  NULL, 224, 'Martin MAC Quantum Wash прибор полного движения',
  'verified', 'https://www.martin.com/en/support_downloads/products.html'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-MARTIN-MAC-AURA', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'moving_wash', 'Martin', 'MAC Aura', 'Martin MAC Aura',
  'Martin lighting', 'dmx_fixture', ARRAY['lighting', 'moving_wash', 'martin_lighting']::text[],
  20, 'шт', 2400,
  NULL, 225, 'Martin MAC Aura прибор полного движения',
  'verified', 'https://www.martin.com/en/support_downloads/products.html'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-MARTIN-MAC-101', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'moving_wash', 'Martin', 'MAC 101', 'Martin MAC 101',
  'Martin lighting', 'dmx_fixture', ARRAY['lighting', 'moving_wash', 'martin_lighting']::text[],
  14, 'шт', 1500,
  NULL, 226, 'Martin MAC 101 прибор полного движения',
  'verified', 'https://www.martin.com/en/support_downloads/products.html'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-MARTIN-MAC-VIPER-PERFORMANCE', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'moving_profile', 'Martin', 'MAC Viper Performance', 'Martin MAC Viper Performance',
  'Martin lighting', 'dmx_fixture', ARRAY['lighting', 'moving_profile', 'martin_lighting']::text[],
  6, 'шт', 5000,
  NULL, 227, 'Martin MAC Viper Perfomance прибор полного движения',
  'verified', 'https://www.martin.com/en/support_downloads/products.html'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-MARTIN-RUSH-MH-3-BEAM', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'moving_beam', 'Martin', 'RUSH MH 3 Beam', 'Martin RUSH MH 3 Beam',
  'Martin lighting', 'dmx_fixture', ARRAY['lighting', 'moving_beam', 'martin_lighting']::text[],
  24, 'шт', 2100,
  NULL, 228, 'Martin Rush MH-3 прибор полного движения',
  'verified', 'https://www.martin.com/en/support_downloads/products.html'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-PORTMAN-P1-RETRO-LAMP', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'static_retro_fixture', 'Portman', 'P1 Retro Lamp', 'Portman P1 Retro Lamp',
  'Portman', 'dmx_fixture', ARRAY['lighting', 'static_retro_fixture', 'portman']::text[],
  0, 'шт', 4000,
  '7×230 W halogen; 7 DMX channels', 229, 'Portman P1 Ретро-прожектор статичного свечения 7 x 230W галоген',
  'verified', 'https://portmanlights.com/luminaires/p1-retro-lamp-o-2/'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-SVETOCH-UV-400', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'uv_fixture', 'Svetoch', 'UV 400', 'Svetoch UV 400 светильник ультрафиолетовый (PRC)',
  'Svetoch', 'dmx_fixture', ARRAY['lighting', 'uv_fixture', 'svetoch']::text[],
  3, 'шт', 1000,
  NULL, 231, 'Svetoch UV 400 светильник ультрафиолетовый (PRC)',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-GENERIC-MIRROR-BALL-40-CM', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'mirror_ball', 'Generic', 'mirror ball 40 cm', 'Noname mirror ball 40 cm with motor',
  NULL, 'dmx_fixture', ARRAY['lighting', 'mirror_ball']::text[],
  3, 'шт', 2500,
  NULL, 232, 'Elation Ball шар зеркальный 40см с приводом',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-DIALIGHTING-COB-BLINDER-2-100-W', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'blinder', 'DiaLighting', 'COB Blinder 2×100 W', 'DiaLighting COB Blinder 2×100 W',
  'DiaLighting', 'dmx_fixture', ARRAY['lighting', 'blinder', 'dialighting']::text[],
  6, 'шт', 1400,
  '2 DMX channels', 233, 'COB Blinder 2*100W',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-SHOWTEC-SUNSTRIP-ACTIVE-DMX', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'blinder', 'Showtec', 'SunStrip Active DMX', 'ShowTec SunStrip Active DMX',
  'Showtec', 'dmx_fixture', ARRAY['lighting', 'blinder', 'showtec']::text[],
  6, 'шт', 1400,
  NULL, 234, 'ShowTec SunStrip Active DMX',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-GENERIC-STROBE-1000', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'strobe', 'Generic', 'STROBE 1000', 'Noname STROBE 1000',
  NULL, 'dmx_fixture', ARRAY['lighting', 'strobe']::text[],
  8, 'шт', 3000,
  NULL, 235, 'IL-POWER STROBE 1000',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-COEMAR-C-4', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'strobe', 'Coemar', 'C-4', 'Coemar C-4, Стробоскоп 1500W, DMX',
  'Coemar', 'dmx_fixture', ARRAY['lighting', 'strobe', 'coemar']::text[],
  3, 'шт', 1200,
  NULL, 236, 'Coemar C-4, Стробоскоп 1500W, DMX',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-ROBE-FAZE-1000-FT', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'fazer', 'Robe', 'Faze 1000 FT', 'Robe Faze 1000 FT',
  'Robe lighting', 'dmx_fixture', ARRAY['lighting', 'fazer', 'robe_lighting']::text[],
  1, 'шт', 800,
  NULL, 238, 'Robe FZ-1000, генератор тумана 1000вт',
  'verified', 'https://www.robe.cz/res/downloads/user_manuals/User%20manual%20Faze%201000%20FT.pdf'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-INVOLIGHT-HZ-2500-PRO-HAZER', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'hazer', 'Involight', 'HZ-2500 PRO Hazer', 'Involight HZ-2500 PRO Hazer, генератор тумана 1500вт',
  'Involight', 'dmx_fixture', ARRAY['lighting', 'hazer', 'involight']::text[],
  1, 'шт', 2800,
  NULL, 239, 'Involight HZ-2500 PRO Hazer, генератор тумана 1500вт',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-SMOKE-FACTORY-TOUR-HAZER', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'hazer', 'Smoke Factory', 'Tour Hazer', 'Smoke Factory Tour Hazer, генератор тумана 1500вт',
  'Smoke Factory', 'dmx_fixture', ARRAY['lighting', 'hazer', 'smoke_factory']::text[],
  1, 'шт', 6500,
  NULL, 240, 'Smoke Factory Tour Hazer, генератор тумана 1500вт',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-DIFFUSION-DF-50', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'hazer', 'Diffusion', 'DF-50', 'Diffusion DF-50 hazer',
  'Diffusion', 'dmx_fixture', ARRAY['lighting', 'hazer', 'diffusion']::text[],
  1, 'шт', 8000,
  NULL, 241, 'Diffusion Hazer DF-50 Генератор тумана',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-MA-LIGHTING-GRANDMA2-FULL-SIZE', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'lighting_console', 'MA Lighting', 'grandMA2 full-size', 'MA Lighting grandMA2 full-size console',
  'MA Lighting', 'dmx_control', ARRAY['lighting', 'lighting_console', 'ma_lighting']::text[],
  1, 'шт', 25000,
  NULL, 242, 'Grand MA2 консоль управления световым оборудованием',
  'verified', 'https://help.malighting.com/grandMA2/en/help/key_introduction.html'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-HIGH-END-SYSTEMS-ROAD-HOG-4', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'lighting_console', 'High End Systems', 'Road Hog 4', 'High End Systems Road Hog 4 console',
  'High End Systems', 'dmx_control', ARRAY['lighting', 'lighting_console', 'high_end_systems']::text[],
  1, 'шт', 15000,
  NULL, 244, 'HES RoadHog4, пульт световой 2048 канала',
  'verified', 'https://www.etcconnect.com/webdocs/Controls/HOG/HTML/en/sect-about_manual.htm'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-HIGH-END-SYSTEMS-HEDGEHOG-4', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'lighting_console', 'High End Systems', 'HedgeHog 4', 'High End Systems HedgeHog 4 console',
  'High End Systems', 'dmx_control', ARRAY['lighting', 'lighting_console', 'high_end_systems']::text[],
  1, 'шт', 10000,
  NULL, 245, 'HES HedgeHog4, пульт световой 1024 канала',
  'verified', 'https://www.etcconnect.com/webdocs/Controls/HOG/HTML/en/sect-about_manual.htm'
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-SVETOCH-SA-4-DMX', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'dmx_splitter', 'Svetoch', 'SA-4усилитель-разветвитель DMX сигнала', 'Svetoch SA-4усилитель-разветвитель DMX сигнала',
  'Svetoch', 'dmx_fixture', ARRAY['lighting', 'dmx_splitter', 'svetoch']::text[],
  1, 'шт', 1000,
  NULL, 246, 'Svetoch SA-4усилитель-разветвитель DMX сигнала',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-GENERIC-WIRELESS-DMX-KIT-1-TX-4-RX', true, 'equipment',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'wireless_dmx', 'Generic', 'wireless DMX kit 1 TX + 4 RX', 'Noname wireless DMX kit (1 TX + 4 RX)',
  NULL, 'dmx_fixture', ARRAY['lighting', 'wireless_dmx']::text[],
  1, 'шт', 2600,
  NULL, 247, 'Wi-DMX система беспроводной передачи DMX-сигнала (1TX+4RX)',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  'LIG-GENERIC-LIGHTING-CABLING-KIT', true, 'kit',
  (SELECT id FROM categories WHERE code = 'lighting'),
  'lighting_cabling_kit', 'Generic', 'lighting cabling kit', 'Lighting equipment cabling kit',
  NULL, 'dmx_fixture', ARRAY['lighting', 'lighting_cabling_kit']::text[],
  1, 'шт', 1200,
  'Use 1 cabling kit per lighting package; manager may override price', 248, 'комплект коммутации светового оборудования',
  'normalized', NULL
) ON CONFLICT (item_id) DO UPDATE SET
  active = EXCLUDED.active,
  item_type = EXCLUDED.item_type,
  category_id = EXCLUDED.category_id,
  subcategory = EXCLUDED.subcategory,
  brand = EXCLUDED.brand,
  model = EXCLUDED.model,
  name = EXCLUDED.name,
  system_family = EXCLUDED.system_family,
  compatibility_group = EXCLUDED.compatibility_group,
  use_tags = EXCLUDED.use_tags,
  available_count = EXCLUDED.available_count,
  stock_unit = EXCLUDED.stock_unit,
  rental_price_day1_rub = EXCLUDED.rental_price_day1_rub,
  spec_summary = EXCLUDED.spec_summary,
  source_row = EXCLUDED.source_row,
  original_name = EXCLUDED.original_name,
  normalization_status = EXCLUDED.normalization_status,
  source_url = EXCLUDED.source_url,
  updated_at = now();

COMMIT;
