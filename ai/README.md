# `~/.config/ai` — Shared AI Hub

Single source of truth for shared AI agent instructions, skills, MCP server configs, and environment secrets across OpenCode, Antigravity (`agy`), Codex, and Gemini CLI.

## Directory Structure

```
~/.config/ai/
├── AGENTS.md           # Canonical Ponytail ("lazy senior dev") behavioral ruleset
├── env                 # Shared API keys & secrets (gitignored, auto-exported in .zshenv)
├── mcp/
│   ├── mcp_config.json # Shared MCP server registry (symlinked by agy at ~/.gemini/antigravity-cli/mcp)
│   └── <tool>/         # Per-MCP setup & usage notes
├── skills/             # Shared domain skills (symlinked by OpenCode & agy)
├── projects/           # Per-project agent metadata (gitignored)
└── sidecars/           # Sidecar runtime state (gitignored)
```

## Active Skills (`skills/`)

- `audit-codebase` — Full-stack architectural, security, and quality audit
- `code-simplifier` — Refactoring & complexity reduction
- `devops-helper` — Systemd, Docker, journalctl, and Arch Linux diagnostics
- `fastapi-python-dev` — Python 3.12+ / FastAPI / Pydantic v2 patterns
- `firecrawl` — Web search, scraping, and crawling via Firecrawl MCP
- `git-diff-reviewer` — Pre-commit git diff security & quality review
- `laravel-assistant` — Laravel, Filament, migrations, and Eloquent patterns
- `modern-web-developer` — Frontend, CSS/Tailwind, accessibility, and Core Web Vitals
- `sqlite-db-tuning` — SQLite WAL, vacuum, PRAGMA, and query plan tuning

## Override Chain

Project-local (`.agents/`, `AGENTS.md`) → Agent-specific (`~/.gemini/`, `~/.config/opencode/`) → Global Hub (`~/.config/ai/`).
