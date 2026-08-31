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

compose() {
  docker compose --env-file "$env_file" -f "$compose_file" "$@"
}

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

echo "Starting PostgreSQL"
compose up -d postgres

echo "Applying database migrations"
compose run --rm migrate

echo "Starting application services"
compose up -d --no-deps --remove-orphans directus manager caddy

echo "Waiting for application health checks"
attempt=1
while [ "$attempt" -le 30 ]; do
  manager_health=$(compose ps --format json manager | grep -o '"Health":"[^"]*"' || true)
  directus_health=$(compose ps --format json directus | grep -o '"Health":"[^"]*"' || true)

  if echo "$manager_health" | grep -q healthy \
    && echo "$directus_health" | grep -q healthy; then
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
