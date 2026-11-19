---
description: Clean workspace, audit untracked scratch files, and auto-format modified files.
agent: coder
---

# Workspace Cleanup & Formatting

Perform a clean workspace check on the current repository:

1. **Git Status Audit**:
   - Run git status -s to inspect modified, staged, and untracked files.
   - Identify scratch files, temporary test logs, or build artifacts that should be added to .gitignore.
2. **Code Formatting**:
   - For Python files: Run /usr/bin/black -q <files>.
   - For PHP files: Run vendor/bin/php-cs-fixer fix <files>.
3. **Atomic Verification**:
   - Ensure working tree is clean, properly formatted, and ready for an atomic commit.
4. Output the result of git status and a brief summary of formatters applied.
