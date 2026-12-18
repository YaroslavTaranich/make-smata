# Развёртывание Make Smeta на VPS

[Ежедневная копия обоих проектов на Яндекс Диск и проверка восстановления](docs/backup.md). Подключается отдельно от дампов перед обновлением.

Для совместного запуска с 4stage сначала пройдите [чек-лист одного VPS](docs/first-vps.md). Ниже описан отдельный проект Make Smeta. Его запуск сам по себе не разворачивает сайт и Payload.

Production состоит из PostgreSQL, Directus, Next.js и Caddy. Caddy автоматически получает TLS-сертификаты, менеджерский интерфейс защищён Basic Auth, а Directus использует собственный экран входа.

## Что происходит при push в `main`

1. GitHub Actions устанавливает зависимости с lock-файлом.
2. Проверяет Prettier, ESLint, тесты расчёта и production-сборку.
3. Собирает минимальный Next.js standalone Docker image.
4. Публикует image с тегами commit SHA и `latest` в GHCR.
5. Передаёт на VPS Compose, Caddyfile, migration runner и SQL-миграции.
6. VPS создаёт резервную копию PostgreSQL, применяет только новые миграции и запускает новый image.
7. Деплой завершается успешно только после health checks Directus и приложения.

Изменение кода не перезаписывает рабочие данные: PostgreSQL, загрузки Directus и сертификаты Caddy находятся в именованных Docker volumes.

## 1. Подготовьте DNS и VPS

Создайте две A-записи, направленные на публичный IPv4 VPS:

- `smeta.taranich.online` — менеджерский интерфейс;
- `directus.smeta.taranich.online` — Directus.

Если у VPS настроен IPv6, аналогично добавьте AAAA-записи. На сервере должны быть Docker Engine, Compose plugin и открытые входящие порты `22`, `80`, `443`. Порты `80` и `443` должны приходить непосредственно на Caddy — тогда он автоматически получит и будет продлевать TLS-сертификаты для обоих доменов. Создайте пользователя для деплоя, добавьте его SSH-ключ и разрешите ему запуск Docker. Каталог по умолчанию:

```bash
sudo mkdir -p /opt/make-smeta
sudo chown "$USER":"$USER" /opt/make-smeta
```

## 2. Один раз настройте production environment

До первого запуска workflow один раз передайте на VPS production-конфигурацию из локальной копии репозитория:

```bash
cd /path/to/make-smeta
tar -czf /tmp/make-smeta-bootstrap.tar.gz \
  compose.production.yaml deploy database .env.production.example
scp /tmp/make-smeta-bootstrap.tar.gz VPS_USER@VPS_HOST:/tmp/
ssh VPS_USER@VPS_HOST \
  'tar -xzf /tmp/make-smeta-bootstrap.tar.gz -C /opt/make-smeta && chmod +x /opt/make-smeta/deploy/*.sh'
```

После этого создайте production environment:

```bash
cd /opt/make-smeta
cp .env.production.example .env.production
chmod 600 .env.production
```

Создайте секреты:

```bash
openssl rand -base64 36   # POSTGRES_PASSWORD
openssl rand -hex 32      # DIRECTUS_SECRET
openssl rand -base64 36   # DIRECTUS_ADMIN_PASSWORD
docker run --rm caddy:2-alpine caddy hash-password --plaintext 'пароль менеджера'
```

Заполните `.env.production`. Для текущего проекта домены уже указаны в шаблоне; замените `ACME_EMAIL` на свою почту для уведомлений центра сертификации. Хеш Basic Auth держите в одинарных кавычках, поскольку bcrypt содержит символы `$`:

```dotenv
MANAGER_BASIC_AUTH_HASH='$2a$14$...'
```

Файл `.env.production` хранится только на VPS и не заменяется workflow.

## 3. Дайте VPS доступ к Docker image

Самый простой вариант — сделать пакет `make-smeta-manager` публичным в настройках Packages GitHub. Для приватного пакета один раз выполните на VPS вход с fine-grained token, имеющим только `read:packages`:

```bash
echo 'GITHUB_TOKEN' | docker login ghcr.io -u GITHUB_USER --password-stdin
```

Docker сохранит credential пользователя деплоя; передавать registry token в workflow не потребуется.

## 4. Настройте GitHub Environment

