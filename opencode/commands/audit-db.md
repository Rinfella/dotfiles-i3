---
description: Audit database schema for missing indexes, N+1 query risks, and normalization issues.
agent: db
---

# Database Schema & Structure Audit

Audit the database schema and model definitions for $ARGUMENTS (or the entire project database schema if not specified). Reference `~/.config/opencode/skills/sqlite-db-tuning/SKILL.md` (for SQLite) or `~/.config/opencode/skills/laravel-assistant/SKILL.md` (for Eloquent/Laravel).

## Audit Workflow:
1. **Inspect Migrations & Models:**
   - Scan migration files, table definitions, and Eloquent / SQLAlchemy / Prisma models.
2. **Identify Bottlenecks & Risks:**
   - Missing indexes on foreign keys (`*_id`), polymorphism columns (`*_type`), or frequently filtered timestamps/status flags.
   - N+1 query traps in model relationships (missing eager loading hints or missing composite indexes).
   - Poorly normalized tables, redundant columns, or conflicting column types.
   - Destructive migration patterns or risky schema alter commands.
3. **Actionable Remediation:**
   - Provide safe migration code snippets to add missing indexes concurrently/without locking.
   - DO NOT modify existing historical migrations.
