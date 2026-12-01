# Zsh (`~/.config/zsh`)

Modular Zsh configuration loaded via `.zshenv` → `.zshrc` → `conf.d/*.zsh`.

## Layout
- `.zshenv` — XDG base dirs (`XDG_CONFIG_HOME`, `XDG_CACHE_HOME`, `XDG_DATA_HOME`, `XDG_STATE_HOME`), `PATH` (`mise/shims`, `composer`, `yerd`, `go`, `android`), tool history evictions, `OPENCODE_CONFIG_DIR`, and auto-exported `~/.config/ai/env`.
- `.zshrc` — Loads `conf.d/*.zsh`, initializes `starship` (cached with `-nt` mtime check), and configures completion (`compinit -C`).
- `conf.d/00-mise.zsh` — `mise` & `mise dot` aliases (`mr`, `mdot`, `mdota`, `mdots`, `mdotd`).
- `conf.d/00-tmux.zsh` — Auto-attaches/creates collision-safe `session<N>` (or `ssh-<host>` over SSH); bypass with `NO_TMUX=1`.
- `conf.d/01-options.zsh` — History (`HISTFILE` in `$XDG_STATE_HOME/zsh/history`) & shell options.
- `conf.d/01-theme.zsh` — Catppuccin Mocha `LS_COLORS` & `fzf` colors.
- `conf.d/02-keybindings.zsh` — Vi mode, `^y` Yazi picker, navigation keys.
- `conf.d/03-aliases.zsh` — Core aliases, `y()` Yazi cwd wrapper, `oc`/`ocp`/`ocf`/`oco` OpenCode aliases, and `or-*` OmniRoute helpers (`or-providers` reads `$OMNIROUTE_API_KEY`).
- `conf.d/04-mise-node.zsh` — Unsets legacy `NVM_DIR`.
- `conf.d/05-tools.zsh` — `fzf`, `navi` (`^g`), cached `zoxide` & `direnv` (with `-nt` mtime invalidation), `zsh-history-substring-search`, `pkgfile`.
- `conf.d/07-worktrees.zsh` — Git worktree helpers.
- `conf.d/10-plugins.zsh` — `zsh-autosuggestions`, `zsh-syntax-highlighting`, and `atuin` (`ATUIN_NOBIND=true`) + `fzf` `Ctrl+R` history search (`viins` & `vicmd`).
