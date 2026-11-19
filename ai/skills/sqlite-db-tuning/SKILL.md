---
name: sqlite-db-tuning
description: Deep SQLite performance tuning, PRAGMA configurations, WAL checkpoint management, query plan optimization, and safe database compaction.
---

# SQLite Performance & Database Tuning

Specialized guidance for inspecting, optimizing, and maintaining SQLite databases with zero downtime and minimal lock contention.

## 1. Non-Destructive Maintenance & Compaction

Always run non-destructive operations during active daemon/app usage:

```bash
# 1. Non-blocking passive checkpoint (merges available WAL frames)
sqlite3 /path/to/db.sqlite "PRAGMA wal_checkpoint(PASSIVE);"

# 2. Complete WAL truncation (resets WAL file to 0 bytes)
sqlite3 /path/to/db.sqlite "PRAGMA wal_checkpoint(TRUNCATE);"

# 3. Optimize query planner statistics (fast, recommended before defrag)
sqlite3 /path/to/db.sqlite "PRAGMA optimize;"

# 4. Safe Online Vacuum (requires 2x disk headroom)
sqlite3 /path/to/db.sqlite "PRAGMA wal_checkpoint(TRUNCATE); VACUUM; PRAGMA optimize;"
```

## 2. Recommended Production PRAGMAs

When configuring SQLite connections in applications or daemons:

| PRAGMA | Recommended Value | Purpose |
| :--- | :--- | :--- |
| `journal_mode` | `WAL` | Enables concurrent readers alongside a single writer. |
| `synchronous` | `NORMAL` | Drastically reduces fsync latency while remaining crash-safe in WAL mode. |
| `cache_size` | `-16000` (16MB) | Sane memory cache preventing excessive disk I/O without hogging RAM. |
| `temp_store` | `MEMORY` | Keeps temporary tables and indices in RAM. |
| `mmap_size` | `268435456` (256MB)| Enables memory-mapped I/O for lightning-fast reads. |
| `busy_timeout` | `5000` (5s) | Prevents immediate `SQLITE_BUSY` crashes under brief lock contention. |

## 3. Query Plan & Index Inspection

When investigating slow queries:
1. Prepend `EXPLAIN QUERY PLAN` to the target SQL statement.
2. Watch out for `SCAN TABLE` (full table scans on large tables).
3. Ensure filter columns have covering indexes:
   ```sql
   CREATE INDEX IF NOT EXISTS idx_users_email_status ON users(email, status);
   ```
4. Use Tabularis MCP (`/usr/bin/tabularis --mcp`) to visually inspect schema definitions, table sizes, and foreign keys.
