import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const scriptDirectory = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(scriptDirectory, '..');
const inputPath = path.join(root, 'outputs/01a04ccb-84e2-71f2-897b-3fa044cee029/normalized_catalog_data.json');
const outputPath = path.join(root, 'database/006_catalog_sources_seed.sql');
const payload = JSON.parse(fs.readFileSync(inputPath, 'utf8'));

function records(section) {
  return section.rows.map((row) => Object.fromEntries(section.headers.map((header, index) => [header, row[index]])));
}

function sqlText(value) {
  return value === null || value === undefined || value === ''
    ? 'NULL'
    : `'${String(value).replaceAll("'", "''")}'`;
}

function sqlNumber(value, fallback = 'NULL') {
  return value === null || value === undefined || value === '' || !Number.isFinite(Number(value))
    ? fallback
    : String(Number(value));
}

function sqlBoolean(value) {
  return value ? 'true' : 'false';
}

function sqlArray(value) {
  const values = String(value ?? '').split(',').map((part) => part.trim()).filter(Boolean);
  return `ARRAY[${values.map(sqlText).join(', ')}]::text[]`;
}

const categoryNames = {
  audio: 'Звук',
  backline: 'Бэклайн',
  dj: 'DJ',
  lighting: 'Свет',
  stage_accessory: 'Дополнительное оборудование',
  stage: 'Сценические конструкции',
  power: 'Электрокоммутация',
  consumable: 'Расходные материалы',
  personnel: 'Персонал и услуги',
  transport: 'Транспорт',
};

const billingUnits = {
  day1: 'item_day',
  shift: 'shift',
  unit: 'fixed',
  km: 'kilometer',
  person: 'fixed',
};

const catalog = records(payload.catalog);
const sources = records(payload.stock_sources);
const partners = records(payload.partners);
const sourceByItemId = new Map(sources.map((source) => [source.item_id, source]));
const categories = [...new Set(catalog.map((item) => item.category))].sort();
const checksum = 'normalized-catalog-with-sources-2026-08-29-v1';
const batchId = `(SELECT id FROM import_batches WHERE source_checksum = ${sqlText(checksum)} ORDER BY created_at LIMIT 1)`;

const statements = [
  'BEGIN;',
  '',
  `INSERT INTO import_batches (source_filename, source_checksum, status, rows_total)`,
  `SELECT ${sqlText(payload.source_filename)}, ${sqlText(checksum)}, 'running', ${catalog.length}`,
  `WHERE NOT EXISTS (SELECT 1 FROM import_batches WHERE source_checksum = ${sqlText(checksum)});`,
  '',
];

categories.forEach((code, index) => {
  statements.push(
    `INSERT INTO categories (code, name, sort_order, active)`,
    `VALUES (${sqlText(code)}, ${sqlText(categoryNames[code] ?? code)}, ${(index + 1) * 10}, true)`,
    `ON CONFLICT (code) DO UPDATE SET name = EXCLUDED.name, active = true, updated_at = now();`,
    '',
  );
});

partners.forEach((partner) => {
  statements.push(
    `INSERT INTO partners (partner_id, name, active, selection_rank, contact_person, phone, email, notes)`,
    `VALUES (${sqlText(partner.partner_id)}, ${sqlText(partner.partner_name)}, ${sqlBoolean(partner.active)}, ${sqlNumber(partner.selection_rank, '100')}, ${sqlText(partner.contact_person)}, ${sqlText(partner.phone)}, ${sqlText(partner.email)}, ${sqlText(partner.notes)})`,
    `ON CONFLICT (partner_id) DO UPDATE SET name = EXCLUDED.name, active = EXCLUDED.active, selection_rank = EXCLUDED.selection_rank, contact_person = EXCLUDED.contact_person, phone = EXCLUDED.phone, email = EXCLUDED.email, notes = EXCLUDED.notes, updated_at = now();`,
    '',
  );
});

