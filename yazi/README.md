# Yazi (`~/.config/yazi`)

Terminal file manager configured with the `catppuccin-mocha` flavor (`theme.toml`), custom openers (`yazi.toml`), and Vim-like keybindings (`keymap.toml`).

## Files
- `yazi.toml` — Manager layout (`1:4:3` ratio), natural sort, `hidden` shown, `nvim` opener for text/dir fallback.
- `theme.toml` — `[flavor] use = "catppuccin-mocha"`.
- `keymap.toml` — Custom keybindings for navigation, selection, tabs, and file actions.

## Keybindings (`keymap.toml`)
- **Navigation:** `j`/`k` (move), `h` (`leave` parent), `l` (`enter` child dir), `H`/`L` (history back/forward), `gg`/`G` (top/bottom), `<C-u>`/`<C-d>` (half-page).
- **Preview:** `<A-j>`/`<A-k>` (scroll preview).
- **Files:** `<Space>` (toggle select), `o`/`<Enter>` (open), `O` (`open --interactive`), `y`/`x`/`p` (yank/cut/paste), `d`/`D` (trash/delete), `a` (create), `r` (rename).
- **Search / Jump:** `/` (find), `f` (`filter --smart`), `z` (fzf), `Z` (zoxide).
- **Tabs:** `t` (create), `<C-q>` (close), `[` / `]` (prev/next).

## Shell Integration (`y`)
`zsh/conf.d/03-aliases.zsh` defines `y()`, which launches `yazi --cwd-file` and `cd`s into the last visited directory on exit.
