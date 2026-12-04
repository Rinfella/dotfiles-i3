# doti3

Dotfiles for **Arch Linux + i3wm**. Managed with [mise](https://mise.jdx.dev).

---

## ⚡ Fresh Machine (One-liner)

```bash
curl -fsSL https://raw.githubusercontent.com/Rinfella/dotfiles-i3/master/bootstrap.sh | bash
```

Installs `git` + `base-devel` → `yay` → `mise` → clones repo → links `mise/` → runs full setup automatically.

## ⚡ Day-to-day Commands

```bash
mise dot apply               # apply / re-apply all dotfile symlinks
mise dot status              # check symlink status
mise dot diff                # preview pending changes
mise run packages            # install / sync all packages via yay
mise run verify              # smoke-test i3, rofi, nvim configs
mise run health              # read-only cross-component health audit
mise run secrets             # scan tracked files for common credential formats
mise run screenlayout-check  # validate layouts and inspect active X outputs
mise run cron                # reinstall crontab entries
mise run udev                # install / refresh monitor hotplug udev rule
mise run systemd             # reload and enable user systemd services & timers
mise run setup               # full re-run: packages → dotfiles → env → cron → udev → systemd → verify
```

---

## 📚 Component Cheatsheets

Each configuration directory has its own dedicated `README.md` with detailed configuration, keybinds, and setup notes:

| Component | Directory | Description |
|-----------|-----------|-------------|
| **i3wm** | [`i3/`](./i3/README.md) | Window manager, tiling, workspace & monitor hotplug keys |
| **Neovim** | [`nvim/`](./nvim/README.md) | Lazy.nvim, native LSP, Obsidian, Lazygit, diagnostic & quickfix jumps |
| **Tmux** | [`tmux/`](./tmux/README.md) | Multiplexer, `C-Space` prefix, session persistence, `Prefix+P` project switcher |
| **Yazi** | [`yazi/`](./yazi/README.md) | Rust TUI file manager, Catppuccin Mocha flavor, shell `y` wrapper |
| **Zsh** | [`zsh/`](./zsh/README.md) | Modular shell, `.zshenv`, cached tool hooks, `atuin` + `fzf` (`Ctrl+R`) |
| **OpenCode** | [`opencode/`](./opencode/README.md) | OpenCode v2 config, OmniRoute gateway, MCP servers, subagents & slash commands |
| **AI Hub** | [`ai/`](./ai/README.md) | Shared `AGENTS.md`, `env`, MCP configs, and skills across OpenCode / Codex / Gemini CLI |
| **OmniRoute** | [`omniroute/`](./omniroute/README.md) | Local AI gateway, provider combos, quota-aware fallback, audit, and rollback tools |
| **Picom** | [`picom/`](./picom/README.md) | Compositor, blur, rounded corners (8px), 75% inactive opacity |
| **Polybar** | [`polybar/`](./polybar/README.md) | Status bar modules, `flock`-serialized hotplug launcher, tray & audio |
| **Dunst** | [`dunst/`](./dunst/README.md) | Notification daemon shortcuts & Catppuccin Mocha styling |
| **Kitty** | [`kitty/`](./kitty/README.md) | Primary GPU terminal (`kitty_mod alt`, JetBrainsMono Nerd Font) |
| **Alacritty** | [`alacritty/`](./alacritty/README.md) | Minimal secondary terminal config |
| **Mise** | [`mise/`](./mise/README.md) | Universal runtime versions, task runner, and dotfiles management |
| **Lazygit** | [`lazygit/`](./lazygit/README.md) | Git TUI, Catppuccin Mocha theme, `delta` pager |
| **Atuin** | [`atuin/`](./atuin/README.md) | SQLite shell history backend (`Ctrl+R` via `fzf` wrapper) |
| **Bat** | [`bat/`](./bat/README.md) | Highlighted file viewer and alias helpers |
| **Rofi** | [`rofi/`](./rofi/README.md) | Application launcher, window switcher, powermenu, clipmenu, layout picker |
| **Rofi Themes** | [`rofi-themes/`](./rofi-themes/README.md) | Custom Rofi theme collection (`deep-purple.rasi`, etc.) |
| **EasyEffects** | [`easyeffects/`](./easyeffects/README.md) | PipeWire audio presets & systemd service controls |
| **RBW** | [`rbw/`](./rbw/README.md) | Bitwarden / Vaultwarden CLI & Rofi picker |
| **Ripgrep** | [`ripgrep/`](./ripgrep/README.md) | Global `rg` configuration and ignore globs |
| **Screenlayout** | [`screenlayout/`](./screenlayout/README.md) | Multi-monitor `xrandr` scripts & hotplug |
| **Systemd** | [`systemd/`](./systemd/README.md) | User services & timers (`omniroute`, `opencode-db-vacuum.timer`, `easyeffects`, `yerd`, `tmux`, `clipmenud`) |
| **Cron** | [`cron/`](./cron/README.md) | User crontab (`battery-alert` low-battery notifier) |
| **Vim** | [`vim/`](./vim/README.md) | Lightweight fallback editor config |
| **Wireplumber** | [`wireplumber/`](./wireplumber/README.md) | PipeWire rule disabling unused HDMI audio card |
| **Composer** | [`composer/`](./composer/README.md) | Global PHP dependencies (`laravel/lsp`, `valet-linux`) |
| **Fastfetch** | [`fastfetch/`](./fastfetch/README.md) | System banner configuration |
| **Fontconfig** | [`fontconfig/`](./fontconfig/README.md) | Monospace font family alias (`JetBrainsMono Nerd Font`) |
| **Git** | [`git/`](./git/README.md) | Global gitignore (`~/.config/git/ignore`) |
| **Autostart** | [`autostart/`](./autostart/README.md) | XDG graphical login autostart desktop entries |
| **GTK (2/3/4)** | `gtk-2.0/`, `gtk-3.0/`, `gtk-4.0/` | Sweet-Dark-v40 theme, Qogir-Dark cursor (40px), Adwaita icons |
| **NWG-Look** | [`nwg-look/`](./nwg-look/README.md) | GTK theme configurator |
| **XSettingsd** | [`xsettingsd/`](./xsettingsd/README.md) | Lightweight XSETTINGS daemon for X11 GTK styling (started by i3) |
| **X11** | [`X11/`](./X11/README.md) | `Xresources` cursor (`Qogir-Dark` 40px) & Xft font rendering settings |

---

## ⚙️ Direct Root Configuration Files

The following configuration files reside directly in the root of `doti3/` and are symlinked via `mise dot apply`:

| File | Target Symlink | Description |
|------|---------------|-------------|
| `starship.toml` | `~/.config/starship.toml` | Cross-shell prompt theme (Catppuccin Mocha palette, Git branch & status, runtime versions) |
| `gitconfig` | `~/.gitconfig` | Global Git configuration (default branch `master`, `delta` pager integration, aliases) |
| `inputrc` | `~/.config/inputrc` | GNU Readline configuration (case-insensitive tab completion, vi/emacs editing modes) |
| `curlrc` | `~/.config/.curlrc` | Default curl flags (follows redirects `-L`, automatic retry, user agent) |
| `wgetrc` | `~/.config/wgetrc` | Default wget behavior (resume support, timeout limits, `~/.cache/wget.log`) |
| `npmrc` | `~/.config/npmrc` | Global NPM XDG cache & prefix paths (`NPM_CONFIG_USERCONFIG`) |
| `pavucontrol.ini` | `~/.config/pavucontrol.ini` | PulseAudio / PipeWire Volume Control window geometry & tab state |
| `mimeapps.list` | `~/.config/mimeapps.list` | XDG default application associations |
| `deploy.sh` | — | **DEPRECATED** — Legacy bash deployment stub (superseded by `mise dot apply`) |
| `bootstrap.sh` | — | Cold-start one-liner bootstrap script for fresh Arch-based Linux machines |