catalog.forEach((item) => {
  const source = sourceByItemId.get(item.item_id);
  if (!source) throw new Error(`Missing stock source for ${item.item_id}`);
  const billingUnit = billingUnits[source.price_basis] ?? 'item_day';
  statements.push(
    `INSERT INTO catalog_items (item_id, active, item_type, category_id, subcategory, brand, model, name, description, system_family, compatibility_group, use_tags, available_count, stock_unit, rental_price_day1_rub, billing_unit, spec_summary, original_name, source_row, normalization_status, review_note, source_url, imported_from)`,
    `VALUES (${sqlText(item.item_id)}, ${sqlBoolean(item.active)}, ${sqlText(item.item_type)}::catalog_item_type, (SELECT id FROM categories WHERE code = ${sqlText(item.category)}), ${sqlText(item.subcategory)}, ${sqlText(item.brand)}, ${sqlText(item.model)}, ${sqlText(item.normalized_name)}, NULL, ${sqlText(item.system_family)}, ${sqlText(item.compatibility_group)}, ${sqlArray(item.use_tags)}, ${sqlNumber(source.available_count, '0')}, ${sqlText(item.unit ?? source.unit ?? 'шт')}, ${sqlNumber(source.base_price_rub, '0')}, ${sqlText(billingUnit)}::price_unit, ${sqlText(item.spec_summary)}, ${sqlText(item.original_name)}, ${sqlNumber(item.source_row)}, ${sqlText(item.normalization_status)}, ${sqlText(item.review_note)}, ${sqlText(item.source_url)}, ${batchId})`,
    `ON CONFLICT (item_id) DO UPDATE SET active = EXCLUDED.active, item_type = EXCLUDED.item_type, category_id = EXCLUDED.category_id, subcategory = EXCLUDED.subcategory, brand = EXCLUDED.brand, model = EXCLUDED.model, name = EXCLUDED.name, description = EXCLUDED.description, system_family = EXCLUDED.system_family, compatibility_group = EXCLUDED.compatibility_group, use_tags = EXCLUDED.use_tags, available_count = EXCLUDED.available_count, stock_unit = EXCLUDED.stock_unit, rental_price_day1_rub = EXCLUDED.rental_price_day1_rub, billing_unit = EXCLUDED.billing_unit, spec_summary = EXCLUDED.spec_summary, original_name = EXCLUDED.original_name, source_row = EXCLUDED.source_row, normalization_status = EXCLUDED.normalization_status, review_note = EXCLUDED.review_note, source_url = EXCLUDED.source_url, imported_from = EXCLUDED.imported_from, updated_at = now();`,
    '',
  );
});

if (payload.legacy_removed_item_ids.length) {
  statements.push(
    `UPDATE catalog_items SET active = false, updated_at = now()`,
    `WHERE item_id IN (${payload.legacy_removed_item_ids.map(sqlText).join(', ')});`,
    '',
  );
}

sources.forEach((source) => {
  const partnerId = source.partner_id
    ? `(SELECT id FROM partners WHERE partner_id = ${sqlText(source.partner_id)})`
    : 'NULL';
  const confirmedDate = source.last_confirmed_on ? sqlText(String(source.last_confirmed_on).slice(0, 10)) : 'NULL';
  statements.push(
    `INSERT INTO stock_sources (source_id, catalog_item_id, source_type, source_assignment_status, partner_id, source_name, available_count, stock_unit, availability_status, base_price_rub, price_basis, selection_rank, active, last_confirmed_on, notes, imported_from)`,
    `VALUES (${sqlText(source.source_id)}, (SELECT id FROM catalog_items WHERE item_id = ${sqlText(source.item_id)}), ${sqlText(source.source_type)}::stock_source_type, ${sqlText(source.source_assignment_status)}::stock_assignment_status, ${partnerId}, ${sqlText(source.source_name)}, ${sqlNumber(source.available_count, '0')}, ${sqlText(source.unit ?? 'шт')}, ${sqlText(source.availability_status)}::stock_availability_status, ${sqlNumber(source.base_price_rub, '0')}, ${sqlText(source.price_basis)}::stock_price_basis, ${sqlNumber(source.selection_rank, '10')}, ${sqlBoolean(source.active)}, ${confirmedDate}::date, ${sqlText(source.notes)}, ${batchId})`,
    `ON CONFLICT (source_id) DO UPDATE SET catalog_item_id = EXCLUDED.catalog_item_id, source_type = EXCLUDED.source_type, source_assignment_status = EXCLUDED.source_assignment_status, partner_id = EXCLUDED.partner_id, source_name = EXCLUDED.source_name, available_count = EXCLUDED.available_count, stock_unit = EXCLUDED.stock_unit, availability_status = EXCLUDED.availability_status, base_price_rub = EXCLUDED.base_price_rub, price_basis = EXCLUDED.price_basis, selection_rank = EXCLUDED.selection_rank, active = EXCLUDED.active, last_confirmed_on = EXCLUDED.last_confirmed_on, notes = EXCLUDED.notes, imported_from = EXCLUDED.imported_from, updated_at = now();`,
    '',
  );
});

statements.push(
  `UPDATE import_batches SET status = 'completed', rows_inserted = ${catalog.length}, rows_updated = 0, rows_skipped = 0, completed_at = now() WHERE id = ${batchId};`,
  '',
  'COMMIT;',
  '',
);

fs.writeFileSync(outputPath, statements.join('\n'));
console.log(JSON.stringify({ outputPath, catalog: catalog.length, sources: sources.length, partners: partners.length, deactivated: payload.legacy_removed_item_ids.length }));
