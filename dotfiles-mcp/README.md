# Dotfiles MCP

A local Model Context Protocol server bundled with `~/.config/doti3` dotfiles.
It exposes tools so any agent (OpenCode, Cursor, Codex, etc.) can understand,
scan, and safely operate on your dotfiles without guessing conventions.

## Purpose

- Scan directory tree, list files, read file contents safely
- List symlinks and their targets
- List skills (`SKILL.md`) under `ai/plugins` and `ai/kb`
- List MCP config JSON files under `ai/mcp`
- Check systemd user service health (`omniroute`, `easyeffects`, ...)
- Trigger forced logrotate for OpenCode logs
- Verify OmniRoute primary DB and latest backup integrity

## Entry point

```
python3 ~/.config/doti3/dotfiles-mcp/dotfiles_mcp.py
```

It speaks stdio JSON-RPC 2.0 (MCP). No external Python dependencies.

## Installed aliases (zsh)

| Alias | Command |
|-------|---------|
| `dl` | `screenlayout.sh` — unified screen layout manager |
| `dlmcp` | `python3 ~/.config/doti3/dotfiles-mcp/dotfiles_mcp.py` — Dotfiles MCP |
| `ddoctor` | `~/.config/doti3/systemd/user-health-check.sh` — systemd health check |

## Dotfiles Doctor

```
~/.config/doti3/dotfiles-doctor.sh
```

Audits critical files, executables, symlinks, JSON validity, and MCP smoke test.

## Transport

Configure your agent to connect via stdio:

```json
{
  "command": "python3",
  "args": ["/home/rf/.config/doti3/dotfiles-mcp/dotfiles_mcp.py"]
}
```
