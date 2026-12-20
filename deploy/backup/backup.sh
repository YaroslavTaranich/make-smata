#!/usr/bin/env bash
set -euo pipefail
umask 077
dir=$(cd "$(dirname "$0")" && pwd)
source "$dir/remote-backup-lib.sh"
store=${BACKUP_DIR:-"$dir/../../backups/yandex"}
mkdir -p "$store"
store=$(cd "$store" && pwd)
work=$(mktemp -d "$store/.work-XXXXXXXX")
trap 'remote_backup_cleanup_credentials; rm -rf "$work"' EXIT
export -n YANDEX_WEBDAV_USERNAME YANDEX_WEBDAV_PASSWORD
case ${1:-run} in
  run|create)
    : "${BACKUP_RECIPIENT:?Set the public age recipient}"
    [[ "$BACKUP_RECIPIENT" == age1* ]]
    name="make-smeta-backup-$(date -u +%Y%m%dT%H%M%SZ).tar.gz.age"
    bash "$dir/capture.sh" "$work/data"
    python3 "$dir/archive.py" pack "$work/data" "$work/archive"
    age -r "$BACKUP_RECIPIENT" -o "$work/$name" "$work/archive"
    ln "$work/$name" "$store/$name"
    printf '%s  %s\n' "$(remote_backup_sha256 "$store/$name")" "$name" > "$store/$name.sha256"
    echo "Created $store/$name"
    [[ "${1:-run}" != create ]] || exit 0
    ;;
  upload)
    name=${2:?Specify the encrypted backup filename}
    remote_backup_validate_archive_name "$name"
    remote_backup_verify_download "$store/$name" "$store/$name.sha256"
    ;;
  download)
    remote_backup_require_credentials
    remote_backup_list "$work/list"
    python3 "$dir/parse-webdav-list.py" < "$work/list" > "$work/names"
    name=${2:-latest}
    if [[ "$name" == latest ]]; then
      name=$(grep -E '^make-smeta-backup-[0-9]{8}T[0-9]{6}Z\.tar\.gz\.age$' "$work/names" | sort | tail -1)
    fi
    remote_backup_validate_archive_name "$name"
    grep -Fxq "$name.sha256" "$work/names"
    remote_backup_get "$name.sha256" "$work/$name.sha256"
    remote_backup_get "$name" "$work/$name"
    remote_backup_verify_download "$work/$name" "$work/$name.sha256"
    ln "$work/$name" "$store/$name"
    ln "$work/$name.sha256" "$store/$name.sha256"
    echo "Downloaded $store/$name"
    exit 0
    ;;
  unpack)
    file=${2:?Specify full path to encrypted archive}
    target=${3:?Specify a new destination directory}
    remote_backup_verify_download "$file" "$file.sha256"
    age -d -i "${BACKUP_IDENTITY:?Set path to private age key}" -o "$work/archive" "$file"
    python3 "$dir/archive.py" unpack "$target" "$work/archive"
    exit 0
    ;;
  *) echo "Expected run, create, upload, download or unpack" >&2; exit 2 ;;
esac
remote_backup_require_credentials
remote_backup_ensure_collection
remote_backup_put "$store/$name" "$name"
remote_backup_get "$name" "$work/check"
cmp "$store/$name" "$work/check"
remote_backup_put "$store/$name.sha256" "$name.sha256"
remote_backup_get "$name.sha256" "$work/check.sha256"
remote_backup_verify_download "$work/check" "$work/check.sha256"
echo "Verified on WebDAV: $name"
export YANDEX_WEBDAV_USERNAME YANDEX_WEBDAV_PASSWORD
bash "$dir/rotate-remote-backups.sh" "$name"
