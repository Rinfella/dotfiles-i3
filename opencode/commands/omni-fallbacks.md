---
description: Audit provider-agnostic fallback and cooldown readiness.
agent: devops
---

Run `~/.omniroute/omniroute-audit.sh --json`, then inspect `omniroute resilience config show`, `omniroute resilience cooldowns`, and `omniroute resilience breakers`. Report whether quota preflight, provider cooldown, combo cooldown waiting, and circuit breakers are enabled. Use the live database for provider names and status; do not hard-code a provider count, present unavailable/cooling providers separately from healthy ones, and never expose credentials. Do not reset state or send inference prompts.
