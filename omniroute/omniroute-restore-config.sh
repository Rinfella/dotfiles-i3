#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SOURCE=""
YES=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --from) SOURCE="${2:?missing backup path}"; shift 2 ;;
    --yes) YES=1; shift ;;
    *) echo "usage: $0 --from BACKUP.sqlite --yes" >&2; exit 2 ;;
  esac
done
[[ -n "$SOURCE" && -r "$SOURCE" ]] || { echo 'ERROR: readable --from SQLite file is required' >&2; exit 1; }
(( YES )) || { echo 'ERROR: restore is destructive; add --yes' >&2; exit 1; }
if systemctl --user is-active --quiet omniroute.service; then
  echo 'ERROR: stop omniroute.service before restoring configuration' >&2
  exit 1
fi
command -v sqlite3 >/dev/null || { echo 'ERROR: sqlite3 is required' >&2; exit 1; }
[[ "$(sqlite3 "$SOURCE" 'PRAGMA integrity_check;')" == ok ]] || { echo 'ERROR: source database failed integrity check' >&2; exit 1; }
stamp="$(date +%Y%m%d-%H%M%S)"
cp -p "$ROOT/storage.sqlite" "$ROOT/storage.sqlite.rollback-$stamp"
for sidecar in "$ROOT/storage.sqlite-wal" "$ROOT/storage.sqlite-shm"; do
  [[ -e "$sidecar" ]] && mv "$sidecar" "$sidecar.rollback-$stamp"
done
cp -p "$SOURCE" "$ROOT/storage.sqlite"
[[ "$(sqlite3 "$ROOT/storage.sqlite" 'PRAGMA integrity_check;')" == ok ]] || { echo 'ERROR: restored database failed integrity check' >&2; exit 1; }
echo "Restored $SOURCE; previous database saved as storage.sqlite.rollback-$stamp"
