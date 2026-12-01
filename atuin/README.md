# Atuin (`~/.config/atuin`)

SQLite-backed shell history configured in `config.toml`:
- `search_mode = "fuzzy"`, `style = "compact"`, `inline_height = 15`, `auto_sync = false`, `update_check = false`, `ctrl_n_shortcuts = true`.
- **Keybindings:** `zsh/conf.d/10-plugins.zsh` sets `ATUIN_NOBIND="true"` and binds `Ctrl+R` (in `viins` & `vicmd`) to an `fzf` wrapper over `atuin history list --cmd-only`.
