# Развёртывание Make Smeta на VPS

Production состоит из PostgreSQL, Directus, Next.js и Caddy. Caddy автоматически получает TLS-сертификаты, менеджерский интерфейс защищён Basic Auth, а Directus использует собственный экран входа.

## Что происходит при push в `main`

1. GitHub Actions устанавливает зависимости с lock-файлом.
2. Проверяет Prettier, ESLint и production build.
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
