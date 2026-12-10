#!/usr/bin/env bash
# Rotate OpenCode logs using logrotate with a user-writable state file.
set -euo pipefail

STATE_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/logrotate/status"
CONFIG_FILE="$HOME/.config/doti3/logrotate/opencode"

mkdir -p "$(dirname "$STATE_FILE")"

if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "Error: logrotate config not found: $CONFIG_FILE" >&2
    exit 1
fi

logrotate -f -s "$STATE_FILE" "$CONFIG_FILE"
