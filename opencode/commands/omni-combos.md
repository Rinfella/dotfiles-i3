---
description: Show live OmniRoute combos, strategies, exact order, and stale-description drift.
agent: devops
---

Read the live `combos` table from `~/.omniroute/storage.sqlite`. Parse each `data` JSON value, print the strategy and exact model order, and verify every `models[]` entry is an object with `model` and `providerId`. Do not mutate the database.
