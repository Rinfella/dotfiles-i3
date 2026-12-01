# Tmux (`~/.config/tmux`)

Terminal multiplexer configured in `tmux.conf` with `C-Space` prefix, Catppuccin Mocha styling, and TPM plugins.

## Keybindings
- **Prefix:** `C-Space` (`unbind C-b`)
- **Reload config:** `Prefix + O`
- **Split panes:** `Prefix + |` (horizontal) / `Prefix + -` (vertical) in current path
- **Pane navigation:** `Prefix + h/j/k/l` or seamless `Ctrl+h/j/k/l` (`vim-tmux-navigator`)
- **Window switching:** `Ctrl+Shift+H` (prev) / `Ctrl+Shift+R` (next) without prefix
- **Project switcher:** `Prefix + P` (runs `scripts/session-switcher` popup over active sessions, `~/.config/doti3`, and `~/projects` with exact `=session` matching)
- **Session management:** `Prefix + s` (`choose-session`), `Prefix + r` (rename), `Prefix + X` (kill), `Prefix + S`/`R` (resurrect save/restore)
- **tmux-fzf:** `Prefix + F` (`set-environment -g TMUX_FZF_LAUNCH_KEY "F"`)

## Plugins & Dependencies
- `tpm`, `tmux-sensible`, `tmux-resurrect`, `tmux-continuum`, `vim-tmux-navigator`, `tmux-nerd-font-window-name` (configured via `tmux-nerd-font-window-name.yml`, requires `yq`), `tmux-yank`, `tmux-fzf`.
- Auto-start in `zsh/conf.d/00-tmux.zsh` can be bypassed with `NO_TMUX=1`.
