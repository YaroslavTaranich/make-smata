#!/usr/bin/env bash
set -euo pipefail
dir=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
python3 "$dir/test-webdav-server.py" "$work/storage" "$work/port" &
pid=$!
trap 'kill "$pid" || true; wait "$pid" || true; rm -rf "$work"' EXIT
for ((i=0;i<100;i++)); do
  [[ -s "$work/port" ]] && break
  sleep .1
done
test -s "$work/port"
export REMOTE_BACKUP_BASE_URL="http://127.0.0.1:$(cat "$work/port")"
export YANDEX_WEBDAV_USERNAME=test YANDEX_WEBDAV_PASSWORD=test REMOTE_BACKUP_ROTATION_APPLY=no
export BACKUP_DIR="$work/source"
mkdir "$BACKUP_DIR"
if [[ $# -gt 0 ]]; then
  cp "$1" "$1.sha256" "$BACKUP_DIR"
  name=$(basename "$1")
else
  name="make-smeta-backup-$(date -u +%Y%m%dT%H%M%SZ).tar.gz.age"
  echo sample > "$BACKUP_DIR/$name"
  (cd "$BACKUP_DIR" && shasum -a 256 "$name" > "$name.sha256")
fi
bash "$dir/backup.sh" upload "$name"
export BACKUP_DIR="$work/download"
bash "$dir/backup.sh" download latest
cmp "$work/source/$name" "$BACKUP_DIR/$name"
if [[ $# -gt 0 ]]; then
  bash "$dir/backup.sh" unpack "$BACKUP_DIR/$name" "$2"
fi
echo damaged > "$work/storage/Make Smeta/backups/$name"
if BACKUP_DIR="$work/reject" bash "$dir/backup.sh" download latest; then
  echo "Damaged backup accepted" >&2
  exit 1
fi
[[ ! -e "$work/reject/$name" ]]
echo "Local WebDAV and corruption checks passed"
