#!/usr/bin/env bash
# Offline exercise. Only the disposable project uses tags instead of GHCR.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
root=$PWD
unset DOCKER_HOST DOCKER_CONTEXT GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
unset POSTGRES_DB POSTGRES_USER POSTGRES_PASSWORD DIRECTUS_ADMIN_EMAIL DIRECTUS_ADMIN_PASSWORD
unset DIRECTUS_SECRET FOURSTAGE_INTEGRATION_TOKEN EDGE_NETWORK INTEGRATION_NETWORK
unset APP_DOMAIN SITE_DOMAIN CMS_DOMAIN DIRECTUS_DOMAIN ACME_EMAIL MANAGER_BASIC_AUTH_USER MANAGER_BASIC_AUTH_HASH
[[ $(docker context inspect --format '{{.Endpoints.docker.Host}}') == unix://* ]]
REAL_DOCKER=$(command -v docker)
export REAL_DOCKER
export I2_ID="i2-$(openssl rand -hex 6)"
echo "Local project $I2_ID"
mkdir -p .local
work=$(mktemp -d "$root/.local/i2-XXXXXXXX")
export I2_WORK=$work
base=local-d123/manager:test
for image in "$base" postgres:16-alpine directus/directus:12.3.1 caddy:2-alpine; do
  docker image inspect "$image" >/dev/null
done
docker network create --internal "$I2_ID-api" >/dev/null
docker network create --internal "$I2_ID-edge" >/dev/null
cleanup() {
  "$REAL_DOCKER" compose -p "$I2_ID" -f "$root/compose.production.yaml" --env-file "$work/.env.production" down -v >/dev/null
  "$REAL_DOCKER" network rm "$I2_ID-api" "$I2_ID-edge" >/dev/null
  "$REAL_DOCKER" image rm "$I2_ID:a" "$I2_ID:b" >/dev/null
  rm -rf "$work"
}
export MANAGER_IMAGE=$base
for tag in a b; do
  printf 'FROM %s\nLABEL test.i2="%s-%s"\n' "$base" "$I2_ID" "$tag" |
    docker build --pull=false -q -t "$I2_ID:$tag" - >/dev/null
done
cp deploy/compose.loopback.yaml "$work/loop.yaml"
mkdir "$work/bin" "$work/releases" "$work/source"
cat > "$work/bin/docker" <<'SH'
#!/usr/bin/env bash
set -eu
[[ $I2_ID =~ ^i2-[a-f0-9]{12}$ ]] || exit 2
local_image() {
  case "$1" in
    ghcr.io/yaroslavtaranich/make-smeta-manager-private@sha256:aaaaaaaa*) echo "$I2_ID:a";;
    ghcr.io/yaroslavtaranich/make-smeta-manager-private@sha256:bbbbbbbb*) echo "$I2_ID:b";;
    *) exit 2;;
  esac
}
if [[ $1 == image && $2 == inspect ]]; then
  exec "$REAL_DOCKER" image inspect "$(local_image "$3")"
fi
[[ $1 == compose && $2 == -p && $3 == make-smeta && ${8} == -f && ${9} == */compose.shared.yaml ]] || exit 2
shift 3
MANAGER_IMAGE=$(local_image "$MANAGER_IMAGE")
exec "$REAL_DOCKER" compose -p "$I2_ID" "${@:1:6}" -f "$I2_WORK/loop.yaml" "${@:7}"
SH
chmod +x "$work/bin/docker"
export PATH="$work/bin:$PATH"
export PREVIEW_HTTP=41080 PREVIEW_HTTPS=41443 PUBLIC_PORT_SUFFIX=:41443
{
  echo SHARED_VPS=1
  echo EDGE_NETWORK="$I2_ID-edge"
  echo INTEGRATION_NETWORK="$I2_ID-api"
  echo SITE_DOMAIN=stage.localhost CMS_DOMAIN=cms.localhost | tr ' ' '\n'
  echo APP_DOMAIN=smeta.localhost DIRECTUS_DOMAIN=directus.localhost | tr ' ' '\n'
  echo ACME_EMAIL=local@example.com DIRECTUS_ADMIN_EMAIL=admin@example.com | tr ' ' '\n'
  echo POSTGRES_USER=smeta POSTGRES_DB=smeta | tr ' ' '\n'
  echo MANAGER_BASIC_AUTH_USER=manager
  printf "MANAGER_BASIC_AUTH_HASH='%s'\n" "$(openssl rand -hex 16 | htpasswd -niBC 10 manager | cut -d: -f2)"
  for key in POSTGRES_PASSWORD DIRECTUS_SECRET DIRECTUS_ADMIN_PASSWORD FOURSTAGE_INTEGRATION_TOKEN; do
    echo "$key=$(openssl rand -hex 32)"
  done
} > "$work/.env.production"
trap cleanup EXIT
git ls-files compose.production.yaml .env.production.example deploy database | while read -r file; do
  mkdir -p "$work/source/$(dirname "$file")"
  cp "$file" "$work/source/$file"
