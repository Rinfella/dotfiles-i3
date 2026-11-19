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

OmniRoute pools **23 connected AI providers** into a strict 4-tier cognitive hierarchy. Every combo is configured with an explicit **1,048,576 token context window** (`context_length: 1048576`) to prevent premature history pruning or tool truncation down to 2k characters:

```
Tier 1: Paid AGY Subscription (Claude Opus/Sonnet Nov 25 ➔ Gemini 3.8 Flash High active now)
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
| **`omniroute/combo-code-heavy`** | **`priority`** | 1. **AGY Claude Sonnet 4.6** (Active Nov 25)<br>2. **AGY Gemini 3.8 Flash High** (Active NOW, 1M context)<br>3. **Mistral Codestral Latest** (256k context, ~0.8s)<br>4. **NVIDIA Nemotron 3.5 Super VL 120B** (~0.7s)<br>5. **OpenRouter Nemotron 3.5 Super VL Free** (~1.2s)<br>6. **TokenHarbor DeepSeek V4.1 Flash Free** (~2.0s)<br>7. **Void-AI GPT-4.1 Mini** | Primary development: powers `@coder`, `@test`, and `@debug`. Guaranteed zero downtime during quota limits. |
| **`omniroute/combo-reason-architect`** | **`priority`** | 1. **AGY Claude Opus 4.6 Thinking** (Active Nov 25)<br>2. **AGY Claude Sonnet 4.6**<br>3. **AGY Gemini 3.8 Flash High** (High reasoning, 1M context)<br>4. **OpenRouter Nemotron 3.5 Super VL Free** (~1.2s)<br>5. **Mistral Codestral Latest** (~0.8s)<br>6. **NVIDIA Nemotron 3.5 Super VL 120B** (~0.7s)<br>7. **TokenHarbor DeepSeek V4.1 Flash Free** (~2.0s)<br>8. **Void-AI GPT-4.1 Mini** | Architecture & planning: powers `@plan` and `@review` with high reasoning budget (24,576 tokens). |
| **`omniroute/combo-fast-chat`** | **`round-robin`** | • **AGY Gemini 3.5 Flash Lite** (Sub-second flash)<br>• **Void-AI GPT-4.1 Mini**<br>• **MNN-AI Gemini 3.1 Flash Lite**<br>• **Agnes 3.0 Flash**<br>• **Aion Labs Aion 3.0 Mini**<br>• **Ollama Cloud DeepSeek Flash** | Fast conversational helper: powers `@devops` and `@docs` for rapid terminal analysis and documentation. |
| **`omniroute/combo-free-overflow`** | **`round-robin`** | • **TokenHarbor DeepSeek V4.1 Flash Free**<br>• **OpenRouter Nemotron 3.5 Super VL Free**<br>• **Void-AI GPT-4.1 Mini**<br>• **MNN-AI Gemini 3.1 Flash Lite**<br>• **KiloCode Nemotron Free** | Codebase explorer: powers `@explore` for zero-paid-quota repository mapping and symbol grepping. |
| **`omniroute/codex-priority-combo`** | **`priority`** | 1. **AGY Claude Sonnet 4.6**<br>2. **AGY Gemini 3.8 Flash High**<br>3. **Mistral Codestral Latest**<br>4. **OpenRouter Nemotron Free** | Dedicated fallback chain for external Codex CLI sessions. |

---

## 3. Direct Standalone Model Selection (`/model` or `Ctrl+P`)

Greedy wildcard interception in OmniRoute has been disabled. You can select and invoke specific provider models directly in OpenCode without them being hijacked by a combo:

- **`omniroute/agy/gemini-3.8-flash-high`**: Gemini 3.8 Flash High with 1M context and deep reasoning.
- **`omniroute/agy/claude-sonnet-4-6`**: Direct Claude Sonnet 4.6 (Paid AGY).
- **`omniroute/agy/claude-opus-4-6-thinking`**: Direct Claude Opus 4.6 Thinking (Paid AGY).
- **`omniroute/mistral/codestral-latest`**: Mistral Codestral Latest (256k context standalone).
- **`omniroute/nvidia/nvidia/nemotron-3.5-super-vl-120b-a12b`**: NVIDIA Nemotron 120B NIM standalone.
- **`omniroute/openrouter/nvidia/nemotron-3.5-super-vl:free`**: OpenRouter Nemotron Free standalone.
- **`omniroute/tokenharbor/deepseek-v4.1-flash:free`**: TokenHarbor DeepSeek Free standalone.
- **`omniroute/agy/gemini-3.5-flash-lite`**: Ultra-fast flash editor.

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
- **`/providers`**: Queries OmniRoute to show live status, latency, and quota state of your 23 providers.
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
