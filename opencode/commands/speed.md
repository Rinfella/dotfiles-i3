---
description: Rank the fastest reliable AI models and providers from live telemetry.
agent: devops
---

# OmniRoute Provider Latency & Speed Benchmark

Inspect current provider cooldowns and resilience state first. If the user
explicitly authorizes a quota-consuming measurement, run
`~/.omniroute/omniroute-benchmark.sh --run` and report the selected combo,
latency, and failures. Without that authorization, report configured priority
order and current unavailable providers only.