Если каталог ещё не является Git-репозиторием, создайте приватный репозиторий GitHub и отправьте ветку `main`. Не добавляйте файлы, исключённые корневым `.gitignore`:

```bash
git init -b main
git add .
git commit -m "Prepare Make Smeta release"
git remote add origin git@github.com:OWNER/REPOSITORY.git
git push -u origin main
```

Затем создайте environment `production` и добавьте secrets:

- `VPS_HOST` — IP или hostname VPS;
- `VPS_PORT` — SSH-порт, обычно `22`;
- `VPS_USER` — пользователь деплоя;
- `VPS_SSH_KEY` — приватный ключ Ed25519;
- `VPS_KNOWN_HOSTS` — проверенная строка host key сервера.

Получить строку `known_hosts` с доверенной машины:

```bash
ssh-keyscan -p 22 your-vps.example.com
```

Сверьте fingerprint с консолью провайдера VPS до добавления значения. При нестандартном каталоге создайте repository variable `VPS_PATH`; значение по умолчанию — `/opt/make-smeta`.

## 5. Первый запуск

Откройте GitHub Actions → `Verify and deploy` → `Run workflow`. На пустом PostgreSQL migration runner последовательно применит все файлы из `database/` и запишет их в `schema_migrations`.

Проверка на VPS:

```bash
cd /opt/make-smeta
docker compose --env-file .env.production -f compose.production.yaml ps
docker compose --env-file .env.production -f compose.production.yaml logs --tail=100 manager directus caddy
```

После этого каждый push в `main` автоматически выпускает новую версию.

## Интеграция с 4stage

Сервер 4stage обращается к Next.js Make Smeta по HTTPS. Make Smeta обращается к Directus по внутренней сети Docker, используя серверные реквизиты `DIRECTUS_ADMIN_EMAIL` и `DIRECTUS_ADMIN_PASSWORD`. Directus подключается к PostgreSQL по `DB_HOST=postgres` с реквизитами базы. 4stage использует собственную базу для Payload. Порт PostgreSQL Make Smeta в production остаётся во внутренней сети.

Для маршрутов `/api/integration/*` Make Smeta проверяет заголовок `Authorization: Bearer <token>`. На остальных маршрутах менеджерского домена Caddy требует Basic Auth. Для каждого окружения задайте отдельный случайный токен, например через `openssl rand -hex 32`. Один и тот же токен для конкретного окружения хранится на сервере Make Smeta как `FOURSTAGE_INTEGRATION_TOKEN` и на сервере 4stage. В браузер и Git передавать его не нужно.

### Сначала локальная проверка

1. Поднимите локальный Directus и PostgreSQL из `directus/compose.yaml`. Для уже инициализированной локальной базы примените отсутствующие миграции по порядку до `011_page_leads.sql` включительно и перезапустите Directus.
2. Запустите Make Smeta с Node.js 24. Задайте локальный `FOURSTAGE_INTEGRATION_TOKEN` в `manager-app/.env.local`. Для 4stage задайте адрес сервера Make Smeta и тот же токен в серверном окружении. Если 4stage запускается в контейнере, используйте адрес, доступный из контейнера. Выберите разные порты для приложений.
3. Проверьте Make Smeta через `yarn verify` и локальный тест `node tests/integration-smoke.mjs` по [инструкции интеграции](docs/4stage-integration.md). Тест создаёт данные, поэтому запускайте его на отдельной локальной базе.
4. Для совместной проверки A12 используйте только одноразовые локальные базы. В соседнем репозитории `4stage` подготовьте [таблицу лимита и настройки web](../4stage/docs/lead-forms.md), установите зависимости и Chromium Playwright. В Payload нужны тестовый пользователь и опубликованная главная. В Make Smeta нужны активные стартовые комплекты свадьбы и бэклайна. Запустите три приложения, Directus и PostgreSQL. Используйте один токен интеграции на всех трёх серверах, а в CMS и web задайте `MAKE_SMETA_URL` локального менеджера.
5. Из `manager-app` запустите команду ниже с Node 24. В окружении процесса должны быть экспортированы `DIRECTUS_ADMIN_EMAIL`, `DIRECTUS_ADMIN_PASSWORD`, `FOURSTAGE_INTEGRATION_TOKEN`, `CMS_TEST_EMAIL`, `CMS_TEST_PASSWORD` и при необходимости `CHROMIUM_PATH`. Адреса замените на свои локальные порты. Значение SITE_URL должно совпадать с настройкой web.

