#!/usr/bin/env bash
# Launch one Polybar per unique active monitor offset, serialized via flock.
#
#   (no args)  idempotent: no-op if Polybar is already running (used by i3 startup)
#   --force    tear down and rebuild (manual restart key / real screen-layout change)
#
# Polybar is started with `setsid` so it survives the exit of whatever shell
# launched it (i3 exec, screenlayout scripts, autodetect-display). Without that,
# a backgrounded layout-change script would SIGHUP the fresh bar and kill it —
# which is what made the bar "die" after a monitor change.

LOCK_FILE="${XDG_RUNTIME_DIR:-/tmp}/polybar-launch-${UID}.lock"
exec 9>"$LOCK_FILE"
flock 9

# Match by process name (comm), never -f: a -f pattern also matches any shell
# whose command line merely mentions "polybar main", which would self-kill.
bar_running() { pgrep -u "$UID" -x polybar >/dev/null 2>&1; }

if [[ "${1:-}" != "--force" ]] && bar_running; then
  exit 0
fi

# Terminate every instance, including orphans that still own the systray.
polybar-msg cmd quit >/dev/null 2>&1 || true
pkill -u "$UID" -x polybar 2>/dev/null || true
for _ in {1..20}; do
  bar_running || break
  sleep 0.15
done
if bar_running; then
  pkill -9 -u "$UID" -x polybar 2>/dev/null || true
  sleep 0.2
fi

launch() { # $1 = bar name, $2 = monitor (may be empty)
  local bar="$1" mon="$2"
  if [[ -n "$mon" ]]; then
    setsid -f env MONITOR="$mon" polybar "$bar" -c "$HOME/.config/polybar/config.ini" 9>&- >/dev/null 2>&1
  else
    setsid -f polybar "$bar" -c "$HOME/.config/polybar/config.ini" 9>&- >/dev/null 2>&1
  fi
}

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
      launch main "$m"
    else
      launch secondary "$m"
    fi
  done < <(xrandr --query | awk '/ connected / {print $1}')
else
  launch main ""
fi
