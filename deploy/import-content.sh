# Sourced by rehearse.sh on a fresh, isolated project. Never target an existing installation.
case "$PREVIEW_HTTPS" in 39443|40443) ;; *) exit 1 ;; esac
snapshot="$root/.local/content-export"
(cd "$snapshot" && shasum -a 256 -c SHA256SUMS)
manager up -d --wait postgres
manager run --rm -e MIGRATE_THROUGH=8 migrate
catalog_sql() {
  manager exec -T postgres psql -Xq -U smeta -d smeta -v ON_ERROR_STOP=1 "$@"
}
{
  cat <<'SQL'
BEGIN;
DO $$ BEGIN
  IF to_regclass('public.directus_users') IS NOT NULL OR
     to_regclass('public.website_estimate_requests') IS NOT NULL OR
     EXISTS (SELECT FROM estimates) OR (SELECT count(*) FROM schema_migrations) <> 8
  THEN RAISE EXCEPTION 'Expected new, pre-009 staging database'; END IF;
END $$;
TRUNCATE categories, import_batches, catalog_items, partners, stock_sources,
  alternative_groups, alternative_group_items, bundle_templates, bundle_template_items,
  selection_rules, item_dependencies, estimates, estimate_items, inventory_reservations;
ALTER TABLE stock_sources DISABLE TRIGGER stock_sources_refresh_catalog_item;
SQL
  cat "$snapshot/catalog.sql"
  echo 'ALTER TABLE public.stock_sources ENABLE TRIGGER stock_sources_refresh_catalog_item;'
  echo 'COMMIT;'
} | catalog_sql
# The original database predates 009. Apply 009–011 normally, including the backline seed.
manager up -d --wait directus manager
site run --rm migrate
site run --rm storage-init
cms_sql() {
  site exec -T db psql -Xq -U payload -d payload -v ON_ERROR_STOP=1 "$@"
}
{
  cat <<'SQL'
BEGIN;
DO $$ BEGIN
  IF EXISTS (SELECT FROM pages) OR EXISTS (SELECT FROM media) OR EXISTS (SELECT FROM site_header)
  THEN RAISE EXCEPTION 'Expected empty CMS'; END IF;
END $$;
SQL
  cat "$snapshot/content.sql"
  echo 'COMMIT;'
} | cms_sql
for image in "$snapshot"/media/*.webp; do
  site run --no-deps --rm -T --entrypoint /bin/sh storage-init -ec '
    mc alias set local http://storage:9000 cms-media-user "$MEDIA_PASSWORD" >/dev/null
    mc pipe --attr "Content-Type=image/webp" "local/cms-media/$1"
  ' sh "$(basename "$image")" < "$image"
done
cms_sql -c 'SELECT slug, _status FROM pages ORDER BY id; SELECT count(*) AS versions FROM _pages_v;'
catalog_sql -c 'SELECT code,id FROM bundle_templates; SELECT count(*) AS catalog FROM catalog_items;'
test "$(catalog_sql -Atc 'SELECT (SELECT count(*) FROM estimates)+(SELECT count(*) FROM website_estimate_requests)+(SELECT count(*) FROM website_lead_events)')" = 0
