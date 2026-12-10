#!/usr/bin/env bash
# OpenCode service & agent log monitor
# Checks service status, agent health, and error patterns in logs
set -euo pipefail

LOG_DIR="/home/rf/.local/share/opencode/log"
SERVICE_LOG="${LOG_DIR}/opencode.log"
ALERT_LOG="/home/rf/.config/doti3/opencode/alerts.log"

echo "=== OpenCode Monitor $(date -Is) ==="

# 1. Service status
if opencode service status >/dev/null 2>&1; then
    echo "[OK] opencode service: running"
else
    echo "[FAIL] opencode service: not running"
    echo "$(date -Is) SERVICE_DOWN" >> "$ALERT_LOG"
fi

# 2. Recent errors in logs
if [ -f "$SERVICE_LOG" ]; then
    ERROR_COUNT=$(grep -c "level=ERROR" "$SERVICE_LOG" 2>/dev/null || true)
    WARN_COUNT=$(grep -c "level=WARN" "$SERVICE_LOG" 2>/dev/null || true)
    echo "[INFO] recent errors: $ERROR_COUNT | warnings: $WARN_COUNT"
    
    # Critical errors
    CRITICAL=$(grep -iE "fatal|panic|session_execution_failed|plugin_failed" "$SERVICE_LOG" | tail -5 || true)
    if [ -n "$CRITICAL" ]; then
        echo "[WARN] Critical log entries found:"
        echo "$CRITICAL" | head -5
        echo "$(date -Is) CRITICAL_LOGS" >> "$ALERT_LOG"
    fi
fi

# 3. Automations status
AUTO_COUNT=$(opencode api get /api/experimental/automation 2>/dev/null | python3 -c "
import sys,json
d=json.load(sys.stdin)
print(len(d.get('data',{})))
" 2>/dev/null || echo "0")
echo "[INFO] active automations: $AUTO_COUNT"

# 4. Disk usage of opencode data
DU=$(du -sh ~/.local/share/opencode 2>/dev/null | awk '{print $1}')
echo "[INFO] opencode data size: $DU"

echo "=== Monitor complete ==="
