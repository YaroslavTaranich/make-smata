#!/usr/bin/env bash
# Read existing Compose services by their labels, including a pinned 4stage release.
set -euo pipefail
umask 077
out=$1
mkdir "$out" "$out/uploads" "$out/media"
manager=${MANAGER_PROJECT:-make-smeta}
site=${SITE_PROJECT:-first-stage}
service() {
  local id
  id=$(docker ps -q --filter "label=com.docker.compose.project=$1" --filter "label=com.docker.compose.service=$2")
  [[ "$id" =~ ^[a-f0-9]{12,64}$ ]] || { echo "Expected one running $1/$2" >&2; exit 1; }
  docker inspect --format "$1/$2 {{.Config.Image}} {{.Image}}" "$id" >> "$out/images.txt"
  echo "$id"
}
pg=$(service "$manager" postgres)
directus=$(service "$manager" directus)
db=$(service "$site" db)
storage=$(service "$site" storage)
service "$manager" manager >/dev/null
service "$site" web >/dev/null
service "$site" cms >/dev/null

docker exec "$pg" sh -ec 'pg_dump -Fc -U "$POSTGRES_USER" -d "$POSTGRES_DB"' > "$out/smeta.dump"
for database in payload guard; do
  docker exec "$db" pg_dump -Fc -U stage_admin -d "$database" > "$out/$database.dump"
done
for dump in "$out"/*.dump; do
  docker exec -i "$pg" pg_restore -l < "$dump" >/dev/null
done
docker cp "$directus:/directus/uploads/." "$out/uploads"
# Read the bucket through its S3 API. Never archive live MinIO internals.
scratch=$(docker exec "$storage" mktemp -d /tmp/d7-XXXXXXXX)
[[ "$scratch" =~ ^/tmp/d7-[[:alnum:]]+$ ]]
trap 'docker exec "$storage" rm -rf "$scratch"' EXIT
docker exec "$storage" sh -ec '
  export MC_CONFIG_DIR="$1/config"
  mkdir "$1/objects"
  mc alias set local http://127.0.0.1:9000 "$MINIO_ROOT_USER" "$MINIO_ROOT_PASSWORD" >/dev/null
  mc mirror --quiet local/cms-media "$1/objects" >/dev/null
' sh "$scratch"
docker cp "$storage:$scratch/objects/." "$out/media"
