#!/usr/bin/env bash
# Verify OmniRoute backups exist and are valid SQLite files
set -euo pipefail

BACKUP_DIR="/home/rf/.omniroute/db_backups"
PRIMARY_DB="/home/rf/.omniroute/storage.sqlite"
LOG_FILE="/home/rf/.local/share/opencode/log/omniroute-backup-verification.log"

mkdir -p "$(dirname "$LOG_FILE")"

echo "=== OmniRoute Backup Verification $(date -Is) ===" >> "$LOG_FILE"

if [[ ! -f "$PRIMARY_DB" ]]; then
    echo "[ERROR] Primary database missing: $PRIMARY_DB" >> "$LOG_FILE"
    exit 1
fi

primary_size=$(stat -c%s "$PRIMARY_DB")
echo "[INFO] Primary DB size: $primary_size bytes" >> "$LOG_FILE"

# Check integrity of primary DB
if sqlite3 "$PRIMARY_DB" "PRAGMA integrity_check;" 2>/dev/null | grep -q "ok"; then
    echo "[OK] Primary DB integrity: OK" >> "$LOG_FILE"
else
    echo "[ERROR] Primary DB integrity check failed!" >> "$LOG_FILE"
    exit 1
fi

# Find latest backup
latest_backup=$(find "$BACKUP_DIR" -name "storage.sqlite.bak.*" -type f -printf '%T+ %p\n' 2>/dev/null | sort | tail -1 | cut -d' ' -f2-)

if [[ -n "$latest_backup" && -f "$latest_backup" ]]; then
    backup_size=$(stat -c%s "$latest_backup")
    echo "[INFO] Latest backup: $latest_backup ($backup_size bytes)" >> "$LOG_FILE"

    # Check backup integrity
    if sqlite3 "$latest_backup" "PRAGMA integrity_check;" 2>/dev/null | grep -q "ok"; then
        echo "[OK] Backup integrity: OK" >> "$LOG_FILE"
    else
        echo "[WARN] Backup integrity check failed for: $latest_backup" >> "$LOG_FILE"
    fi
else
    echo "[WARN] No OmniRoute backups found in $BACKUP_DIR" >> "$LOG_FILE"
fi

echo "=== Verification complete ===" >> "$LOG_FILE"
