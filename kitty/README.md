# Kitty (`~/.config/kitty`)

GPU-accelerated primary terminal configured in `kitty.conf`.

## Configuration Highlights
- **Font:** `JetBrainsMono Nerd Font` (size `10.0`).
- **Theme:** Catppuccin Mocha (`#1e1e2e` background, `#cdd6f4` foreground).
- **Modifier (`kitty_mod`):** `alt` (note: `kitty_mod+w`, `h`, `j`, `k`, `l`, and `enter` are explicitly mapped to `no_op` so they pass through to `tmux` / `nvim`).
- **Window:** `remember_window_size no`, `initial_window_width 85c`, `initial_window_height 25c`, `confirm_os_window_close 0`.

## Keybindings
- `Ctrl+Shift+C` / `Ctrl+Shift+V` — Copy / Paste
- `Alt+Equal` / `Alt+Minus` / `Alt+Backspace` — Increase / Decrease / Reset font size
- `Alt+F11` — Toggle fullscreen
- `Alt+Shift+E` — Edit `kitty.conf`
- `Alt+F5` — Reload `kitty.conf`
