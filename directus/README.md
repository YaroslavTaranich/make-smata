# Локальная админка Directus

## Запуск

```bash
cd /Users/taranich/Documents/make-smeta/directus
docker compose up -d
```

Админка: http://localhost:8055

Локальный пользователь: `admin@example.com`. Пароль находится в `.env`. Эти значения предназначены только для локальной разработки. Перед переносом на сервер обязательно замените все пароли и `DIRECTUS_SECRET`.

## Что будет доступно

- `catalog_items` — каталог и сводные остатки/цены;
- `stock_sources` — остатки, цены и приоритеты своего склада и партнёров;
- `partners` — справочник партнёров;
- `bundle_templates` — базовые комплекты;
- `bundle_template_items` — позиции базового комплекта;
- `alternative_groups` — группы взаимозаменяемого оборудования;
- `alternative_group_items` — приоритет моделей в группе;
- `selection_rules` — правила подбора;
- `estimates` и `estimate_items` — история смет;
- `inventory_reservations` — резервы на даты.

При первом создании Docker volume PostgreSQL автоматически применяет схему и загружает 276 активных позиций и 276 источников. Повторный `docker compose up` данные не дублирует.

## Важно

SQL-файлы из `database/` выполняются PostgreSQL только при создании пустого volume. После изменения схемы существующей базы миграции нужно применять отдельно.

В текущей локальной базе `005_inventory_sources.sql` и `006_catalog_sources_seed.sql` уже применены 29.08.2026. Резервная копия до миграции хранится в `outputs/01a04ccb-84e2-71f2-897b-3fa044cee029/pre_inventory_sources_20260829.dump`.
