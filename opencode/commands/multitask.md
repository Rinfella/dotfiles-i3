---
description: Decompose complex tasks into parallel subagents to multitask and distribute workload.
agent: plan
---

# Parallel Multitask Orchestration

Decompose the request in $ARGUMENTS across specialized parallel subagents:

1. **Phase 1: Concurrent Reconnaissance & Specs** (Run in parallel):
   - explore subagent: Gather file paths, existing functions, and dependencies using zero-quota free models.
   - db subagent: If database changes are needed, inspect schema via Tabularis MCP.
   - plan subagent: Draft architecture design and modular component breakdown.
2. **Phase 2: Concurrent Implementation**:
   - coder subagent: Implement business logic and primary application code.
   - test subagent: Create isolated test cases and runnable assert self-checks.
3. **Phase 3: Verification & Polish**:
   - review subagent: Audit the git diff for bugs, edge cases, and security vulnerabilities.
   - docs subagent: Update README, docstrings, or API documentation.

Synthesize all subagent results into an executive summary showing files created/modified and test outcomes.
