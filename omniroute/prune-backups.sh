#!/usr/bin/env bash
# OmniRoute SQLite Backup Retention Pruner (5 days / max 5 snapshots)
set -euo pipefail

BACKUP_DIR="${HOME}/.omniroute/db_backups"
[[ -d "$BACKUP_DIR" ]] || exit 0

# 1. Prune backups older than 5 days
find "$BACKUP_DIR" -type f -name "db_*.sqlite*" -mtime +5 -delete

# 2. Keep at most the 5 most recent backup families
for base in $(ls -1dt "${BACKUP_DIR}"/db_*.sqlite 2>/dev/null | tail -n +6); do
  rm -f "$base" "${base}-wal" "${base}-shm" "${base}-journal"
done
