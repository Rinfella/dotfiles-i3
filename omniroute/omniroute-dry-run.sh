#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DB="$ROOT/storage.sqlite"
cd "$ROOT"
command -v omniroute >/dev/null || { echo 'ERROR: omniroute is required' >&2; exit 1; }
command -v sqlite3 >/dev/null || { echo 'ERROR: sqlite3 is required' >&2; exit 1; }
failed=0
while IFS= read -r combo; do
  [[ -n "$combo" ]] || continue
  printf '\n--- %s ---\n' "$combo"
  if ! omniroute simulate --combo "$combo" --model auto 'dry-run fallback inspection' 2>&1; then
    failed=1
  fi
done < <(sqlite3 -noheader "$DB" 'SELECT name FROM combos ORDER BY sort_order;')
exit "$failed"
