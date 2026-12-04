# Polybar (`~/.config/polybar`)

Catppuccin Mocha status bar (`height = 24pt`, rounded corners) with dual-bar layout:
- **`bar/main`**: Primary monitor (includes `systray`).
- **`bar/secondary`**: External/secondary monitors (inherits `bar/main` without duplicate `systray`).

## Hotplug & Launch Architecture (`launch.sh`)
- **Serialized with `flock`:** Uses `${XDG_RUNTIME_DIR:-/tmp}/polybar-launch-${UID}.lock` so concurrent calls from i3 startup, `Mod+Shift+R`, and `autodetect-display` never race or double-stack bars.
- **Clean teardown:** Sends `polybar-msg cmd quit`, kills any remaining `polybar` processes for `$UID`, and waits up to 3s before relaunching.
- **Mirror deduplication:** Tracks active `xrandr` coordinate offsets (`+X+Y`) and skips spawning duplicate bars on mirrored outputs.
- **Lock hygiene:** The launcher closes the `flock` descriptor in spawned Polybar processes, so a reload cannot inherit and permanently hold the launcher lock.
- **Tray startup:** i3 starts Polybar before `nm-applet`; the tray is explicitly positioned at the right edge of the primary bar. Tray clients are not forced into floating windows.

## Modules
- **Left:** `workspaces` (`pin-workspaces = true`), `weather`, `cpu`, `temperature`, `memory`
- **Center:** `xwindow`
- **Right:** `clipboard`, `eth`, `wlan`, `vpn`, `pulseaudio`, `battery-health`, `battery`, `bluetooth`, `time`, `shutdown_menu`, `systray` (`main` only)
