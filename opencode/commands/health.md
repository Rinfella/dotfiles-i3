---
description: Audit OmniRoute health and active provider connections without consuming inference quota.
agent: devops
---

# OmniRoute Health & Provider Diagnostics

Run `~/.omniroute/omniroute-audit.sh` first. It is quota-safe and validates the local API catalog, SQLite integrity, combo target shape, removed-provider residue, OpenCode JSON, and unavailable/cooling providers. Then use `omniroute resilience status` and `omniroute resilience cooldowns` for runtime state. Do not invent MCP tool names or send an inference prompt unless the user explicitly asks for a live provider test.
