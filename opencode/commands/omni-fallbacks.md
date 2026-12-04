---
description: Audit provider-agnostic fallback and cooldown readiness.
agent: devops
---

Run `~/.omniroute/omniroute-audit.sh --json`, then inspect `omniroute resilience config show`, `omniroute resilience cooldowns`, and `omniroute resilience breakers`. Report whether quota preflight, provider cooldown, combo cooldown waiting, and circuit breakers are enabled. Do not reset state or send inference prompts.
