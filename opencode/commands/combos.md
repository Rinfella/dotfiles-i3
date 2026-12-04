---
description: List all OmniRoute model combos, routing strategies, and failover chains.
agent: devops
---

# OmniRoute Combos & Failover Inspection

Read the live `combos` table from `~/.omniroute/storage.sqlite` and parse each `data` JSON value. Report each strategy, exact target order, and whether targets are valid objects. For runtime resilience, inspect `omniroute resilience cooldowns` and `omniroute resilience breakers`. Do not mutate combos or send inference prompts.
