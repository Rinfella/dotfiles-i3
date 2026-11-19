---
description: Check live upstream AI provider health, quota availability, and latency.
agent: devops
---

# Upstream AI Provider & Quota Diagnostics

Execute an audit of active OmniRoute AI providers:

1. Query OmniRoute local API for health and active connection statuses across the 23 connected endpoints.
2. Verify primary paid account status:
   - Check agy account availability (Claude Opus/Sonnet quota reset date vs active Gemini Flash High 1M context).
3. Check fallback readiness:
   - Confirm healthy response from Tier 2/3 providers (Mistral, NVIDIA, Ollama-Cloud, Dahl, Kiro).
4. Present a concise markdown table with Provider Name, Primary Models, Status, and Failover Priority.