```bash
FIRST_STAGE_SMOKE=1 SITE_URL=http://127.0.0.1:35480 \
  PAYLOAD_URL=http://127.0.0.1:35481 SMETA_TEST_URL=http://127.0.0.1:35482 \
  DIRECTUS_URL=http://127.0.0.1:38579 node tests/integration-smoke.mjs
```

Каждый запуск публикует новую страницу и создаёт заявки, события и сметы. Не подключайте обработчик внешних уведомлений. После проверки остановите временный стенд. [Результаты и границы прогона](docs/4stage-integration.md#локальная-приёмка-a12).

### Затем выпуск

1. После совместного локального прогона добавьте production-токен в `.env.production` на VPS Make Smeta и в серверное окружение 4stage. Базовый URL Make Smeta на стороне 4stage должен использовать HTTPS.
2. Сначала выпустите Make Smeta через существующий workflow. Он создаст резервную копию PostgreSQL, применит миграции и дождётся проверок готовности. При первом выпуске интеграции перезапустите Directus после миграций, чтобы перечитать схему, и перезагрузите конфигурацию Caddy, если контейнер продолжает работать со старым Caddyfile.
3. На production проверьте чтение списка комплектов с серверным токеном, ответ `401` без токена и Basic Auth на менеджерских страницах.
4. Выпустите 4stage. Проверьте получение комплекта в CMS, затем отправьте одну согласованную тестовую заявку и проверьте черновик и уведомление менеджеру. После проверки опубликуйте пилотные предложения.

## Перенос текущей локальной базы

Начальные SQL-файлы создают каталог, но не содержат все оперативные изменения и сметы из локальной базы. Если на VPS нужна точная копия текущего состояния, переносите её один раз вручную, а не через CI.

Создайте dump локально:

```bash
cd directus
docker compose exec -T postgres sh -c \
  'pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Fc' \
  > make-smeta-current.dump
scp make-smeta-current.dump VPS_USER@VPS_HOST:/opt/make-smeta/
```

Сначала выполните обычный первый deploy, чтобы создать `schema_migrations`. Затем остановите приложение и восстановите dump. Команда ниже заменяет production-базу данными из dump, поэтому перед ней обязательно сохраните автоматический backup из `/opt/make-smeta/backups`:

Важно: после полного восстановления Directus использует администратора и хеш пароля из dump. Значения `DIRECTUS_ADMIN_EMAIL` и `DIRECTUS_ADMIN_PASSWORD` в `.env.production` должны соответствовать этой учётной записи, иначе менеджерское приложение не сможет подключиться к Directus.

```bash
cd /opt/make-smeta
docker compose --env-file .env.production -f compose.production.yaml stop manager directus
docker compose --env-file .env.production -f compose.production.yaml exec -T postgres \
  pg_restore --clean --if-exists --no-owner \
  -U make_smeta -d make_smeta < make-smeta-current.dump
MANAGER_IMAGE="$(grep '^MANAGER_IMAGE=' .env.production | cut -d= -f2-)" ./deploy/deploy.sh
```

Если имя базы или пользователь отличаются, замените `make_smeta` в команде значениями из `.env.production`.

## Резервные копии и откат

Перед релизом создаётся `backups/postgres-YYYYMMDDTHHMMSSZ.dump`; файлы старше 14 дней удаляются. Дополнительно настройте копирование backup за пределы VPS.

Откат приложения не требует отката данных: укажите предыдущий SHA image и запустите deploy:

```bash
cd /opt/make-smeta
MANAGER_IMAGE=ghcr.io/OWNER/make-smeta-manager:PREVIOUS_SHA ./deploy/deploy.sh
```

SQL-миграции автоматически назад не откатываются. Для аварийного восстановления остановите приложение и восстановите нужный dump через `pg_restore`.

## Важные ограничения текущего релиза

- В Next.js пока нет собственной сессии пользователя и разделения ролей. Basic Auth Caddy обязателен до реализации полноценного входа.
- Next.js использует серверную учётную запись Directus. Не публикуйте её значения в переменных `NEXT_PUBLIC_*`.
- Не открывайте порты PostgreSQL `5432` и Directus `8055` напрямую в firewall; доступ снаружи идёт только через Caddy.
