#!/bin/sh
set -eu

project_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
compose_file="$project_dir/compose.production.yaml"
env_file="$project_dir/.env.production"
backup_dir="$project_dir/backups"

if [ ! -f "$env_file" ]; then
  echo "Missing $env_file. Copy .env.production.example and fill in production values." >&2
  exit 1
fi

shared=0
if grep -qx 'SHARED_VPS=1' "$env_file"; then
  shared=1
fi

compose() {
  if [ "$shared" = 1 ]; then
    set -- -f "$project_dir/deploy/compose.shared.yaml" "$@"
  fi
  docker compose --env-file "$env_file" -f "$compose_file" "$@"
}

compose config -q
umask 077
mkdir -p "$backup_dir"

if compose ps --status running --services | grep -qx postgres; then
  timestamp=$(date -u +%Y%m%dT%H%M%SZ)
  echo "Creating PostgreSQL backup: $timestamp"
  compose exec -T postgres sh -c \
    'pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Fc' \
    > "$backup_dir/postgres-$timestamp.dump"
  find "$backup_dir" -type f -name 'postgres-*.dump' -mtime +14 -delete
fi

echo "Pulling production images"
compose pull
compose run --rm --no-deps caddy caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile

echo "Starting PostgreSQL"
compose up -d postgres

echo "Applying database migrations"
compose run --rm migrate

echo "Starting application services"
compose up -d --no-deps directus manager
compose up -d --no-deps --wait caddy
attempt=1
until compose exec -T caddy caddy reload --config /etc/caddy/Caddyfile --adapter caddyfile; do
  [ "$attempt" -lt 5 ] || exit 1
  sleep 2
  attempt=$((attempt + 1))
done

echo "Waiting for application health checks"
attempt=1
while [ "$attempt" -le 30 ]; do
  manager_health=$(compose ps --format '{{.Health}}' manager)
  directus_health=$(compose ps --format '{{.Health}}' directus)

  caddy_health=healthy
  if [ "$shared" = 1 ]; then
    caddy_health=$(compose ps --format '{{.Health}}' caddy)
  fi
  if [ "$manager_health" = healthy ] && [ "$directus_health" = healthy ] && [ "$caddy_health" = healthy ]; then
    compose ps
    echo "Deployment completed successfully"
    exit 0
  fi

  sleep 5
  attempt=$((attempt + 1))
done

compose ps
echo "Services did not become healthy in time" >&2
exit 1
