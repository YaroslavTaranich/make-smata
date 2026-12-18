#!/bin/sh
set -eu

psql -v ON_ERROR_STOP=1 <<'SQL'
CREATE TABLE IF NOT EXISTS schema_migrations (
  filename text PRIMARY KEY,
  applied_at timestamptz NOT NULL DEFAULT now()
);
SQL

for migration in /migrations/[0-9][0-9][0-9]_*.sql; do
  filename=$(basename "$migration")
  # Only used on a fresh staging volume when importing a pre-009 catalog.
  if [ -n "${MIGRATE_THROUGH:-}" ] && [ "${filename%%_*}" -gt "$MIGRATE_THROUGH" ]; then
    break
  fi
  applied=$(psql -v ON_ERROR_STOP=1 -tAc \
    "SELECT EXISTS (SELECT 1 FROM schema_migrations WHERE filename = '$filename')")

  if [ "$applied" = "t" ]; then
    echo "Skipping already applied migration: $filename"
    continue
  fi

  echo "Applying migration: $filename"
  psql -v ON_ERROR_STOP=1 -f "$migration"
  psql -v ON_ERROR_STOP=1 -c \
    "INSERT INTO schema_migrations (filename) VALUES ('$filename')"
done
