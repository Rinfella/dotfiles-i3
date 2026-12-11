#!/usr/bin/env bash
# Ensure systray applets are running, in a deterministic left-to-right order.
#
# X11 systray ordering is registration-order based: the first applet to register
# appears leftmost. We start them in the target sequence so the initial order is
# reproducible. Order (L -> R):
#   1. elecwhat    (WhatsApp client)
#   2. EasyEffects (audio processor)
#   3. telegram
#   4. nm-applet   (rightmost)
#
# Every applet is a systemd --user unit. `systemctl --user start` is idempotent:
# an already-running unit is left untouched. That is deliberate — it means an i3
# reload/restart or a polybar relaunch never kills and relaunches the applets,
# so nothing flickers, reopens its main window, or re-tiles.
set -euo pipefail

# Make sure the (possibly new) unit files are visible to the user manager.
systemctl --user daemon-reload 2>/dev/null || true

# Clear "start-limit-hit"/failed state from a previous crash-loop (e.g. the bar
# was down) so `start` below can actually revive the applet instead of refusing.
systemctl --user reset-failed elecwhat telegram-desktop nm-applet easyeffects 2>/dev/null || true

start() { systemctl --user start "$1" 2>/dev/null || true; }

start elecwhat;         sleep 0.4
start easyeffects;      sleep 0.4
start telegram-desktop; sleep 0.4
start nm-applet

# EasyEffects runs as a headless systemd service (audio processing). Launch the
# GUI with --hide-window so its systray icon appears without opening the main
# window — it connects to the already-running service via D-Bus.
nohup easyeffects --hide-window >/dev/null 2>&1 || true
