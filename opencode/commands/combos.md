---
description: List all OmniRoute model combos, routing strategies, and failover chains.
agent: devops
---

# OmniRoute Combos & Failover Inspection

Inspect the configured routing combos and failover chains:

1. **Active Combos**:
   - Use `omniroute_list_combos` to inspect configured model combos (`combo-code-heavy`, `combo-reason-architect`, `combo-fast-chat`, `combo-free-overflow`, `codex-priority-combo`, `weighted-balanced`, `round-robin-fast`).
2. **Metrics & Performance**:
   - Use `omniroute_get_combo_metrics` to display recent request distribution, TTFT, and failover frequency.
3. Summarize the priority sequence, active models, and recommended combo for the current task.
