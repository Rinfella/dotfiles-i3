# Autostart (`~/.config/autostart`)

No GUI-launcher entries live here anymore. Every tray/daemon app is a
`systemd --user` unit, started idempotently at session start:

- `elecwhat`         → `systemd/user/elecwhat.service`
- `telegram-desktop` → `systemd/user/telegram-desktop.service`
- `nm-applet`        → `systemd/user/nm-applet.service`
- `easyeffects`      → `systemd/user/easyeffects.service` (enabled at login; background service + systray only)

i3 starts the tray apps via `~/.screenlayout/restart-systray.sh`, which calls
`systemctl --user start` (a no-op when the unit is already running). That is why
an i3 reload/restart no longer relaunches them.

The old `dex --autostart` line was removed: with nothing to launch here, and
`/etc/xdg/autostart` intentionally not sourced, it had no remaining purpose.
