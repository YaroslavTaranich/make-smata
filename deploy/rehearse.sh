#!/bin/sh
# Local only. All names, credentials, databases and Caddy certificates are disposable.
set -eu
umask 077
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
stage="$root/../4stage"
test -f "$stage/deploy/compose.rehearsal.yaml"
cd "$root"
endpoint=${DOCKER_HOST:-$(docker context inspect --format '{{.Endpoints.docker.Host}}')}
case "$endpoint" in
  unix://*) ;;
  *) echo "Select a local Docker socket before running this rehearsal" >&2; exit 1 ;;
esac
state="$root/.local/docker-preview"
export PREVIEW_HTTP=38080 PREVIEW_HTTPS=38443
if [ "${1:-}" = drill ]; then
  state="$root/.local/d8-preview"
  export PREVIEW_HTTP=40080 PREVIEW_HTTPS=40443
  shift
elif [ "${1:-}" = content ]; then
  state="$root/.local/content-preview"
  export PREVIEW_HTTP=39080 PREVIEW_HTTPS=39443
  shift
fi
mode=${1:-test}
case "$mode" in
  up|test)
    if [ -d "$state" ]; then
      echo "Preview already exists. Use status, start or down." >&2
      exit 1
    fi
    id="d123-$(openssl rand -hex 5)"
    ;;
  start|stop|status|down|refresh-web|cycle)
    test -f "$state/id" || { echo "No local preview"; exit 1; }
    id=$(cat "$state/id")
    printf '%s\n' "$id" | grep -Eq '^d123-[0-9a-f]{10}$' || exit 1
    ;;
  *) echo "Usage: sh deploy/rehearse.sh [content|drill] [test|up|status|stop|start|refresh-web|down] or drill cycle" >&2; exit 1 ;;
esac
export EDGE_NETWORK="$id-edge" INTEGRATION_NETWORK="$id-api"
export SITE_DOMAIN=stage.localhost CMS_DOMAIN=cms.localhost APP_DOMAIN=smeta.localhost
export PUBLIC_PORT_SUFFIX=":$PREVIEW_HTTPS" ACME_EMAIL=local@example.com DIRECTUS_DOMAIN=directus.localhost
export MANAGER_IMAGE="local-d123/manager:test" WEB_IMAGE="local-d123/web:$PREVIEW_HTTPS"
if [ "$PREVIEW_HTTPS" = 40443 ]; then
  export WEB_IMAGE=local-d8/web:40443
fi
export CMS_IMAGE="local-d123/cms:test" FIXTURE_IMAGE="local-d123/fixture:test"
export CMS_MIGRATION_IMAGE="local-d123/migrate:test"
export MANAGER_BASIC_AUTH_USER=manager DIRECTUS_ADMIN_EMAIL=admin@example.com
export POSTGRES_DB=smeta POSTGRES_USER=smeta YANDEX_METRIKA_ID=""
keys="FOURSTAGE_INTEGRATION_TOKEN DIRECTUS_SECRET DIRECTUS_ADMIN_PASSWORD POSTGRES_PASSWORD \
  PAYLOAD_SECRET LEAD_SESSION_SECRET DB_ADMIN_PASSWORD CMS_PASSWORD GUARD_PASSWORD \
  STORAGE_PASSWORD MEDIA_PASSWORD REHEARSAL_PASSWORD"
if [ "$mode" = up ] || [ "$mode" = test ]; then
  for key in $keys; do
    export "$key=$(openssl rand -hex 32)"
  done
  if [ "$PREVIEW_HTTPS" = 40443 ]; then
    MANAGER_BASIC_AUTH_HASH=$(printf '%s\n' "$REHEARSAL_PASSWORD" | htpasswd -niBC 10 manager | cut -d: -f2)
    test -n "$MANAGER_BASIC_AUTH_HASH"
  else
    MANAGER_BASIC_AUTH_HASH=$(printf '%s' "$REHEARSAL_PASSWORD" | docker run --rm -i caddy:2-alpine caddy hash-password)
  fi
