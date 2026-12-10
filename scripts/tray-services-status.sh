#!/usr/bin/env bash
# Check status of tray app systemd user services

services=(elecwhat easyeffects telegram-desktop nm-applet)

for svc in "${services[@]}"; do
  echo "Service: $svc"
  systemctl --user status "$svc" --no-pager | head -40
  echo "";
done
