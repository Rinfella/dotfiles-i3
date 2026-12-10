# Mise (`~/.config/mise`)

Universal runtime manager, task runner, and dotfiles symlink manager (`config.toml` & `tasks.toml`).

## Configuration (`config.toml`)
- **Runtimes:** `node = ["26", "24"]` — 26 stays the default; 24 is kept pinned because OmniRoute's CLI/MCP is installed for node@24 only and the mise shim rejects it under node 26 (see `[tasks.omniroute-mcp]`).
- **Dotfiles (`mise dot`):** Symlinks root dotfiles (`~/.gitconfig`, `~/.config/npmrc`, `~/.config/starship.toml`, etc.), XDG config dirs (`~/.config/*`), and `~/.local/share/{easyeffects,rofi/themes}`.
- **Tasks:** `setup`, `packages`, `dotfiles`, `npm`, `env`, `cron`, `udev`, `systemd` (enables `*.service` and `*.timer`), `verify`, `health`, `secrets`, `screenlayout-check`, `doctor`, `clean`, `omniroute-mcp`, plus `update`, `backup`, `cleanup` in `tasks.toml`.
- **Package bootstrap:** Includes the active desktop stack, Remmina, firewalld, and the PipeWire/WirePlumber audio stack.