else
  for key in $keys MANAGER_BASIC_AUTH_HASH; do
    value=$(cat "$state/$key")
    export "$key=$value"
  done
fi
export MANAGER_BASIC_AUTH_HASH

manager() {
  docker compose --env-file /dev/null -p "$id-manager" -f compose.production.yaml \
    -f deploy/compose.shared.yaml -f deploy/compose.loopback.yaml "$@"
}
site() {
  docker compose --env-file /dev/null -p "$id-site" -f "$stage/compose.production.yaml" \
    -f "$stage/deploy/compose.rehearsal.yaml" "$@"
}

manager config -q
site --profile fixture config -q
show() {
  manager ps
  site ps
  echo "https://stage.localhost:$PREVIEW_HTTPS/"
  echo "https://cms.localhost:$PREVIEW_HTTPS/admin"
  echo "https://smeta.localhost:$PREVIEW_HTTPS/leads"
  echo "Local logins: $state/access.txt"
}
case "$mode" in
  cycle)
    test "$PREVIEW_HTTPS" = 40443
    . "$root/deploy/drill-cycle.sh"
    exit ;;
  status) show; exit ;;
  refresh-web)
    site build web
    site up -d --no-deps --wait web
    show
    exit ;;
  stop) site stop; manager stop; exit ;;
  start)
    manager start --wait postgres directus manager caddy
    site start --wait db storage cms web proxy
    show
    exit ;;
  down)
    site --profile fixture down -v
    manager down -v
    docker network rm "$EDGE_NETWORK" "$INTEGRATION_NETWORK"
    for key in $keys MANAGER_BASIC_AUTH_HASH id access.txt root.crt; do
      rm -f "$state/$key"
    done
    rmdir "$state"
    exit ;;
esac
if [ "$PREVIEW_HTTPS" = 40443 ]; then
  for image in "$MANAGER_IMAGE" "$CMS_IMAGE" "$CMS_MIGRATION_IMAGE"; do
    docker image inspect "$image" >/dev/null
  done
  site build web
else
  docker build -t "$MANAGER_IMAGE" manager-app
  site --profile fixture build migrate fixture web cms
fi
docker network create --internal "$INTEGRATION_NETWORK"
docker network create --internal "$EDGE_NETWORK"
cleanup() {
  if [ "$?" -ne 0 ]; then
    site logs --tail=12
    manager logs --tail=8
  fi
  site --profile fixture down -v
  manager down -v
  docker network rm "$EDGE_NETWORK" "$INTEGRATION_NETWORK"
}
trap cleanup EXIT
if [ "$PREVIEW_HTTPS" != 38443 ]; then
  . "$root/deploy/import-content.sh"
else
  manager up -d --wait postgres directus manager
  site run --rm fixture
fi
site up -d --wait proxy
manager up -d --no-deps --wait caddy
manager exec -T caddy caddy reload --config /etc/caddy/Caddyfile --adapter caddyfile
manager ps
site ps
if [ "$PREVIEW_HTTPS" != 38443 ]; then
  node deploy/verify-import.mjs "$id"
  node deploy/check-content.mjs
else
  node deploy/check-shared.mjs
fi
if [ "$mode" = up ]; then
  mkdir -p "$root/.local"
  mkdir "$state"
  printf '%s\n' "$id" > "$state/id"
  for key in $keys MANAGER_BASIC_AUTH_HASH; do
    printenv "$key" > "$state/$key"
  done
  manager exec -T caddy cat /data/caddy/pki/authorities/local/root.crt > "$state/root.crt"
  cat > "$state/access.txt" <<EOF
Локальный сайт    https://stage.localhost:$PREVIEW_HTTPS/
Make Smeta        https://smeta.localhost:$PREVIEW_HTTPS/leads    Логин manager
Payload           https://cms.localhost:$PREVIEW_HTTPS/admin      Логин editor@example.com
Тестовый пароль для обеих админок
$REHEARSAL_PASSWORD
EOF
  trap - EXIT
  show
fi
