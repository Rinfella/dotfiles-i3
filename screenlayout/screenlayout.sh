#!/usr/bin/env bash
set -euo pipefail

# Unified screenlayout script for multiple profiles

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <profile>"
  exit 1
fi

profile="$1"

SCREENLAYOUT_DIR="$HOME/.screenlayout"

# Define layouts
case "$profile" in
  single)
    xrandr --output eDP --primary --mode 1920x1080 --pos 0x0 --rotate normal \
           --output HDMI-A-0 --off --output DisplayPort-0 --off --output DisplayPort-1 --off
    ;;
  extended-right)
    xrandr --output eDP --mode 1920x1080 --pos 0x0 --rotate normal \
           --output HDMI-A-0 --primary --mode 1920x1080 --pos 1920x0 --rotate normal \
           --output DisplayPort-0 --off --output DisplayPort-1 --off
    ;;
  extended-left)
    xrandr --output eDP --mode 1920x1080 --pos 1920x0 --rotate normal \
           --output HDMI-A-0 --primary --mode 1920x1080 --pos 0x0 --rotate normal \
           --output DisplayPort-0 --off --output DisplayPort-1 --off
    ;;
  extended-up)
    xrandr --output eDP --mode 1920x1080 --pos 0x1080 --rotate normal \
           --output HDMI-A-0 --primary --mode 1920x1080 --pos 0x0 --rotate normal \
           --output DisplayPort-0 --off --output DisplayPort-1 --off
    ;;
  hdmi-only)
    xrandr --output eDP --off \
           --output HDMI-A-0 --primary --mode 1920x1080 --pos 0x0 --rotate normal \
           --output DisplayPort-0 --off --output DisplayPort-1 --off
    ;;
  dp-only)
    if ! xrandr | grep -q "^DisplayPort-1 connected"; then
      notify-send -u normal "Screen Layout" "DP-1 (Type-C) not connected"
      exit 1
    fi
    xrandr --output eDP --off \
           --output HDMI-A-0 --off \
           --output DisplayPort-1 --primary --auto --pos 0x0 --rotate normal \
           --output DisplayPort-0 --off
    ;;
  dual-external)
    if ! xrandr | grep -q "^DisplayPort-1 connected"; then
      notify-send -u normal "Screen Layout" "DP-1 (Type-C) not connected, cannot apply dual-external layout"
      exit 1
    fi
    if ! xrandr | grep -q "^HDMI-A-0 connected"; then
      notify-send -u normal "Screen Layout" "HDMI not connected, cannot apply dual-external layout"
      exit 1
    fi
    xrandr --output eDP --off \
           --output HDMI-A-0 --primary --mode 1920x1080 --pos 0x0 --rotate normal \
           --output DisplayPort-1 --auto --pos 1920x0 --rotate normal \
           --output DisplayPort-0 --off
    ;;
  dual-external-portrait)
    if ! xrandr | grep -q "^DisplayPort-1 connected"; then
      notify-send -u normal "Screen Layout" "DP-1 (Type-C) not connected, cannot apply dual-external layout"
      exit 1
    fi
    if ! xrandr | grep -q "^HDMI-A-0 connected"; then
      notify-send -u normal "Screen Layout" "HDMI not connected, cannot apply dual-external layout"
      exit 1
    fi
    xrandr --output eDP --off \
           --output HDMI-A-0 --primary --mode 1920x1080 --pos 0x0 --rotate normal \
           --output DisplayPort-1 --auto --pos 1920x0 --rotate normal \
           --output DisplayPort-0 --off
    xrandr --output DisplayPort-1 --rotate left
    ;;
  mirror)
    xrandr --output eDP --primary --mode 1920x1080 --pos 0x0 --rotate normal
    if xrandr | grep -q "^HDMI-A-0 connected"; then
      xrandr --output HDMI-A-0 --mode 1920x1080 --pos 0x0 --rotate normal
    fi
    if xrandr | grep -q "^DisplayPort-1 connected"; then
      xrandr --output DisplayPort-1 --mode 1920x1080 --pos 0x0 --rotate normal
    fi
    xrandr --output DisplayPort-0 --off
    ;;
  triple-extended)
    if ! xrandr | grep -q "^DisplayPort-1 connected"; then
      notify-send -u normal "Screen Layout" "DP-1 (Type-C) not connected, cannot apply triple layout"
      exit 1
    fi
    if ! xrandr | grep -q "^HDMI-A-0 connected"; then
      notify-send -u normal "Screen Layout" "HDMI not connected, cannot apply triple layout"
      exit 1
    fi
    xrandr --output eDP --mode 1920x1080 --pos 0x0 --rotate normal \
           --output HDMI-A-0 --primary --mode 1920x1080 --pos 1920x0 --rotate normal \
           --output DisplayPort-1 --auto --pos 3840x0 --rotate normal \
           --output DisplayPort-0 --off
    xrandr --output DisplayPort-1 --rotate left
    ;;
  triple-landscape)
    xrandr --output eDP --mode 1920x1080 --pos 0x0 --rotate normal \
           --output HDMI-A-0 --primary --mode 1920x1080 --pos 1920x0 --rotate normal \
           --output DisplayPort-1 --mode 1920x1080 --pos 3840x0 --rotate normal \
           --output DisplayPort-0 --off
    ;;
  *)
    echo "Unknown profile: $profile"
    exit 1
    ;;
esac

# Refresh Polybar + tray for the new output set (burst-guarded inside).
"$SCREENLAYOUT_DIR/restart-bar-applets.sh"

