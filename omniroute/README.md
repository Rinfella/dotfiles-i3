# OmniRoute Centralized AI Gateway & Intelligent Router

> **Host System**: Linux (x86_64) | **OmniRoute Version**: v3.8.54<br>
> **Runtime Environment**: Node.js `v24.16.0` (pinned via `~/.config/doti3/omniroute/.mise.toml`)<br>
> **MCP Server**: `mise exec node@24 -- omniroute --mcp` (global mise node is 26; invoke under node 24 from outside this directory)<br>
> **Local Inference Endpoint**: `http://127.0.0.1:20128/v1`<br>
> **HTTP Health Check**: `http://127.0.0.1:20128/api/health` | **Providers API**: `http://127.0.0.1:20128/api/providers`<br>
> **Daemon Service**: `systemctl --user {status|restart|stop} omniroute`<br>
> **Diagnostic CLI**: `or-doctor` (`~/.local/bin/or-doctor`)

---

## 1. Overview & Architecture

OmniRoute acts as the single unified AI gateway and routing orchestrator across developer tools such as OpenCode, Codex CLI, Cursor, and IDE extensions. It pools connected OAuth/API providers with zero-cost free tiers, providing automated priority failover, context preservation, circuit-breaking against daily limits, and DSML tag sanitization.

### Cognitive Tiering & Failover Architecture
```
                             ┌──────────────────────────────────────┐
                             │       USER REQUEST / WORKSPACE       │
                             └──────────────────┬───────────────────┘
                                                │
                                                ▼
                             ┌──────────────────────────────────────┐
                             │    PRIMARY AGENT / ORCHESTRATOR      │
                             │       (OpenCode / Codex CLI)        │
                             └──────────┬─────────────────┬─────────┘
                                        │                 │
                Subagent Tasks          │                 │ MCP Tools
                (explore, test, db)     │                 │ (tabularis, yerd, docs)
                                        ▼                 ▼
                    ┌───────────────────────────────────────────────┐
                    │          OMNIROUTE UNIFIED GATEWAY            │
                    │           (http://127.0.0.1:20128)            │
                    ├───────────────────────┬───────────────────────┤
                    │ Combos & Auto-Routing │ Shared Infrastructure │
                    │ • combo-code-heavy    │ • SQLite FTS5/Vector  │
                    │ • combo-reason-arch   │ • Stdio MCP Server    │
                    │ • combo-fast-chat     │ • 5-min Circuit Break │
                    │ • combo-free-overflow │ • DSML Sanitizer      │
                    └───────────┬───────────┴───────────────┬───────┘
                                │                           │
             ┌──────────────────┴─────────────────┐         ▼
             │ Tier 1: Connected providers        │ ┌──────────────────────┐
             ├────────────────────────────────────┤ │ Quarantined Bedrock  │
             │ • Mistral / NVIDIA / Ollama        │ │ (manual opt-in)      │
             │ • Codex late fallback (free quota) │ │                      │
             ├────────────────────────────────────┤ └──────────────────────┘
             │ Tier 2 & 3: Free fallbacks         │
             ├────────────────────────────────────┤
             │ • Mistral Codestral (256k, 0.8s)   │
             │ • NVIDIA Nemotron 120B (0.7s)      │
             │ • OpenRouter Nemotron Free (1.2s)  │
             │ • TokenHarbor DeepSeek Flash Free  │
             └────────────────────────────────────┘
```

---

## 2. Active Combos & Routing Topography

All combos are configured in `~/.omniroute/storage.sqlite` (the compatibility symlink to `~/.config/doti3/omniroute`) with an explicit **1,048,576 token context window** (`context_length: 1048576`) to prevent premature history pruning or tool truncation down to 2k characters.

| Combo Name | Strategy | Context Limit | Verified Priority Sequence | Primary Purpose |
| :--- | :---: | :---: | :--- | :--- |
| **`combo-code-heavy`** | **`priority`** | **1,048,576** | Mistral → NVIDIA → Ollama Cloud → **Codex (late fallback)** → FastRouter → Kiro → TokenHarbor → OpenRouter → Void-AI | **Primary Coding & Implementation**: Powers `@coder`, `@test`, and `@debug`. Codex is intentionally late to preserve its free quota. |
| **`combo-reason-architect`**| **`priority`** | **1,048,576** | NVIDIA → FastRouter → Mistral → **Codex (late fallback)** → TokenHarbor → Void-AI | **Architecture, Specs & Deep Review**: Powers `@plan` and `@review`. |
| **`combo-fast-chat`** | **`round-robin`** | **1,048,576** | Void-AI → MNN-AI → Agnes → Aion → Ollama Cloud | **DevOps & Documentation**: Powers `@devops` and `@docs`; no scarce Codex quota is consumed here. |
| **`combo-free-overflow`** | **`round-robin`** | **1,048,576** | • **TokenHarbor DeepSeek V4.1 Flash Free**<br>• **OpenRouter Nemotron 3.5 Super VL Free**<br>• **Void-AI GPT-4.1 Mini**<br>• **MNN-AI Gemini 3.1 Flash Lite**<br>• **KiloCode Nemotron Free** | **Reconnaissance (`@explore`)**: 100% zero-cost model pool for deep file searches, symbol mapping, and directory grepping without draining paid tokens. |
| **`codex-priority-combo`** | **`priority`** | **1,048,576** | Mistral → FastRouter → **Codex (late fallback)** | Dedicated fallback chain for external Codex CLI sessions. |

