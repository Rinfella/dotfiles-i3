# `~/.config/opencode` — OpenCode Configuration Root

Thin client configuration for OpenCode. Connected to OmniRoute local gateway on `http://127.0.0.1:20128/v1` and centralized AI Hub at `~/.config/ai/`.

---

## 1. Directory Layout

```
~/.config/opencode/
├── opencode.json            # Main config: model providers, MCP, subagents, formatters, permissions
├── cli.json                 # OpenCode v2 CLI/TUI preferences (Catppuccin, mouse, attention alerts; gitignored)
├── service.json             # Local v2 background service credentials (gitignored)
├── rate-limit-fallback.json # Rate-limit failover policy (cycle mode, 8s max delay)
├── plugins/                 # Local plugin overrides (if any; rate-limit-fallback loaded via npm)
├── skills/ → ~/.config/ai/skills/   # SYMLINK — global domain skills
└── commands/                # Slash command .md files (/multitask, /providers, /db-schema, etc.)
```

---

## 2. Active MCP Servers

All MCP servers are configured in `opencode.json` using robust execution paths (`npx -y`, absolute system paths, or `mise exec` for pinned runtimes):

| Server | Status | Transport Command | Purpose & Environment |
| :--- | :---: | :--- | :--- |
| **`tabularis`** | **Enabled** | `/usr/bin/tabularis --mcp` | Safe visual database management, schema inspection, and query plans |
| **`yerd`** | **Enabled** | `yerd mcp` | Local PHP, web server, and development service orchestration |
| **`context7`** | **Enabled** | `npx -y @upstash/context7-mcp` | Real-time framework and library documentation lookup (`CONTEXT7_API_KEY`) |
| **`firecrawl`** | **Enabled** | `npx -y firecrawl-mcp@2` | Deep web crawling, documentation extraction, and search (`FIRECRAWL_API_KEY`, `FIRECRAWL_API_URL`) |
| **`sequential-thinking`** | **Enabled** | `npx -y @modelcontextprotocol/server-sequential-thinking` | Structured multi-step reasoning with revision and branching |
| **`github`** | **Enabled** | `npx -y @modelcontextprotocol/server-github` | Pull Requests, issues, and commit inspection (`GITHUB_TOKEN`) |
| **`omniroute`** | **Enabled** | `mise exec node@24 -- omniroute --mcp` | Provider, health, combo and fallback tooling (110 tools). Runs under node 24 because omniroute is installed for node@24 only |
| **`filesystem`** | **Enabled** | `npx -y @modelcontextprotocol/server-filesystem@latest ~/.config/doti3 --read-only` | Read-only filesystem access scoped to the dotfiles repo |

---

## 3. Specialized Subagent Suite (Parallel Multitasking)

Configured in `opencode.json` for parallel workload distribution:

| Subagent | Mode | Assigned Model Tier | Permissions | Primary Function |
| :--- | :---: | :--- | :--- | :--- |
| **`@coder`** | **Primary** | `omniroute/combo-code-heavy` | `edit: allow`<br>`bash: allow` | Main development agent: implements features, writes clean logic, and resolves tickets. |
| **`@plan`** | **Primary** | `omniroute/combo-reason-architect` | `edit: deny`<br>`bash: deny` | Read-only architecture planner: designs modular roadmaps and specifications without touching code. |
| **`@build`** | **Primary** | `omniroute/combo-code-heavy` | `edit: allow`<br>`bash: allow` | Scaffolding, migrations, services, jobs, policies, system updates, and builds. |
| **`@code-reviewer`** | **Primary** | `omniroute/combo-reason-architect` | `edit: deny`<br>`bash: allow` | Deep codebase & security auditor (`audit-codebase` workflow). |
| **`@debug`** | Subagent | `omniroute/combo-reason-architect` | `edit: allow`<br>`bash: allow` | Root-cause debugger: stack traces, concurrency bugs, and runtime errors. |
| **`@deep-debugger`** | Subagent | `omniroute/combo-reason-architect` | `edit: allow`<br>`bash: allow` | Deep architectural debugging, memory leaks, and async race conditions. |
| **`@explore`** | Subagent | `omniroute/combo-free-overflow` | `edit: deny`<br>`bash: allow` | Fast repo reconnaissance: greps symbols and maps files with **zero paid quota**. |
| **`@review`** | Subagent | `omniroute/combo-reason-architect` | `edit: deny`<br>`bash: deny` | Strict security and quality reviewer: audits staged git diffs for regressions. |
| **`@test`** | Subagent | `omniroute/combo-code-heavy` | `edit: allow`<br>`bash: allow` | Test engineer: writes isolated unit tests and runs assertions. |
| **`@fast-patch`** | Subagent | `omniroute/combo-fast-chat` | `edit: allow`<br>`bash: allow` | Fast editor: minor typos, docstrings, and one-liner corrections. |
| **`@db`** | Subagent | `omniroute/combo-code-heavy` | `edit: allow`<br>`bash: allow` | Database specialist: inspects schemas via Tabularis MCP, drafts migrations, and verifies indexes. |
| **`@devops`** | Subagent | `omniroute/combo-fast-chat` | `edit: allow`<br>`bash: allow` | System administrator: systemd services, containers, journalctl logs, and OmniRoute diagnostics. |
| **`@docs`** | Subagent | `omniroute/combo-fast-chat` | `edit: allow`<br>`bash: deny` | Technical writer: drafts READMEs, changelogs, and API documentation. |
| **`@fastapi`** | Subagent | `omniroute/combo-code-heavy` | `edit: allow`<br>`bash: allow` | FastAPI specialist for routers, Pydantic v2 schemas, and dependency injection. |
| **`@refactor`** | Subagent | `omniroute/combo-code-heavy` | `edit: allow`<br>`bash: allow` | Ponytail lazy senior dev simplifier (YAGNI, stdlib first, assert checks). |

