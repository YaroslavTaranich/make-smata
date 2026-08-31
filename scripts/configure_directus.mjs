import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const scriptDirectory = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(scriptDirectory, '..');
const envPath = path.join(root, 'directus/.env');

const env = Object.fromEntries(
  fs.readFileSync(envPath, 'utf8')
    .split(/\r?\n/)
    .filter((line) => line && !line.startsWith('#'))
    .map((line) => {
      const separator = line.indexOf('=');
      return [line.slice(0, separator), line.slice(separator + 1)];
    }),
);

const baseUrl = 'http://localhost:8055';
const loginResponse = await fetch(`${baseUrl}/auth/login`, {
  method: 'POST',
  headers: { 'content-type': 'application/json' },
  body: JSON.stringify({
    email: env.DIRECTUS_ADMIN_EMAIL,
    password: env.DIRECTUS_ADMIN_PASSWORD,
  }),
});

if (!loginResponse.ok) {
  throw new Error(`Directus login failed: ${loginResponse.status} ${await loginResponse.text()}`);
}

const { data: loginData } = await loginResponse.json();
const headers = {
  authorization: `Bearer ${loginData.access_token}`,
  'content-type': 'application/json',
};

async function patch(endpoint, body) {
  const response = await fetch(`${baseUrl}${endpoint}`, {
    method: 'PATCH',
    headers,
    body: JSON.stringify(body),
  });
  if (!response.ok) throw new Error(`${endpoint}: ${response.status} ${await response.text()}`);
}

const collections = {
  catalog_items: ['inventory_2', 'Каталог: карточки оборудования и сводные остатки', '{{name}}'],
  categories: ['category', 'Категории каталога', '{{name}}'],
  partners: ['handshake', 'Партнёры и их очерёдность в автоподборе', '{{name}}'],
  stock_sources: ['warehouse', 'Собственные и партнёрские остатки, цены и приоритеты', '{{source_name}}'],
  bundle_templates: ['view_list', 'Базовые комплекты для типов мероприятий', '{{name}}'],
  bundle_template_items: ['playlist_add', 'Состав базовых комплектов', '{{role_name}}'],
  alternative_groups: ['swap_horiz', 'Группы взаимозаменяемого оборудования', '{{name}}'],
  alternative_group_items: ['low_priority', 'Модели и их приоритеты в группах', null],
  selection_rules: ['rule', 'Правила подбора по условиям заявки', '{{name}}'],
  item_dependencies: ['account_tree', 'Обязательные усилители, рамы, коммутация и персонал', null],
  estimates: ['request_quote', 'Сформированные сметы', '{{public_id}}'],
  estimate_items: ['receipt_long', 'Позиции смет', '{{item_name_snapshot}}'],
  inventory_reservations: ['event_busy', 'Резервы оборудования на даты', null],
  import_batches: ['upload_file', 'История импорта Excel', '{{source_filename}}'],
};

for (const [collection, [icon, note, displayTemplate]] of Object.entries(collections)) {
  await patch(`/collections/${collection}`, {
    meta: {
      icon,
      note,
      display_template: displayTemplate,
      accountability: 'all',
    },
  });
}

