# OmniRoute Integration with OpenCode

## 1. Overview & Connection Architecture

OmniRoute runs locally as an intelligent OpenAI-compatible proxy and routing gateway on port `20128`. OpenCode connects to OmniRoute using the `@ai-sdk/openai-compatible` adapter.

- **OmniRoute Base URL**: `http://127.0.0.1:20128/v1`
- **Health Endpoint**: `http://127.0.0.1:20128/api/health`
- **Providers Endpoint**: `http://127.0.0.1:20128/api/providers`
- **OpenCode Config**: `~/.config/opencode/opencode.json`
- **Primary Coding Model**: `omniroute/combo-code-heavy` (1M token context headroom)
- **Primary Helper Model**: `omniroute/combo-fast-chat` (Sub-second low latency)
- **Canonical Instructions**: `~/.config/ai/AGENTS.md` (Ponytail Senior Dev Mode)

---

## 2. Multi-Provider Bulletproof Combos

OmniRoute pools the currently connected providers into a strict 4-tier cognitive hierarchy. Every combo is configured with an explicit **1,048,576 token context window** (`context_length: 1048576`) to prevent premature history pruning or tool truncation down to 2k characters:

```
Tier 1: Connected paid or OAuth providers
  │
  ▼
Tier 2: Elite High-IQ Free Models (Mistral Codestral ➔ Dahl MiniMax ➔ Ollama DeepSeek)
  │
  ▼
Tier 3: 120B+ Free Powerhouses (NVIDIA Nemotron 120B ➔ OpenRouter Nemotron Free)
  │
  ▼
Tier 4: Zero-Cost Safety Net (TokenHarbor DeepSeek Free ➔ Void-AI GPT-4.1 Mini)
```

### Active Combo Topology

| Combo Model ID | Strategy | Verified Fallback Chain | Primary Agent Role |
| :--- | :---: | :--- | :--- |
| **`omniroute/combo-code-heavy`** | **`priority`** | Remaining configured coding providers and free fallbacks | Primary development: powers `@coder`, `@test`, and `@debug`. |
| **`omniroute/combo-reason-architect`** | **`priority`** | Remaining configured reasoning providers and free fallbacks | Architecture and planning. |
| **`omniroute/combo-fast-chat`** | **`round-robin`** | Remaining configured fast-chat providers | Fast conversational helper. |
| **`omniroute/combo-free-overflow`** | **`round-robin`** | • **TokenHarbor DeepSeek V4.1 Flash Free**<br>• **OpenRouter Nemotron 3.5 Super VL Free**<br>• **Void-AI GPT-4.1 Mini**<br>• **MNN-AI Gemini 3.1 Flash Lite**<br>• **KiloCode Nemotron Free** | Codebase explorer: powers `@explore` for zero-paid-quota repository mapping and symbol grepping. |
| **`omniroute/codex-priority-combo`** | **`priority`** | Mistral Codestral and remaining configured coding providers | Dedicated fallback chain for external Codex CLI sessions. |

---

## 3. Direct Standalone Model Selection (`/model` or `Ctrl+P`)

Greedy wildcard interception in OmniRoute has been disabled. You can select and invoke specific provider models directly in OpenCode without them being hijacked by a combo:

- **`omniroute/mistral/codestral-latest`**: Mistral Codestral Latest (256k context standalone).
- **`omniroute/nvidia/nvidia/nemotron-3.5-super-vl-120b-a12b`**: NVIDIA Nemotron 120B NIM standalone.
- **`omniroute/openrouter/nvidia/nemotron-3.5-super-vl:free`**: OpenRouter Nemotron Free standalone.
- **`omniroute/tokenharbor/deepseek-v4.1-flash:free`**: TokenHarbor DeepSeek Free standalone.

### TUI mode switching

- `Shift+Tab` cycles the configured primary agents: `coder`, `plan`, `build`, and `code-reviewer`.
- `/agents` or `Ctrl+X`, then `A`, opens the agent selector.
- `/model` changes the session model independently. Selecting an agent does not necessarily replace the session's selected model, so use `/model` when you need an explicit model override.
- `/omni-mode` reports the configured agent colors and model assignments.

---

## 4. Parallel Multitasking Subagent Suite

OpenCode is configured with 10 specialized agents in `opencode.json` capable of concurrent execution:

```
                                  [ USER REQUEST ]
                                         │
                                  /multitask <task>
                                         │
                 ┌───────────────────────┼───────────────────────┐
                 ▼                       ▼                       ▼
            [@explore]                [@db]                   [@plan]
         Fast file & symbol      Schema check via        Architecture spec
         grep (zero quota)        Tabularis MCP           & task breakdown
                 │                       │                       │
                 └───────────────────────┼───────────────────────┘
                                         ▼
                                     [@coder]
                             Heavy feature implementation
                             (combo-code-heavy 1M context)
                                         │
                                         ▼
                                     [@test]
                             Automated test generation
                             & runnable assert checks
                                         │
                                         ▼
                                    [@review]
                             Strict security & logic audit
                             on the resulting git diff
```

---

## 5. Quality of Life (QOL) Slash Commands

Registered in `~/.config/opencode/commands/`:

- **`/multitask <task>`**: Automatically orchestrates the parallel subagent pipeline above.
- **`/omni-health`**: Queries OmniRoute to show live status, latency, and quota state of connected providers.
- **`/db-schema [table]`**: Uses Tabularis MCP to describe table definitions, foreign keys, and indexes in markdown.
- **`/clean-git`**: Audits git status, strips untracked scratch files, and runs formatters (`black` for Python, `php-cs-fixer` for PHP).
- **`/refactor-ponytail`**: Simplifies code according to Ponytail lazy senior dev principles.
- **`/git-pr`**: Generates a production-ready Pull Request title and description from `git diff`.

---

## 6. Troubleshooting & Diagnostics

### Run the Diagnostic Tool
Whenever you want to verify your entire gateway and model health, run:
```bash
or-doctor
```
This tests systemd, local port 20128, SQLite integrity, provider states, and fires concurrent probes to all 4 tiers.

### Fast Gateway Controls (Zsh)
```zsh
or-status     # View systemd daemon status & PID
or-restart    # One-touch daemon reload
or-logs       # Follow live daemon logs
or-health     # Query local HTTP health endpoint
or-providers  # List active connected providers
```
