# doti3 Usage Guide

This file summarizes core commands, keybindings, and behaviors across your dotfiles setup (i3wm, Neovim, Polybar, systemd services, and more).

---

## i3wm (`i3/`)

### Prerequisites
- `i3-wm`, `picom`, `polybar`, `rofi`, `dunst`, `kitty`
- `maim`, `xdotool`, `feh`, `brightnessctl`, `playerctl`, `blueman`
- `clipmenu`, `rbw`, `rofi-rbw`
- JetBrains Mono Nerd Font

### Keybinds (Mod = Super / Windows key)

#### Applications & System
| Key | Action |
|-----|--------|
| `Mod+Return` | Terminal (`kitty`) |
| `Mod+Shift+Return` | Dropdown terminal (scratchpad) |
| `Mod+space` | App launcher (`rofi`) |
| `Mod+Shift+t` | Window switcher (`rofi`) |
| `Mod+e` | File manager (`thunar`) |
| `Mod+b` | Bluetooth manager (`bluetui`) |
| `Mod+Shift+b` | Toggle Bluetooth hardware |
| `Mod+c` | Clipboard history (`clipmenu` via rofi) |
| `Mod+p` | Bitwarden / Vaultwarden (`rofi-rbw`) |
| `Mod+Shift+e` | Powermenu (logout / reboot / shutdown) |
| `Mod+Escape` | Lock screen |
| `Mod+F1` | Keybinding cheat sheet |
| `Mod+q` | Close focused window |
| `Mod+Shift+c` | Reload i3 config in-place |
| `Mod+Shift+r` | Restart i3 |

#### Navigation & Windows
| Key | Action |
|-----|--------|
| `Mod+h/j/k/l` | Focus window left / down / up / right |
| `Mod+Shift+h/j/k/l` | Move window left / down / up / right |
| `Mod+y` | Split horizontally |
| `Mod+v` | Split vertically |
| `Mod+t` | Toggle split orientation |
| `Mod+1..9` | Switch workspace |
| `Mod+Shift+1..9` | Move window to workspace |
| `Mod+Shift+space` | Toggle floating |

#### Layout Controls
| Key | Action |
|-----|--------|
| `Mod+s` | Stacking layout |
| `Mod+g` | Tabbed layout |
| `Mod+t` | Toggle split |
| `Mod+e` | Fullscreen |
| `Mod+Shift+f` | Floating mode |

---

## Autotiling (systemd user service)

Autotiling automatically switches window split orientation between vertical and horizontal based on window dimensions.

### Manage with systemd
```bash
systemctl --user status autotiling
systemctl --user enable autotiling   # start on login
systemctl --user start autotiling    # start now
systemctl --user stop autotiling     # stop now
```

### Notes
- Autotiling removed from i3 autostart to avoid duplicate/early-start failures.
- It polls i3 IPC readiness before connecting.
- If i3 needs >1s to expose the socket, autotiling may not start automatically (upgrade path: socket polling).

---

## Neovim (`nvim/`)

Lazy-loaded config using `lazy.nvim`, native LSP via `vim.lsp.start`, and `conform.nvim` formatting.

### Dashboard (alpha.nvim)
- Shows on empty startup when no files or directory arguments are passed.
- Shows Telescope file browser if you start nvim with a directory argument (`nvim .`).
- Opens a single file argument normally without dashboard.

### Keybindings
| Key | Action |
|-----|--------|
| `<Space>` | Leader key |
| `<leader>e` | Open nvim-tree in current file’s directory |
| `<leader>o` | Open nvim-tree in current working directory |
| `<leader>fE` | Telescope file_browser in current working directory |
| `<leader>ff` | Telescope find files |
| `<leader>fg` | Telescope live grep |
| `<leader>fb` | Telescope buffers |
| `<leader>fh` | Telescope help tags |
| `<leader>w` | Save |
| `<leader>q` | Quit |
| `<leader>gg` | Lazygit |
| `<leader>xx` | Trouble diagnostics toggle |
| `<leader>nn` | Obsidian new note |
| `<leader>cf` | Format file (conform.nvim) |
| `<leader>mp` | Open markdown file in Obsidian app |
| `<leader>n*` | Obsidian quick actions |
| `[d` / `]d` | Jump diagnostics prev/next |
| `gd` / `K` | LSP definition / hover |
| `<C-h/j/k/l>` | Navigate between vim/tmux panes |

### Format on save
- Enabled by default.
- Toggle off/on with `:FormatDisable` / `:FormatEnable`.
- Language-specific formatters installed via `mason-tool-installer` and `pint`.

### Nvim-tree sidebar explorer
| Key | Action |
|-----|--------|
| `<CR>` / `o` | Open file or enter directory |
| `h` | Collapse directory / go to parent |
| `l` | Expand directory / open file |
| `s` | Open in horizontal split |
| `v` / `i` | Open in vertical split |
| `t` | Open in new tab |
| `q` | Close explorer |
| `H` | Toggle hidden/dotfiles visibility |
| `gr` | Change root to highlighted directory |

