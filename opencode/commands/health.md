---
description: Audit OmniRoute health, check active AI provider connections, and test live combo latency.
agent: devops
---

# OmniRoute Health & Provider Diagnostics

Inspect the status of the local OmniRoute proxy and connected AI providers:

1. **Service & Upstream Check**:
   - Use `omniroute_get_health` to verify proxy uptime and error rates.
   - Use `omniroute_check_quota` to inspect available quota and rate-limit windows across providers.
2. **Database Integrity**:
   - Run `omniroute_db_health_check` to verify SQLite storage integrity and WAL state.
3. Output an executive health report showing active providers, remaining quota buckets, and latency status.
