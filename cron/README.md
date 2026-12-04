# Cron (`~/.config/doti3/cron`)

User crontab entries installed via `mise run cron`:
- `battery-alert` — Runs `~/.config/i3/scripts/battery-status alert` every 3 minutes to send Dunst low-battery alerts (`<=15%` normal, `<=5%` critical) with explicit `XDG_RUNTIME_DIR`, `DBUS_SESSION_BUS_ADDRESS`, and `DISPLAY`.