---

## 3. Direct Standalone Model Execution (No Combo Hijacking)

Greedy wildcard interception in `model_combo_mappings` and `reasoning_routing_rules` has been disabled. You can invoke any individual provider model directly in OpenCode or via API without it being hijacked:

- `omniroute/codex/gpt-6-luna` $\rightarrow$ Routes directly to the connected Codex account.
- `omniroute/mistral/codestral-latest` $\rightarrow$ Routes directly to Mistral Codestral.
- `omniroute/nvidia/nvidia/nemotron-3.5-super-vl-120b-a12b` $\rightarrow$ Routes directly to NVIDIA 120B.
- `omniroute/openrouter/nvidia/nemotron-3.5-super-vl:free` $\rightarrow$ Routes directly to OpenRouter.
- `omniroute/codex/gpt-5.6-luna` $\rightarrow$ Routes directly to the connected Codex account.

---

## 4. Key Engine Configurations

### A. Context Compression & Integrity
- **Engine Mode**: `lite` (lossless whitespace & structural normalization only).
- **Lossy Engines Disabled**: `caveman = false`, `rtk = false`, `ccr = false`, `aggressive = false`.
- **Reasoning Fidelity**: Thinking budget set to `{"mode": "adaptive", "customBudget": 24576, "effortLevel": "high"}` for verbose, articulate chain-of-thought traces.
- **DSML Tag Sanitizer**: Runtime sanitizer active across streaming and non-streaming chunks, stripping `<｜DSML｜function_calls` artifacts before reaching client frontends.
- **Semantic Cache**: Disabled (`semanticCacheEnabled = false`) to eliminate false-positive stale code completions during iterative debugging. Upstream KV prompt caching remains fully active.

### B. Fast Failovers & Circuit Breakers
- **Retry Ceiling**: Reduced from 30s to 8s (`maxRetryIntervalSec: 8`, `requestRetry: 2`).
- **5-Minute 403 Cooldown**: When a free tier provider returns `403 Daily Limit` or `429 Rate Limit`, OmniRoute automatically marks it cooling down for 5 minutes, skipping it with **0ms latency** on subsequent turns.

---

## 5. Diagnostic CLI & Shell Ergonomics

### The `or-doctor` Tool
Run anytime from your terminal:
```bash
or-doctor
```
Audits 12 critical subsystems in $<3\text{s}$:
1. Systemd daemon status, PID, and memory usage.
2. Local port 20128 HTTP readiness and latency.
3. SQLite database integrity (`PRAGMA integrity_check`).
4. Active providers and quota alerts across all 23 endpoints.
5. 1M token headroom verification across all combos.
6. Concurrent live probes across all 4 tiers and combos.

### Shell Shortcuts (Zsh)
Configured in `~/.config/doti3/zsh/conf.d/03-aliases.zsh`:
```zsh
alias or-status='systemctl --user status omniroute --no-pager'     # Daemon status
alias or-restart='systemctl --user restart omniroute && echo "✔ OmniRoute reloaded"' # Restart gateway
alias or-logs='journalctl --user -u omniroute -n 50 -f'            # Follow live daemon logs
alias or-health='curl -s http://127.0.0.1:20128/api/health | jq .' # Check local gateway health
alias or-providers='curl -s -H "Authorization: Bearer $OMNIROUTE_API_KEY" http://127.0.0.1:20128/api/providers | jq .' # List connected providers
alias or-doctor='~/.local/bin/or-doctor'                            # Run diagnostic tool
```

---

## 6. Maintenance & Backups

- **Primary Database**: `~/.omniroute/storage.sqlite` (WAL mode enabled).
- **Automated Backups**: Stored only in `~/.omniroute/db_backups/` (daily pre-write snapshots pruned by `prune-backups.sh`). The duplicate internal scheduled backup mechanism is disabled.
- **Manual Vacuum**:
  ```bash
  sqlite3 ~/.omniroute/storage.sqlite "PRAGMA wal_checkpoint(TRUNCATE); VACUUM; PRAGMA optimize;"
  ```
