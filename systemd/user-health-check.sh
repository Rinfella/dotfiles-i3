#!/usr/bin/env bash
# Health check for critical systemd user services
set -euo pipefail

LOG_FILE="/home/rf/.local/share/opencode/log/systemd-health.log"
SERVICES=("omniroute" "easyeffects")

mkdir -p "$(dirname "$LOG_FILE")"

echo "=== Systemd User Services Health Check $(date -Is) ===" >> "$LOG_FILE"

for svc in "${SERVICES[@]}"; do
    if systemctl --user is-active --quiet "$svc" 2>/dev/null; then
        echo "[OK] systemd user service: $svc -> active" >> "$LOG_FILE"
    else
        echo "[WARN] systemd user service: $svc -> not active" >> "$LOG_FILE"
    fi

    if systemctl --user is-enabled --quiet "$svc" 2>/dev/null; then
        echo "[OK] systemd user service: $svc -> enabled" >> "$LOG_FILE"
    else
        echo "[INFO] systemd user service: $svc -> not enabled (may be intentional)" >> "$LOG_FILE"
    fi
done

echo "=== Health check complete ===" >> "$LOG_FILE"
