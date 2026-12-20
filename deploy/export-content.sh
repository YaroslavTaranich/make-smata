#!/bin/sh
# Explicit source containers only. No accounts, auth tables, requests or estimates.
set -eu
umask 077
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
test "$#" = 1 || { echo "Usage: sh deploy/export-content.sh NEW_DIRECTORY" >&2; exit 1; }
case "${DOCKER_HOST:-$(docker context inspect --format '{{.Endpoints.docker.Host}}')}" in
  unix://*) ;;
  *) echo "Local Docker required" >&2; exit 1 ;;
esac
mkdir "$1"
out=$(cd "$1" && pwd)
initial="$root/../4stage/docs/content/initial"
(cd "$initial" && shasum -a 256 -c SHA256SUMS)
mkdir "$out/media"
tar -xzf "$initial/minio-objects.tar.gz" -C "$out/media"
docker exec "${CMS_SOURCE:-4stage-acceptance-postgres}" pg_dump -U "${CMS_SOURCE_USER:-postgres}" \
  -d "${CMS_SOURCE_DB:-4stage_acceptance_demo}" --data-only --no-owner --no-acl \
  -t 'public.pages*' -t 'public._pages_v*' -t 'public.media*' -t 'public.site_header*' > "$out/content.sql"
docker exec "${SMETA_SOURCE:?set SMETA_SOURCE to the catalog container}" pg_dump \
  -U "${SMETA_SOURCE_USER:-make_smeta}" -d "${SMETA_SOURCE_DB:-make_smeta}" --data-only --no-owner --no-acl \
  -t categories -t import_batches -t catalog_items -t partners -t stock_sources \
  -t alternative_groups -t alternative_group_items -t bundle_templates -t bundle_template_items \
  -t selection_rules -t item_dependencies > "$out/catalog.sql"
cd "$out"
grep -q '^COPY public.pages ' content.sql
grep -q '^COPY public.catalog_items ' catalog.sql
shasum -a 256 content.sql catalog.sql media/*.webp > SHA256SUMS
