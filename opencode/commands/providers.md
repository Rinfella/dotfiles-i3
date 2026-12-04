---
description: Check live upstream AI provider health, quota availability, and latency.
agent: devops
---

# Upstream AI Provider & Quota Diagnostics

Run `~/.omniroute/omniroute-audit.sh --json` and inspect `omniroute resilience cooldowns` and `omniroute resilience breakers`. Use the live database for provider names and status; do not hard-code a provider count. Present unavailable/cooling providers separately from healthy providers, never expose credentials, and do not consume inference quota unless explicitly requested.
