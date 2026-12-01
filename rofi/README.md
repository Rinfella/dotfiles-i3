# Rofi (`~/.config/rofi`)

Application launcher and custom dmenu frontends (`config.rasi` imports `~/.local/share/rofi/themes/deep-purple.rasi`).

## Themes & Usage
- `rofidmenu.rasi` — App launcher (`Mod+space`) & window switcher (`Mod+Shift+t`).
- `rofikeyhint.rasi` — Keybindings help popup (`Mod+F1`).
- `powermenu.rasi` — Shutdown / reboot / lock / suspend menu (`Mod+Shift+e`).
- `clipmenu.rasi` — Clipboard history (`CM_LAUNCHER=rofi clipmenu -theme ~/.config/rofi/clipmenu.rasi`).
- `screen-layout.rasi` — Monitor layout switcher (`Mod+Shift+p` → `~/.config/i3/scripts/screen-layout`).
- `rbw` picker — `rofi-rbw --selector-args="-theme ~/.config/rofi/rofidmenu.rasi"`.
