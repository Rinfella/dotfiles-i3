---
description: Apply safe dotfiles fixes based on Dotfiles Doctor audit results (ensure executables, symlinks, JSON validity).
agent: build
model: omniroute/combo-code-heavy
---

Apply safe, non-destructive dotfiles fixes based on the Dotfiles Doctor audit.

Steps:
1. First run `~/.config/doti3/dotfiles-doctor.sh` to identify issues.
2. For each FAILED check, apply a minimal safe fix:
   - Missing executable bit: `chmod +x <file>`
   - Broken symlink: recreate with correct target
   - Invalid JSON: report the file and do NOT auto-fix (require manual review)
   - Missing critical file: report and do NOT auto-create (require manual review)
3. Do NOT delete, overwrite, or modify any file contents unless explicitly correcting a permission or symlink issue.
4. After applying fixes, re-run `~/.config/doti3/dotfiles-doctor.sh` to confirm all checks pass.
5. Report what was changed and what remains unresolved.

Only apply fixes that are clearly safe (permissions, symlinks). Never auto-edit file contents.