done
cp deploy/release.py "$work/source/deploy/"
cd "$work/source"
git init -q
make_release() {
  awk -v name="$1" '{print} /^  manager:$/ {print "    labels: [test.config=" name "]"}'  "$root/compose.production.yaml" > compose.production.yaml
  git add compose.production.yaml .env.production.example deploy database
  git -c user.name=I2 -c user.email=i2@example.com commit -qm "$1"
  version="$(git rev-parse HEAD)-1-1"
  digest=$(printf '%064d' 0 | tr 0 "$2")
  ./deploy/deploy.sh package "$version" "ghcr.io/yaroslavtaranich/make-smeta-manager-private@sha256:$digest" "$work"
  (cd "$work" && shasum -a 256 -c "make-smeta-$version.tar.gz.sha256")
  tar xzf "$work/make-smeta-$version.tar.gz" -C "$work/releases"
}
run_release() {
  "$work/releases/$1/deploy/deploy.sh" "$2"
}
sql() {
  "$REAL_DOCKER" exec "$I2_ID-postgres-1" psql -XAtq -U smeta -d smeta -v ON_ERROR_STOP=1 -c "$1"
}
check() {
  python3 - "$work/state.json" "$1" "${2:-}" <<'PY'
import sys, json
state = json.load(open(sys.argv[1]))
assert (state["current"], state["previous"]) == (sys.argv[2], sys.argv[3] or None)
PY
  test "$("$REAL_DOCKER" inspect -f '{{.Image}}' "$I2_ID-manager-1")" = "$("$REAL_DOCKER" image inspect -f '{{.Id}}' "$I2_ID:$3")"
  test "$("$REAL_DOCKER" inspect -f '{{index .Config.Labels "test.config"}}' "$I2_ID-manager-1")" = "$4"
  "$REAL_DOCKER" exec "$I2_ID-manager-1" node -e '
    (async () => {
      const url = "http://smeta-manager:3000/api/integration/bundles"
      const headers = { Authorization: "Bearer " + process.env.FOURSTAGE_INTEGRATION_TOKEN }
      if ((await fetch(url)).status !== 401 || (await fetch(url, {headers})).status !== 200) process.exit(1)
    })()'
  test "$(curl -ks -o /dev/null -w '%{http_code}' https://smeta.localhost:41443/api/integration/bundles --connect-to smeta.localhost:41443:127.0.0.1:41443)" = 404
}
make_release one a
one=$version
if ./deploy/deploy.sh package "$one" "ghcr.io/yaroslavtaranich/make-smeta-manager-private:latest" "$work/bad" 2>"$work/error"; then exit 1; fi
grep -F 'Expected Manager repository@sha256 digest' "$work/error"
run_release "$one" deploy
check "$one" "" a one
proxy=$("$REAL_DOCKER" inspect -f '{{.Id}}' "$I2_ID-caddy-1")
sql "INSERT INTO website_estimate_requests(id,payload) VALUES(gen_random_uuid(), '{}')"
make_release two b
two=$version
run_release "$two" deploy
check "$two" "$one" b two
sql "INSERT INTO website_estimate_requests(id,payload) VALUES(gen_random_uuid(), '{}')"
rows="SELECT md5(string_agg(t::text, ',' ORDER BY id)) FROM website_estimate_requests t"
before=$(sql "$rows")
test "$(sql 'SELECT count(*) FROM website_estimate_requests')" = 2
sql "CREATE TABLE i2_drift(id int)"
if run_release "$two" rollback 2>"$work/error"; then exit 1; fi
grep -F 'Incompatible live database structure' "$work/error"
check "$two" "$one" b two
sql "DROP TABLE i2_drift"
run_release "$two" rollback
check "$one" "$two" a one
test "$(sql "$rows")" = "$before"
echo 'CREATE TABLE i2_only(id int);' > database/012_i2.sql
make_release three b
three=$version
run_release "$three" deploy
check "$three" "$one" b three
if run_release "$three" rollback 2>"$work/error"; then exit 1; fi
grep -F 'Incompatible rollback migrations' "$work/error"
check "$three" "$one" b three
test "$(sql "$rows")" = "$before"
test "$(sql 'SELECT count(*) FROM schema_migrations')" = 12
test "$proxy" = "$("$REAL_DOCKER" inspect -f '{{.Id}}' "$I2_ID-caddy-1")"
echo 'I2 passed'
