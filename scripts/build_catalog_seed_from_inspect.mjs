import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const scriptDirectory = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(scriptDirectory, '..');
const inputPath = path.join(root, 'outputs/normalized_catalog_20260825/normalized_equipment_catalog.xlsx.inspect.ndjson');
const outputPath = path.join(root, 'database/002_catalog_seed.sql');

const records = fs.readFileSync(inputPath, 'utf8')
  .split(/\r?\n/)
  .filter(Boolean)
  .map((line) => JSON.parse(line));

const catalog = records.find((record) => record.kind === 'table' && record.sheet === 'catalog');
if (!catalog) throw new Error('catalog table not found in inspect NDJSON');

const [headers, ...values] = catalog.values;
const rows = values.map((valuesRow) => Object.fromEntries(headers.map((header, index) => [header, valuesRow[index]])));

const sqlString = (value) => value === null || value === undefined || value === ''
  ? 'NULL'
  : `'${String(value).replaceAll("'", "''")}'`;
const sqlNumber = (value) => value === null || value === undefined || value === '' ? 'NULL' : String(Number(value));
const sqlBool = (value) => value === true || value === 1 || value === '1' ? 'true' : 'false';
const sqlArray = (value) => {
  const tags = String(value ?? '').split(',').map((tag) => tag.trim()).filter(Boolean);
  return tags.length ? `ARRAY[${tags.map(sqlString).join(', ')}]::text[]` : `ARRAY[]::text[]`;
};

const categories = [...new Set(rows.map((row) => row.category).filter(Boolean))].sort();
const parts = [
  '-- Generated from normalized_equipment_catalog.xlsx.inspect.ndjson. Do not edit manually.',
  'BEGIN;',
  '',
  ...categories.map((code) => `INSERT INTO categories (code, name) VALUES (${sqlString(code)}, ${sqlString(code)}) ON CONFLICT (code) DO NOTHING;`),
  '',
];

for (const row of rows) {
  parts.push(`INSERT INTO catalog_items (
  item_id, active, item_type, category_id, subcategory, brand, model, name,
  system_family, compatibility_group, use_tags, available_count, stock_unit,
  rental_price_day1_rub, spec_summary, source_row, original_name,
  normalization_status, source_url
) VALUES (
  ${sqlString(row.item_id)}, ${sqlBool(row.active)}, ${sqlString(row.item_type)},
  (SELECT id FROM categories WHERE code = ${sqlString(row.category)}),
  ${sqlString(row.subcategory)}, ${sqlString(row.brand)}, ${sqlString(row.model)}, ${sqlString(row.normalized_name)},
  ${sqlString(row.system_family)}, ${sqlString(row.compatibility_group)}, ${sqlArray(row.use_tags)},
  ${sqlNumber(row.available_count)}, ${sqlString(row.unit || 'шт')}, ${sqlNumber(row.rental_price_day1_rub) ?? 0},
  ${sqlString(row.spec_summary)}, ${sqlNumber(row.source_row)}, ${sqlString(row.original_name)},
  ${sqlString(row.normalization_status)}, ${sqlString(row.source_url)}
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
`);
}

parts.push('COMMIT;', '');
fs.writeFileSync(outputPath, parts.join('\n'));
console.log(JSON.stringify({ outputPath, rowCount: rows.length, categoryCount: categories.length }));
