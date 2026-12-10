---
description: Run Dotfiles Doctor to audit critical files, executables, symlinks, JSON validity, and Dotfiles MCP health.
agent: plan
model: omniroute/combo-reason-architect
---

Run the Dotfiles Doctor audit script at `~/.config/doti3/dotfiles-doctor.sh` and report the results.

Requirements:
1. Execute `~/.config/doti3/dotfiles-doctor.sh` and capture its output.
2. Summarize which checks passed and which failed (if any).
3. If any checks failed, explain what is broken and suggest minimal fixes.
4. If all checks passed, confirm the dotfiles are healthy.

Do not modify any files during this audit — read-only only.
