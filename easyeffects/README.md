# EasyEffects (`~/.local/share/easyeffects`)

PipeWire audio processing presets (`output/Tangzu Waner SG2.json`, `output/Zero2-10B.json`, etc.) managed via `systemd/user/easyeffects.service` (`--gapplication-service`).
Use `systemctl --user status|restart easyeffects` to manage the daemon.

EasyEffects currently creates `easyeffects_sink` and `easyeffects_source`, but
the default output is intentionally the physical PipeWire speaker sink. Audio
is processed by EasyEffects only after selecting its sink as the default (or
selecting it per application in a mixer). Verify with `wpctl status` before
changing routing; HDMI and Bluetooth devices can have separate defaults.
