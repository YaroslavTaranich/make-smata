# Sourced only from rehearse.sh drill cycle, with local disposable networks and volumes.
test "$state" = "$root/.local/d8-preview"
test "$PREVIEW_HTTPS" = 40443
export D8_PROJECT="$id-site"
work=$(mktemp -d "$root/.local/d8-cycle-XXXXXXXX")
trap 'rm -rf "$work"' EXIT
old_manager=$MANAGER_IMAGE
new_manager="local-d8/manager:$id"
next_web="local-d8/web:$id"
next_cms="local-d8/cms:$id"
old=$(printf '%040d-1-1' 1)
new=$(printf '%040d-2-1' 2)
sql() {
  manager exec -T postgres psql -XAtq -U smeta -d smeta -v ON_ERROR_STOP=1 -c "$1"
}
schema_history() {
  sql 'SELECT filename FROM schema_migrations ORDER BY filename'
}
image_matches() {
  test "$(docker inspect --format '{{.Image}}' "$1")" = "$(docker image inspect --format '{{.Id}}' "$2")"
}
variant() {
  printf 'FROM %s\nLABEL local.d8="%s"\n' "$1" "$id" | docker build -q -t "$2" -
  test "$(docker image inspect --format '{{.Id}}' "$1")" != "$(docker image inspect --format '{{.Id}}' "$2")"
}
release() {
  dest="$work/releases/$1"
  mkdir -p "$dest/deploy" "$dest/scripts"
  cp "$stage/compose.production.yaml" "$dest/"
  cp "$stage/deploy/guard.sql" "$stage/deploy/nginx.conf" "$dest/deploy/"
  cp "$stage/scripts/lead-limit.sql" "$dest/scripts/"
  printf 'WEB_IMAGE=%s\nCMS_IMAGE=%s\nCMS_MIGRATION_IMAGE=%s\n' "$2" "$3" "$CMS_MIGRATION_IMAGE" > "$dest/release.env"
  # Adapt only the environment and registry preflight in a throwaway copy.
  # The migration, database dumps, activation and rollback code is from 4stage.
  python3 - "$stage/deploy/release.sh" "$dest/deploy/release.sh" <<'PY'
from pathlib import Path
import sys
source = Path(sys.argv[1]).read_text()
a = source.index("unset WEB_IMAGE")
b = source.index('mkdir "$base/.deploy-lock"')
c = source.index('compose() {')
d = source.index('schema() {')
assert a < b < c < d
Path(sys.argv[2]).write_text(source[:a] + """unset WEB_IMAGE CMS_IMAGE CMS_MIGRATION_IMAGE
[[ "$D8_PROJECT" =~ ^d123-[a-f0-9]{10}-site$ && "$PUBLIC_PORT_SUFFIX" == :40443 ]] || exit 2
""" + source[b:c] + """compose() {
  docker compose -p "$D8_PROJECT" --env-file "$active/release.env" -f "$active/compose.production.yaml" "$@"
}
prepare() {
  active=$1
  compose config -q || return 1
  compose run --rm --no-deps proxy nginx -t || return 1
}
""" + source[d:])
PY
}
deploy_site() {
  bash "$work/releases/$1/deploy/release.sh" "$2"
  test "$(cat "$work/current")" = "$1"
}
deploy_manager() {
  export MANAGER_IMAGE="$1"
  manager up --no-deps --no-build -d --wait --wait-timeout 120 manager
  image_matches "$id-manager-manager-1" "$1"
}
submit() {
  case "$(sql "SELECT count(*) FROM website_estimate_requests WHERE form_variant='$1'")" in
    0) node deploy/check-drill.mjs "$1" ;;
    1) echo "Resuming with existing $1 request" ;;
    *) exit 1 ;;
  esac
}

variant "$old_manager" "$new_manager"
variant "$WEB_IMAGE" "$next_web"
variant "$CMS_IMAGE" "$next_cms"
release "$old" "$WEB_IMAGE" "$CMS_IMAGE"
release "$new" "$next_web" "$next_cms"
deploy_manager "$old_manager"
deploy_site "$old" deploy
schema_history > "$work/schema"
test -s "$work/schema"
submit short
age-keygen -o "$work/key" 2>/dev/null
BACKUP_DIR="$work/backup" BACKUP_RECIPIENT="$(age-keygen -y "$work/key")" \
  MANAGER_PROJECT="$id-manager" SITE_PROJECT="$id-site" bash deploy/backup/backup.sh create
manager run --rm --no-deps migrate
schema_history > "$work/after"
cmp "$work/schema" "$work/after"
deploy_manager "$new_manager"
deploy_site "$new" deploy
image_matches "$id-site-web-1" "$next_web"
image_matches "$id-site-cms-1" "$next_cms"
submit extended
requests='COPY (SELECT * FROM website_estimate_requests ORDER BY id) TO STDOUT'
sql "$requests" > "$work/before-rollback"
test "$(sql 'SELECT count(*) FROM website_estimate_requests')" = 2
test "$(sql 'SELECT count(*) FROM estimates')" = 0
deploy_site "$old" rollback
schema_history > "$work/rollback"
cmp "$work/schema" "$work/rollback"
deploy_manager "$old_manager"
image_matches "$id-site-web-1" "$WEB_IMAGE"
image_matches "$id-site-cms-1" "$CMS_IMAGE"
sql "$requests" > "$work/restored"
cmp "$work/before-rollback" "$work/restored"
node deploy/check-drill.mjs verify
node deploy/verify-import.mjs "$id"
node deploy/check-content.mjs
echo "D8 passed: two leads preserved, original images active"
