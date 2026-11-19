---
description: Inspect database tables, columns, indexes, and relations using Tabularis MCP.
agent: db
---

# Database Schema & Structure Audit

Inspect the database schema using Tabularis MCP for $ARGUMENTS (or all tables if no table specified):

1. **Schema Retrieval**:
   - Query table definitions, column types, nullability, default values, and primary keys.
2. **Indexes & Constraints**:
   - List all unique and non-unique indexes, foreign key relationships, and cascade actions.
3. **Audit & Optimization**:
   - Check for missing foreign key indexes (potential slow JOINs).
   - Check for redundant or duplicate indexes.
   - For SQLite / PostgreSQL / MySQL, verify normalization and constraints.
4. Output a clean markdown summary table with columns, types, keys, and recommended index additions if applicable.
