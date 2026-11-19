# ~/.config/ai — Global AI Agent Hub

The central source of truth for all agents: OpenCode, Antigravity CLI / Gemini, and Codex CLI.

```
PROJECT (.agents/, CLAUDE.md, AGENTS.md)  → overrides
AGENT   (~/.config/opencode/, ~/.gemini/)  → overrides
GLOBAL  (~/.config/ai/)
```

---

## 1. Directory Layout & Shared Symlinks

```
~/.config/ai/              ← Central Hub (symlinked from ~/.config/doti3/ai)
├── AGENTS.md              ← Global Persona & Rules (Ponytail Senior Dev Mode)
├── RULES.md               ← This architectural guide
├── env                    ← Shared environment variables & API tokens
├── mcp/
│   ├── mcp_config.json    ← Global MCP definitions (Gemini/Cascade/Antigravity)
│   └── <tool>/README.md   ← Consolidated documentation per tool
├── skills/                ← Reusable Agent Skills (Markdown execution guides)
│   ├── audit-codebase/
│   ├── code-simplifier/
│   ├── devops-helper/
│   ├── fastapi-python-dev/
│   ├── firecrawl/
│   ├── git-diff-reviewer/
│   ├── laravel-assistant/
│   ├── modern-web-developer/
│   └── sqlite-db-tuning/
└── projects/              ← Per-project notes and schemas
```

### Agent Integration Wiring

| Agent | Shared Path Symlinks | Agent-Specific Workspace |
| :--- | :--- | :--- |
| **OpenCode** | `skills/` $\rightarrow$ `~/.config/ai/skills` | `~/.config/opencode/opencode.json`<br>`~/.config/opencode/commands/` |
| **Antigravity / Gemini** | `config/` $\rightarrow$ `~/.config/ai`<br>`skills/` $\rightarrow$ `~/.config/ai/skills`<br>`mcp/` $\rightarrow$ `~/.config/ai/mcp` | `~/.gemini/settings.json`<br>`~/.gemini/antigravity-cli/brain/` |
| **Codex CLI** | `.env` $\rightarrow$ `~/.config/ai/env` | `~/.config/codex/config.toml`<br>`~/.config/codex/skills/` |

---

## 2. OmniRoute AI Gateway (:20128)

OmniRoute operates as the local inference proxy on `http://127.0.0.1:20128`:
- **Protocol**: OpenAI-compatible (`http://127.0.0.1:20128/v1`).
- **Authentication**: `Authorization: Bearer ${OMNIROUTE_API_KEY}`.
- **Failover Strategy**:
  - `combo-code-heavy`: High-priority coding models (Tier 1 AGY $\rightarrow$ Tier 2 Mistral Codestral $\rightarrow$ Tier 3 NVIDIA Nemotron $\rightarrow$ Tier 4 TokenHarbor).
  - `combo-reason-architect`: Deep thinking models (Gemini Flash High $\rightarrow$ Nemotron 120B).
  - `combo-fast-chat` & `combo-free-overflow`: 100% free multi-provider round-robin for reconnaissance and documentation.
- **MCP Optimization**:
  - `omniroute` MCP is **disabled** in OpenCode and `mcp_config.json` to prevent ~10,000 tokens of schema overhead on every turn.
  - Gateway diagnostics are performed via `/providers` slash command and `or-doctor` CLI.

---

## 3. High-Performance MCP Suite

All agents share access to lean, high-utility development MCP tools:

| Server | Invocation | Primary Function |
| :--- | :--- | :--- |
| **`tabularis`** | `/usr/bin/tabularis --mcp` | Non-destructive database inspection, table schemas, and query plans. |
| **`yerd`** | `yerd mcp` | Local PHP, web server, and development service orchestration. |
| **`context7`** | `npx -y @upstash/context7-mcp` | Up-to-date framework & library documentation. |
| **`firecrawl`** | `npx -y firecrawl-mcp` | Deep web crawling, documentation extraction, and search. |
| **`github`** | `npx -y @modelcontextprotocol/server-github` | Pull Requests, issues, and commit inspection. |
| **`sequential-thinking`**| `npx -y @modelcontextprotocol/server-sequential-thinking` | Multi-step reasoning scratchpad for thorny refactoring tasks. |

---

## 4. Diagnostics & Maintenance Tools

- **`or-doctor`**: End-to-end diagnostic checking systemd, HTTP latency, SQLite integrity, provider states, and live model probes.
- **`or-*` Zsh Aliases**: `or-status`, `or-restart`, `or-logs`, `or-health`, `or-providers`, `or-doctor`.
- **OpenCode Slash Commands**:
  - `/skills`: Displays the catalog of all global agent skills.
  - `/multitask <task>`: Orchestrates concurrent subagents for parallel execution.
  - `/providers`: Live upstream provider latency and quota audit.
  - `/db-schema [table]`: Markdown representation of database schemas via Tabularis.
  - `/clean-git`: Pre-commit scratch cleanup and formatting.
  - `/refactor-ponytail`: Code simplification audit.