const fieldSettings = [
  ['catalog_items', 'id', { hidden: true, readonly: true }],
  ['catalog_items', 'item_id', { readonly: true, note: 'Стабильный ID для импорта из Excel' }],
  ['catalog_items', 'active', { interface: 'boolean', width: 'half' }],
  ['catalog_items', 'available_count', { interface: 'input', width: 'half', readonly: true, note: 'Сумма подтверждённых остатков из «Источников остатков»' }],
  ['catalog_items', 'rental_price_day1_rub', { interface: 'input', width: 'half', readonly: true, note: 'Цена из первого доступного источника, ₽' }],
  ['catalog_items', 'rental_price_next_day_rub', { interface: 'input', width: 'half', note: 'Цена за каждые следующие сутки, ₽' }],
  ['catalog_items', 'use_tags', { interface: 'tags', width: 'full' }],
  ['catalog_items', 'source_row', { readonly: true }],
  ['catalog_items', 'original_name', { readonly: true }],
  ['catalog_items', 'review_note', { interface: 'input-multiline', note: 'Что нужно проверить или донормализовать' }],
  ['catalog_items', 'estimate_billing_mode', { interface: 'select-dropdown', note: 'Обычный расчёт по дням сметы или персонал: люди × смены × ставка', options: { choices: [{ text: 'По дням сметы', value: 'standard' }, { text: 'Люди × смены', value: 'person_shift' }] } }],
  ['catalog_items', 'uses_rental_coefficients', { interface: 'boolean', note: 'Применять шкалу: 1-й день 1,0; 2-й 0,6; 3-й 0,5; последующие 0,4' }],
  ['catalog_items', 'created_at', { hidden: true, readonly: true }],
  ['catalog_items', 'updated_at', { readonly: true }],
  ['partners', 'id', { hidden: true, readonly: true }],
  ['partners', 'partner_id', { note: 'Стабильный системный ID, не менять после создания' }],
  ['partners', 'active', { interface: 'boolean', width: 'half' }],
  ['partners', 'selection_rank', { interface: 'input', width: 'half', note: 'Меньшее число — раньше предлагается' }],
  ['partners', 'created_at', { hidden: true, readonly: true }],
  ['partners', 'updated_at', { readonly: true }],
  ['stock_sources', 'id', { hidden: true, readonly: true }],
  ['stock_sources', 'source_id', { readonly: true, note: 'Стабильный ID источника' }],
  ['stock_sources', 'source_type', { interface: 'select-dropdown', options: { choices: [{ text: 'Свой склад', value: 'own' }, { text: 'Партнёр', value: 'partner' }] } }],
  ['stock_sources', 'source_assignment_status', { interface: 'select-dropdown', options: { choices: [{ text: 'Подтверждён', value: 'confirmed' }, { text: 'Не проверен', value: 'unconfirmed' }] } }],
  ['stock_sources', 'availability_status', { interface: 'select-dropdown', options: { choices: [{ text: 'Доступен', value: 'available' }, { text: 'По запросу', value: 'on_request' }, { text: 'Недоступен', value: 'unavailable' }] } }],
  ['stock_sources', 'price_basis', { interface: 'select-dropdown', options: { choices: [{ text: 'Первые сутки', value: 'day1' }, { text: 'Смена', value: 'shift' }, { text: 'Единица', value: 'unit' }, { text: 'Километр', value: 'km' }, { text: 'Человек', value: 'person' }] } }],
  ['stock_sources', 'available_count', { interface: 'input', width: 'half' }],
  ['stock_sources', 'base_price_rub', { interface: 'input', width: 'half', note: 'Цена источника, ₽' }],
  ['stock_sources', 'selection_rank', { interface: 'input', width: 'half', note: 'Меньшее число — раньше предлагается. Свой склад: 10.' }],
  ['stock_sources', 'active', { interface: 'boolean', width: 'half' }],
  ['stock_sources', 'created_at', { hidden: true, readonly: true }],
  ['stock_sources', 'updated_at', { readonly: true }],
  ['bundle_templates', 'id', { hidden: true, readonly: true }],
  ['bundle_templates', 'code', { note: 'Системный код латиницей, без пробелов' }],
  ['bundle_template_items', 'id', { hidden: true, readonly: true }],
  ['bundle_template_items', 'base_quantity', { interface: 'input', width: 'half' }],
  ['bundle_template_items', 'required', { interface: 'boolean', width: 'half' }],
  ['alternative_group_items', 'id', { hidden: true, readonly: true }],
  ['alternative_group_items', 'priority', { interface: 'input', note: 'Меньшее число выбирается первым' }],
  ['selection_rules', 'conditions', { interface: 'input-code', options: { language: 'json' } }],
  ['selection_rules', 'actions', { interface: 'input-code', options: { language: 'json' } }],
  ['estimate_items', 'line_total_rub', { readonly: true }],
  ['estimate_items', 'billing_mode', { readonly: true, note: 'Режим расчёта, зафиксированный при добавлении позиции' }],
  ['estimate_items', 'uses_rental_coefficients', { readonly: true, note: 'Применение многодневных коэффициентов, зафиксированное при добавлении позиции' }],
];

for (const [collection, field, meta] of fieldSettings) {
  await patch(`/fields/${collection}/${field}`, { meta });
}

const counts = {};
for (const collection of ['catalog_items', 'stock_sources', 'partners']) {
  const response = await fetch(`${baseUrl}/items/${collection}?aggregate[count]=*`, { headers });
  if (!response.ok) throw new Error(`${collection} check failed: ${response.status} ${await response.text()}`);
  counts[collection] = (await response.json()).data;
}

console.log(JSON.stringify({ configuredCollections: Object.keys(collections).length, counts }));
