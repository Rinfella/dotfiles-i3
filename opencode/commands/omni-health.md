---
description: Run the local quota-safe OmniRoute and OpenCode audit.
agent: devops
---

Run `~/.omniroute/omniroute-audit.sh` and report the result. This is a metadata/configuration audit only; do not send a test inference request. Explain any unavailable or cooling provider, malformed combo target, invalid config, or nonzero exit status. Then use `omniroute resilience status` and `omniroute resilience cooldowns` for runtime state.
