#!/usr/bin/env bash
# Only restore to disposable containers with no external connectivity.
set -euo pipefail
root=$(cd "$1" && pwd)
pg=$(docker create --rm --network none --tmpfs /var/lib/postgresql/data \
  -e POSTGRES_HOST_AUTH_METHOD=trust postgres:16-alpine)
storage=
work=$(mktemp -d)
cleanup() {
  rm -rf "$work"
  docker stop "$pg" >/dev/null
  if [[ -n "$storage" ]]; then docker stop "$storage" >/dev/null; fi
}
trap cleanup EXIT
# Docker Desktop can leave a created container pending on the first start.
start_test_container() {
  python3 - "$1" <<'PYTHON'
import subprocess
import sys

container = sys.argv[1]
for attempt in range(2):
    try:
        subprocess.run(["docker", "start", container], check=True, timeout=12)
        break
    except subprocess.TimeoutExpired:
        state = subprocess.check_output(["docker", "inspect", "-f", "{{.State.Status}}", container]).strip()
        if state == b"running":
            break
        if state != b"created" or attempt:
            raise
PYTHON
}
start_test_container "$pg"
for ((i=0;i<60;i++)); do
  docker exec "$pg" pg_isready -h 127.0.0.1 -U postgres >/dev/null && break
  sleep 1
done
sql() { docker exec "$pg" psql -XAt -U postgres -d "$1" -v ON_ERROR_STOP=1 -c "$2"; }
sql postgres 'CREATE ROLE payload; CREATE ROLE stage_admin; CREATE ROLE lead_writer'
for db in smeta payload guard; do
  sql postgres "CREATE DATABASE $db"
  docker exec -i "$pg" pg_restore -U postgres --no-owner --no-acl --exit-on-error -d "$db" < "$root/$db.dump"
done
sql smeta "SELECT 'stock_sources', count(*) FROM stock_sources"
sql guard "SELECT 'attempts', count(*) FROM lead_guard.attempt"
sql payload "SELECT 'pages', count(*) FROM pages UNION ALL SELECT 'media', count(*) FROM media"
sql payload 'SELECT filename FROM media WHERE filename IS NOT NULL' |
  while IFS= read -r file; do test -s "$root/media/$file"; done
sql smeta "SELECT filename_disk FROM directus_files WHERE storage='local' AND filename_disk IS NOT NULL" |
  while IFS= read -r file; do test -f "$root/uploads/$file"; done
storage=$(docker create --rm --network none --tmpfs /data \
  minio/minio@sha256:14cea493d9a34af32f524e538b8346cf79f3321eff8e708c1e2960462bd8936e server /data)
start_test_container "$storage"
docker cp "$root/media" "$storage:/source"
docker exec "$storage" sh -ec '
  until mc alias set local http://127.0.0.1:9000 minioadmin minioadmin >/dev/null; do
    n=$((${n:-0}+1))
    [ "$n" -lt 30 ] || exit 1
    sleep 1
  done
  mc mb local/cms-media
  mc mirror --quiet /source local/cms-media >/dev/null
  mc mirror --quiet local/cms-media /copy >/dev/null
'
docker cp "$storage:/copy" "$work/copy"
diff -r "$root/media" "$work/copy"
echo "Isolated restore passed"
