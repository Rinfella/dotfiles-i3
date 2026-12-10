#!/usr/bin/env bash
# Rebuild Polybar for a new output set and ensure the tray applets are running.
# Called after a real xrandr/monitor change (screenlayout, autodetect-display),
# never on a plain i3 reload/restart.
#
# A single hotplug or layout switch can fire several callers in a row
# (screenlayout.sh plus autodetect-display). flock + a short timestamp guard
# collapse the burst into one rebuild, so Polybar and the tray never flicker.
set -euo pipefail

LOCK="${XDG_RUNTIME_DIR:-/tmp}/restart-bar-applets-${UID}.lock"
STAMP="${LOCK}.stamp"
exec 8>"$LOCK"
flock -n 8 || exit 0

now=$(date +%s)
last=$(cat "$STAMP" 2>/dev/null || echo 0)
[[ "$last" =~ ^[0-9]+$ ]] || last=0
(( now - last < 5 )) && exit 0
echo "$now" > "$STAMP"

# --force: the output geometry changed, so Polybar must be rebuilt per monitor.
"$HOME/.config/polybar/launch.sh" --force

# Applets keep running and re-dock to the recreated tray automatically; this
# only (re)starts any that are not running. Idempotent, so no flicker.
"$HOME/.screenlayout/restart-systray.sh"
