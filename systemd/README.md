# Systemd User Units (`~/.config/systemd/user`)

User-level services and timers symlinked from `~/.config/doti3/systemd/` via `mise dot apply` and enabled via `mise run systemd`.

## Units
- `omniroute.service` — OmniRoute AI proxy daemon (`%h/.omniroute`, `%h/.local/share/mise/shims/omniroute`).
- `omniroute-backup-prune.service` + `.timer` — Daily (`04:00`) OmniRoute SQLite backup pruning.
- `opencode-db-vacuum.service` + `.timer` — Weekly (`Sun 03:30`, `Persistent=true`) OpenCode SQLite WAL checkpoint, `VACUUM`, and `PRAGMA optimize`.
- `easyeffects.service` — EasyEffects PipeWire audio service (`--gapplication-service`).
- `clipmenud.service` — Clipboard daemon (`RestrictAddressFamilies=AF_UNIX`, `After=graphical-session.target`).
- `tmux.service` — Detached tmux session (`Restart=on-failure`, saves via `tmux-resurrect` on stop).
- `yerd.service` — Yerd local PHP/web development service.
