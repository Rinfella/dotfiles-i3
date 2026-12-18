#!/usr/bin/env bash
# Verify OpenCode model IDs, OmniRoute combo targets, and provider coverage
# against the live OmniRoute /v1/models catalog.
set -euo pipefail

DB="${OMNIROUTE_DB:-$HOME/.omniroute/storage.sqlite}"
CFG="${OPENCODE_CONFIG:-$HOME/.config/opencode/opencode.json}"
URL="${OMNIROUTE_BASE_URL:-http://127.0.0.1:20128}"
TMP="$(mktemp /tmp/opencode/omniroute-models.XXXXXX)"
trap 'rm -f "$TMP"' EXIT

if [[ -r "$HOME/.config/ai/env" ]]; then
	set -a
	# shellcheck disable=SC1091
	. "$HOME/.config/ai/env"
	set +a
fi
[[ -n "${OMNIROUTE_API_KEY:-}" ]] || {
	echo 'ERROR: OMNIROUTE_API_KEY is not set' >&2; exit 1
}

curl -fsS --max-time 10 -H "Authorization: Bearer ${OMNIROUTE_API_KEY}" "$URL/v1/models" >"$TMP"

python3 - "$DB" "$CFG" "$TMP" <<'PY'
import json, sqlite3, sys

db_path, cfg_path, models_path = sys.argv[1:4]
catalog = {m['id'] for m in json.load(open(models_path)).get('data', [])}
cfg = json.load(open(cfg_path))
oci = cfg.get('provider', {}).get('omniroute', {}).get('models', {})
db = sqlite3.connect(db_path)
combos = [(name, json.loads(data)) for name, data in db.execute('SELECT name,data FROM combos ORDER BY sort_order')]
active = {p for (p,) in db.execute('SELECT provider FROM provider_connections WHERE is_active=1')}
disabled = {p for (p,) in db.execute('SELECT provider FROM provider_connections WHERE is_active=0')}
db.close()

errors = []
bad_prefix = ('kiro/', 'ollama-cloud/', 'bedrock/')
for key in list(oci) + [m.get('model', '') for _, d in combos for m in d.get('models', [])]:
    if key.startswith(bad_prefix):
        errors.append(f'stale model: {key}')

for key in oci:
    if key not in catalog:
        errors.append(f'OpenCode model missing in OmniRoute catalog: {key}')

for name, d in combos:
    for m in d.get('models', []):
        pid, model = m.get('providerId'), m.get('model')
        if model not in catalog:
            errors.append(f'{name}: model missing in catalog: {model}')
        if pid in disabled:
            errors.append(f'{name}: disabled provider in chain: {pid}')

utility = {'context7', 'firecrawl', 'anysearch-search'}
chat_providers = active - utility
covered = {m.get('providerId') for _, d in combos for m in d.get('models', [])}
for p in sorted(chat_providers - covered):
    errors.append(f'active chat provider not in any combo: {p}')

if errors:
    print('Model config verification FAILED:')
    for e in errors:
        print(f'  - {e}')
    raise SystemExit(1)
print(f'Model config OK: {len(oci)} OpenCode models, {len(combos)} combos, {len(chat_providers)} chat providers covered')
PY