---

## Polybar (`polybar/`)

Catppuccin Mocha themed dual-bar layout:
- **Primary bar** (`bar/main`) — main monitor with systray
- **Secondary bar** (`bar/secondary`) — external monitors, no systray

### Modules
- Left: workspaces, weather, cpu, temperature, memory
- Center: xwindow
- Right: clipboard, eth, wlan, vpn, pulseaudio, battery, bluetooth, time, shutdown menu, systray

### Reload
Launch with `polybar/launch.sh` (serialized with `flock` to prevent double bars). Bound to `Mod+Shift+r` i3 reload already handles polybar via script.

---

## dotfiles-doctor.sh

Run to audit dotfiles integrity, symlinks, scripts, configs, autotiling service, essential binaries, environment variables, and tracked unwanted files.

```bash
./dotfiles-doctor.sh
```

Exit code 0 = all checks pass.

---

## bootstrap.sh

Cold-start bootstrap script for fresh Arch-based machines:
- Installs git, base-devel, yay, mise
- Clones doti3 repo if missing
- Links mise config
- Runs `mise install` and `mise run setup`
- Installs linting tools and activates pre-commit hook

Usage:
```bash
curl -fsSL https://raw.githubusercontent.com/Rinfella/dotfiles-i3/master/bootstrap.sh | bash
```

---

## Linting & Formatting Enforcement

Tools: `shellcheck`, `shfmt`, `ruff`, `stylua`.

A pre-commit hook (`pre-commit.sh`) runs these tools on staged `.sh`, `.bash`, `.py`, `.lua` files before committing, fixing issues automatically where possible.

Activate hook:
```bash
ln -sfn ../../pre-commit.sh .git/hooks/pre-commit
```

---

## Systemd User Services

Check/enable user services:
```bash
systemctl --user status <service>
systemctl --user enable <service>
systemctl --user start <service>
```

Services: `autotiling`, `clipmenud`, `easyeffects`, `omniroute`, etc.

---

## Miscellaneous

- `mise` manages runtimes and dotfile symlinks (`mise dot apply`, `mise dot status`, etc.).
- Secrets scan available via `mise run secrets`.
- Health audit via `mise run health`.

---

## Tmux (`tmux/`)

Terminal multiplexer with `C-Space` prefix, Catppuccin Mocha styling, and TPM plugins.

### Keybindings
| Key | Action |
|-----|--------|
| `C-Space` | Prefix key (replaces default `C-b`) |
| `Prefix + O` | Reload tmux config |
| `Prefix + \|` | Split pane horizontally in current path |
| `Prefix + -` | Split pane vertically in current path |
| `Prefix + h/j/k/l` | Navigate panes (vim-style) |
| `Ctrl+h/j/k/l` | Seamless pane navigation (`vim-tmux-navigator`) |
| `Ctrl+Shift+H` | Previous window (no prefix) |
| `Ctrl+Shift+R` | Next window (no prefix) |
| `Prefix + P` | Project switcher (popup over sessions, `~/.config/doti3`, `~/projects`) |
| `Prefix + s` | Choose session |
| `Prefix + r` | Rename session |
| `Prefix + X` | Kill session |
| `Prefix + S` / `Prefix + R` | Resurrect save/restore session |
| `Prefix + F` | tmux-fzf finder |

### Notes
- Auto-start in `zsh/conf.d/00-tmux.zsh` attaches to a collision-safe session (bypass with `NO_TMUX=1`).
- TPM plugins: `tmux-sensible`, `tmux-resurrect`, `tmux-continuum`, `vim-tmux-navigator`, `tmux-nerd-font-window-name`, `tmux-yank`, `tmux-fzf`.

---

## Zsh (`zsh/`)

Modular shell with XDG base dirs, Starship prompt, and misc helpers.

### Keybindings & Aliases
| Key / Alias | Action |
|-------------|--------|
| `^g` | Navi picker |
| `Ctrl+R` | Atuin / fzf history search (vi & normal modes) |
| `^y` | Yazi file picker |
| `y()` | Yazi wrapper that opens in current directory |
| `oc` / `ocp` / `ocf` / `oco` | OpenCode aliases |
| `or-providers` | OmniRoute providers (reads `$OMNIROUTE_API_KEY`) |
| `mr` / `mdot` / `mdota` / `mdots` / `mdotd` | Mise & mise dot aliases |

### Notes
- History stored in `$XDG_STATE_HOME/zsh/history`.
- Shell options configured for history management and completion caching.
- `fzf`, `zoxide`, `direnv`, `zsh-autosuggestions`, `zsh-syntax-highlighting` loaded via `conf.d/*.zsh`.
- Vi mode enabled with navigation keys.

---

