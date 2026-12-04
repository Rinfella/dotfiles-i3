---
description: Safely restore OmniRoute SQLite configuration from a chosen backup.
agent: devops
---

List candidate SQLite backups and explain that restoration stops the service and preserves the current database as a rollback copy. Never run the restore unless the user explicitly supplies the backup path and confirms. The command is `~/.omniroute/omniroute-restore-config.sh --from BACKUP.sqlite --yes`.
