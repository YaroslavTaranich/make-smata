# Схема базы для конструктора смет

Базовая схема находится в `001_initial_schema.sql`. Миграция `005_inventory_sources.sql` добавляет собственные и партнёрские источники остатков. Схема рассчитана на PostgreSQL 15+ и Directus.

## Основные сущности

```mermaid
erDiagram
  categories ||--o{ catalog_items : contains
  import_batches ||--o{ catalog_items : imports
  catalog_items ||--o{ stock_sources : supplied_by
  partners o|--o{ stock_sources : provides
  alternative_groups ||--o{ alternative_group_items : contains
  catalog_items ||--o{ alternative_group_items : candidate
  bundle_templates ||--o{ bundle_template_items : contains
  catalog_items o|--o{ bundle_template_items : exact_item
  alternative_groups o|--o{ bundle_template_items : alternatives
  catalog_items ||--o{ item_dependencies : source
  bundle_templates o|--o{ estimates : selected_for
  estimates ||--o{ estimate_items : contains
  catalog_items o|--o{ estimate_items : selected_item
  estimates ||--o{ inventory_reservations : reserves
  catalog_items ||--o{ inventory_reservations : inventory
```

## Назначение таблиц

- `catalog_items` — единый каталог оборудования, персонала, транспорта, доставки и услуг. `item_id` переносится из Excel и остаётся стабильным ключом импорта. `available_count` и `rental_price_day1_rub` теперь сводные поля для обратной совместимости.
- `stock_sources` — остаток, цена, статус и приоритет для каждого собственного или партнёрского источника.
- `partners` — справочник партнёров с контактами и базовым приоритетом.
- `categories` — иерархический справочник категорий.
- `bundle_templates` — базовые комплекты: свадьба, конференция, концерт и т. п.
- `bundle_template_items` — роли внутри комплекта. Роль ссылается либо на конкретную позицию, либо на группу альтернатив.
- `alternative_groups` и `alternative_group_items` — взаимозаменяемое оборудование с приоритетом выбора.
- `selection_rules` — дополнительные правила в формате JSON: улица, количество гостей, сцена, DJ, ведущий и т. п.
- `item_dependencies` — обязательные зависимости: усилитель, рама, коммутация, оператор и прочее.
- `estimates` и `estimate_items` — история рассчитанных смет. Название и цена сохраняются snapshot-полями, поэтому старая смета не меняется после редактирования каталога.
- `inventory_reservations` — резервирование оборудования на даты. На первом этапе таблицу можно не использовать и проверять только `available_count`.
- `import_batches` — история загрузок Excel и статистика upsert.

## Соответствие листу `catalog`

| Excel | PostgreSQL |
|---|---|
| `item_id` | `catalog_items.item_id` |
| `active` | `catalog_items.active` |
| `item_type` | `catalog_items.item_type` |
| `category` | `categories.code` → `catalog_items.category_id` |
| `subcategory` | `catalog_items.subcategory` |
| `brand`, `model` | одноимённые поля |
| `normalized_name` | `catalog_items.name` |
| `system_family` | `catalog_items.system_family` |
| `compatibility_group` | `catalog_items.compatibility_group` |
| `use_tags` | `catalog_items.use_tags` (`text[]`) |
| `unit` | `catalog_items.stock_unit` |
| `spec_summary` | `catalog_items.spec_summary` |
| `source_row`, `original_name` | одноимённые поля |
| `normalization_status` | `catalog_items.normalization_status` |
| `source_url` | `catalog_items.source_url` |

`inventory_value_day1_rub` не хранится: это вычисляемое значение `available_count * rental_price_day1_rub`.

## Остатки и приоритеты

Количество и цена редактируются в `stock_sources`. Триггер PostgreSQL автоматически обновляет сводные поля в `catalog_items`, поэтому старые запросы Directus/n8n продолжают работать.

Автоподбор берёт только активные, подтверждённые и доступные источники с положительным остатком. Меньший `selection_rank` идёт раньше: свой склад — `10`, C-light — `100`, Promix — `150`.

## Как задаётся количество в комплекте

- `fixed`: всегда `base_quantity`.
- `per_guests`: `base_quantity + ceil(guests / step_size) * quantity_per_step`.
- `per_area`: аналогично, но шаг считается по площади.
- `per_stage`: аналогично, но по числу сцен/зон.
- `manual`: количество обязательно подтверждает менеджер.

После расчёта применяются `min_quantity` и `max_quantity`.

## Примеры правил

Для мероприятия на улице от 300 гостей:

```json
{
  "conditions": {
    "venue_type": "outdoor",
    "guests": { "gte": 300 }
  },
  "actions": [
    {
      "type": "add_role",
      "role_code": "audio_delay",
      "alternative_group": "audio_delay_speakers",
      "quantity": 2
    }
  ]
}
```

Один комплект коммутации на каждый световой комплект:

```json
{
  "conditions": {
    "has_category": "lighting"
  },
  "actions": [
    {
      "type": "add_item",
      "item_id": "LIG-GENERIC-LIGHTING-CABLING-KIT",
      "quantity": 1
    }
  ]
}
```

## Правила импорта Excel

1. Первый импорт создаёт категории и строки каталога.
2. Повторный импорт выполняет upsert исключительно по `item_id`.
3. Перед применением повторного импорта интерфейс должен показать diff.
4. Повторный импорт должен отдельно показать изменения карточек и изменения остатков/цен по источникам.
5. Excel остаётся форматом импорта/экспорта, а PostgreSQL становится главным источником данных.