---

## 4. Slash Commands

Custom commands registered in `opencode.json` and `~/.config/opencode/commands/`:

### Quality of Life & Diagnostics
- **`/skills`**, **`/multitask <task>`**, **`/audit-codebase`**, **`/audit-db`**
- **`/health`**, **`/combos`**, **`/speed`**, **`/providers`** (OmniRoute telemetry)
- **OmniRoute ops (quota-safe)**: **`/omni-health`**, **`/omni-combos`**, **`/omni-fallbacks`**, **`/omni-benchmark`**, **`/omni-mode`**, **`/omni-codex-status`**, **`/omni-dry-run`**, **`/omni-restore`**
- **`/db-schema [table]`**, **`/clean-git`**, **`/cleanup`**, **`/debug-log`**

### Workflow & Ponytail Senior Dev
- **`/refactor-ponytail`**, **`/git-pr`**, **`/commit`**, **`/review`**, **`/web-docs <library>`**, **`/docs`**, **`/explore`**, **`/deep-debug`**

### Framework & DevOps Helpers
- **Laravel / FastAPI**: `/filament`, `/seed`, `/debug`, `/test`, `/routes`, `/make-migration`, `/make-service`, `/make-observer`, `/make-policy`, `/make-job`, `/fastapi`
- **System (Arch Linux)**: `/sys-update`, `/sys-service`, `/sys-packages`, `/sys-logs`, `/sys-stats`, `/devops`, `/init-workspace`

---

## 5. Code Formatters

Configured in `opencode.json` to auto-format files on save:
- **Python (`.py`)**: `/usr/bin/black -q $FILE` (PEP 8 compliant formatting)
- **PHP (`.php`)**: `vendor/bin/php-cs-fixer fix $FILE`

---

## 6. Global Instructions & Guidelines

OpenCode loads **`~/.config/ai/AGENTS.md`** natively via `instructions` (zero plugin overhead, shared across AI tools):
- **Ponytail Lazy Senior Dev Mode**: The best code is the code never written. YAGNI first, stdlib first, minimal diffs. Also available on demand via `/refactor-ponytail`.
- **Trust Boundaries**: Strict validation, safe backups before editing, non-destructive database migrations.
- **Clean Checks**: Exactly ONE runnable assert self-check left behind per non-trivial logic change.

---

## 7. Storage Maintenance

OpenCode v2 stores sessions and message parts in `~/.local/share/opencode/opencode.db`:
- **Automated Weekly Vacuum**: `opencode-db-vacuum.timer` runs every Sunday at `03:30` (`Persistent=true`) to checkpoint WAL, `VACUUM`, and run `PRAGMA optimize;`.
- **Manual Maintenance**: Run `opencode service stop && sqlite3 ~/.local/share/opencode/opencode.db "PRAGMA wal_checkpoint(TRUNCATE); VACUUM; PRAGMA optimize;"` anytime after upgrading or pruning sessions.
