# Autostart (`~/.config/autostart`)

XDG desktop entries launched at graphical login via `dex --autostart --environment i3 --search-paths ~/.config/autostart` in `i3/config` (scoped to `~/.config/autostart` so `/etc/xdg/autostart` doesn't double-launch `picom`, `nm-applet`, or `kdeconnectd`):
- `elecwhat.desktop` — Starts `/usr/bin/elecwhat` (ElecWhat desktop client).
- `Yerd.desktop` — Starts `/usr/bin/yerd-gui --autostarted`.
- `remmina-applet.desktop` — Remmina system tray applet.
- `firewall-applet.desktop` — Disabled (`Hidden=true`).

*(EasyEffects is managed separately via `systemd/user/easyeffects.service`.)*
