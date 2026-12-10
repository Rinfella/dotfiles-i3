#!/usr/bin/env bash
# Dotfiles Doctor — audit dotfiles integrity, symlinks, scripts, configs
set -euo pipefail

DOTFILES_ROOT="$HOME/.config/doti3"
LOG_FILE="$HOME/.local/share/opencode/log/dotfiles-doctor.log"

mkdir -p "$(dirname "$LOG_FILE")"

PASS=0
FAIL=0

log() {
  echo "[$(date -Is)] $*" | tee -a "$LOG_FILE"
}

pass() { log "  [PASS] $*"; PASS=$((PASS+1)); }
fail() { log "  [FAIL] $*"; FAIL=$((FAIL+1)); }

check_file() {
  local f="$1"
  if [[ -f "$f" ]]; then pass "file exists: $f"; else fail "missing file: $f"; fi
}

check_exec() {
  local f="$1"
  if [[ -x "$f" ]]; then pass "executable: $f"; else fail "not executable: $f"; fi
}

check_symlink() {
  local link="$1" target="$2"
  if [[ -L "$link" ]]; then
    local actual
    actual="$(readlink "$link")"
    if [[ "$actual" == "$target" ]]; then pass "symlink ok: $link -> $actual"; else fail "symlink mismatch: $link -> $actual (expected $target)"; fi
  else
    fail "missing symlink: $link -> $target"
  fi
}

check_json() {
  local f="$1"
  if python3 -c "import json; json.load(open('$f'))" 2>/dev/null; then pass "valid json: $f"; else fail "invalid json: $f"; fi
}

check_bash() {
  local f="$1"
  if bash -n "$f" 2>/dev/null; then pass "bash syntax: $f"; else fail "bash syntax: $f"; fi
}

log "=== Dotfiles Doctor $(date -Is) ==="
log "Root: $DOTFILES_ROOT"

# Critical files
check_file "$DOTFILES_ROOT/i3/config"
check_file "$DOTFILES_ROOT/polybar/config.ini"
check_file "$DOTFILES_ROOT/polybar/launch.sh"
check_file "$DOTFILES_ROOT/zsh/.zshrc"
check_file "$DOTFILES_ROOT/zsh/.zshenv"
check_file "$DOTFILES_ROOT/zsh/conf.d/03-aliases.zsh"
check_file "$DOTFILES_ROOT/opencode/opencode.json"
check_file "$DOTFILES_ROOT/opencode/cli.json"
check_file "$DOTFILES_ROOT/systemd/user/elecwhat.service"
check_file "$DOTFILES_ROOT/systemd/user/telegram-desktop.service"
check_file "$DOTFILES_ROOT/systemd/user/nm-applet.service"

# Executable scripts
check_exec "$DOTFILES_ROOT/polybar/launch.sh"
check_exec "$DOTFILES_ROOT/screenlayout/restart-systray.sh"
check_exec "$DOTFILES_ROOT/screenlayout/restart-bar-applets.sh"
check_exec "$DOTFILES_ROOT/scripts/tray-services-status.sh"
check_exec "$DOTFILES_ROOT/i3/scripts/wallpaper"
check_exec "$HOME/.screenlayout/screenlayout.sh"
check_exec "$HOME/.screenlayout/restart-bar-applets.sh"
check_exec "$DOTFILES_ROOT/logrotate/verify-omniroute-backups.sh"
check_exec "$DOTFILES_ROOT/systemd/user-health-check.sh"
check_exec "$DOTFILES_ROOT/dotfiles-mcp/dotfiles_mcp.py"

# Symlinks
check_symlink "$HOME/.config/i3" "/home/rf/.config/doti3/i3"
check_symlink "$HOME/.config/polybar" "/home/rf/.config/doti3/polybar"
check_symlink "$HOME/.config/zsh" "/home/rf/.config/doti3/zsh"
check_symlink "$HOME/.config/opencode" "/home/rf/.config/doti3/opencode"
check_symlink "$HOME/.config/systemd" "/home/rf/.config/doti3/systemd"
check_symlink "$HOME/.config/autostart" "/home/rf/.config/doti3/autostart"

# Script syntax (headless-safe)
check_bash "$DOTFILES_ROOT/screenlayout/screenlayout.sh"
check_bash "$DOTFILES_ROOT/screenlayout/restart-systray.sh"
check_bash "$DOTFILES_ROOT/screenlayout/restart-bar-applets.sh"
check_bash "$DOTFILES_ROOT/polybar/launch.sh"
check_bash "$DOTFILES_ROOT/i3/scripts/wallpaper"
check_bash "$DOTFILES_ROOT/dotfiles-doctor.sh"

# JSON configs
check_json "$DOTFILES_ROOT/opencode/opencode.json"
check_json "$DOTFILES_ROOT/opencode/cli.json"

# Dotfiles MCP smoke test
if python3 "$DOTFILES_ROOT/dotfiles-mcp/dotfiles_mcp.py" < <(printf '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}\n') >/dev/null 2>&1; then
  pass "dotfiles-mcp responds to initialize"
else
  fail "dotfiles-mcp initialize failed"
fi

log "=== Results: $PASS passed, $FAIL failed ==="
if [[ "$FAIL" -gt 0 ]]; then
  exit 1
fi
exit 0
