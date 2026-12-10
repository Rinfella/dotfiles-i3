#!/usr/bin/env bash
# Launch one Polybar instance per unique active monitor offset, serialized via flock.
#
# Default: if Polybar is already running, do nothing (idempotent). This is what
# i3 runs at startup — polybar survives an i3 reload/restart, so there is no
# point rebuilding it and resetting the tray on every reload.
# --force:  always tear down and relaunch. Used after a real screen-layout change
# so the bar is rebuilt for the new output geometry.

LOCK_FILE="${XDG_RUNTIME_DIR:-/tmp}/polybar-launch-${UID}.lock"
exec 9>"$LOCK_FILE"
flock 9

if [[ "${1:-}" != "--force" ]] && pgrep -u "$UID" -x polybar >/dev/null; then
  exit 0
fi

# Terminate all running Polybar instances reliably before relaunching
polybar-msg cmd quit >/dev/null 2>&1 || true
pkill -u "$UID" -x polybar 2>/dev/null || true

for _ in {1..20}; do
  pgrep -u "$UID" -x polybar >/dev/null || break
  sleep 0.15
done
if pgrep -u "$UID" -x polybar >/dev/null; then
  pkill -9 -u "$UID" -x polybar 2>/dev/null || true
  sleep 0.2
fi

# Deduplicate mirrored outputs sharing the same coordinate offset
declare -A seen_offsets

if command -v xrandr >/dev/null 2>&1; then
  primary_monitor=$(xrandr --query | awk '/ primary / {print $1; exit}')
  if [[ -z "$primary_monitor" ]]; then
    primary_monitor=$(xrandr --query | awk '/ connected / {print $1; exit}')
  fi

  while IFS= read -r m; do
    geometry=$(xrandr --query | grep "^$m " | grep -oE '[0-9]+x[0-9]+\+[0-9]+\+[0-9]+' | head -n1)
    [[ -z "$geometry" ]] && continue

    offset=$(echo "$geometry" | grep -oE '\+[0-9]+\+[0-9]+')
    if [[ -n "$offset" ]]; then
      if [[ -n "${seen_offsets[$offset]:-}" ]]; then
        echo "Monitor $m shares offset $offset with ${seen_offsets[$offset]}. Skipping Polybar."
        continue
      fi
      seen_offsets[$offset]=$m
    fi

    if [[ "$m" == "$primary_monitor" ]]; then
      MONITOR=$m polybar main -c ~/.config/polybar/config.ini 9>&- >/dev/null 2>&1 &
    else
      MONITOR=$m polybar secondary -c ~/.config/polybar/config.ini 9>&- >/dev/null 2>&1 &
    fi
  done < <(xrandr --query | awk '/ connected / {print $1}')
else
  polybar main -c ~/.config/polybar/config.ini 9>&- >/dev/null 2>&1 &
fi
