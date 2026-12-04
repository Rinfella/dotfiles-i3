#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DB="$ROOT/storage.sqlite"
OPENCODE_CONFIG="${OPENCODE_CONFIG:-$HOME/.config/opencode/opencode.json}"
OMNIROUTE_URL="${OMNIROUTE_BASE_URL:-http://127.0.0.1:20128}"
JSON=0

case "${1:-}" in
  --json) JSON=1 ;;
  "") ;;
  *) echo "usage: $0 [--json]" >&2; exit 2 ;;
esac

die() { echo "ERROR: $*" >&2; exit 1; }
[[ -r "$DB" ]] || die "missing database: $DB"
command -v sqlite3 >/dev/null || die "sqlite3 is required"
command -v jq >/dev/null || die "jq is required"

if [[ -r "$ROOT/.env" ]]; then
  set -a
  # ponytail: .env is the existing OmniRoute credential source; never print it.
  . "$ROOT/.env"
  set +a
fi

if [[ -r "$HOME/.config/ai/env" ]]; then
  set -a
  # Shared dotfile secret source; never print or persist these values here.
  . "$HOME/.config/ai/env"
  set +a
fi

# Prefer the caller's key, then use an active local OmniRoute key for unattended
# audits. The value is only held in-process and is never included in output.
if [[ -z "${OMNIROUTE_API_KEY:-}" ]]; then
  OMNIROUTE_API_KEY="$(sqlite3 "$DB" "SELECT key FROM api_keys WHERE is_active=1 AND revoked_at IS NULL ORDER BY created_at LIMIT 1;" 2>/dev/null || true)"
fi

integrity="$(sqlite3 "$DB" 'PRAGMA integrity_check;')"
[[ "$integrity" == ok ]] || die "SQLite integrity check failed: $integrity"

combo_count="$(sqlite3 "$DB" "SELECT count(*) FROM combos;")"
bad_combo_targets="$(sqlite3 "$DB" "SELECT count(*) FROM combos, json_each(json_extract(combos.data,'$.models')) WHERE json_type(json_each.value) <> 'object' OR json_extract(json_each.value,'$.model') IS NULL OR json_extract(json_each.value,'$.providerId') IS NULL;")"
agy_active="$(sqlite3 "$DB" "SELECT count(*) FROM provider_connections WHERE lower(provider) IN ('agy','antigravity') AND is_active=1;")"
agy_combo_targets="$(sqlite3 "$DB" "SELECT count(*) FROM combos, json_each(json_extract(combos.data,'$.models')) WHERE lower(json_extract(json_each.value,'$.providerId')) IN ('agy','antigravity');")"
unavailable="$(sqlite3 -separator $'\t' "$DB" "SELECT provider || char(9) || coalesce(name,'') || char(9) || coalesce(error_code,'') FROM provider_connections WHERE is_active=1 AND (test_status IN ('unavailable','error','failed') OR rate_limited_until IS NOT NULL AND rate_limited_until > datetime('now'));" || true)"

state_dir="$ROOT/runtime"
state_file="$state_dir/audit-unavailable.state"
mkdir -p "$state_dir"
previous_unavailable="$(cat "$state_file" 2>/dev/null || true)"
if [[ "$unavailable" != "$previous_unavailable" && "${OMNIROUTE_AUDIT_NOTIFY:-0}" == 1 ]] && command -v notify-send >/dev/null 2>&1; then
  message="${unavailable:-All previously degraded providers recovered.}"
  notify-send -u normal -a OmniRoute "Provider fallback state changed" "$(printf '%s\n' "$message" | head -5)" >/dev/null 2>&1 || true
fi
printf '%s\n' "$unavailable" > "$state_file"

api_status="not_configured"
model_count=0
if [[ -n "${OMNIROUTE_API_KEY:-}" ]]; then
  models="$(curl -fsS --max-time 8 -H "Authorization: Bearer $OMNIROUTE_API_KEY" "$OMNIROUTE_URL/v1/models" 2>/dev/null || true)"
  if [[ -n "$models" ]] && jq -e '.data | type == "array"' >/dev/null 2>&1 <<<"$models"; then
    api_status="online"
    model_count="$(jq '.data | length' <<<"$models")"
  fi
fi

opencode_status="missing"
if [[ -r "$OPENCODE_CONFIG" ]] && jq empty "$OPENCODE_CONFIG" >/dev/null 2>&1; then
  opencode_status="valid"
else
  [[ -e "$OPENCODE_CONFIG" ]] && opencode_status="invalid"
fi

if (( JSON )); then
  jq -n \
    --arg integrity "$integrity" \
    --argjson combo_count "$combo_count" \
    --argjson bad_combo_targets "$bad_combo_targets" \
    --argjson agy_active "$agy_active" \
    --argjson agy_combo_targets "$agy_combo_targets" \
    --arg api_status "$api_status" \
    --argjson model_count "$model_count" \
    --arg opencode_status "$opencode_status" \
    --arg unavailable "$unavailable" \
    '{integrity:$integrity,combo_count:$combo_count,bad_combo_targets:$bad_combo_targets,agy_active:$agy_active,agy_combo_targets:$agy_combo_targets,api_status:$api_status,model_count:$model_count,opencode_config:$opencode_status,unavailable_providers:(if $unavailable == "" then [] else ($unavailable|split("\n")|map(split("\t")|{provider:.[0],name:.[1],error_code:.[2]})) end),ok:($integrity == "ok" and $bad_combo_targets == 0 and $agy_active == 0 and $agy_combo_targets == 0 and $opencode_status == "valid")}';
else
  printf 'OmniRoute audit\n'
  printf '  SQLite:             %s\n' "$integrity"
  printf '  Combos:             %s\n' "$combo_count"
  printf '  Combo target JSON:  %s\n' "$([[ "$bad_combo_targets" == 0 ]] && echo valid || echo INVALID)"
  printf '  Active AGY targets: %s\n' "$agy_active"
  printf '  AGY combo targets:  %s\n' "$agy_combo_targets"
  printf '  API catalog:        %s (%s models)\n' "$api_status" "$model_count"
  printf '  OpenCode config:    %s\n' "$opencode_status"
  if [[ -n "$unavailable" ]]; then
    printf '  Unavailable/cooling providers:\n%s\n' "$unavailable"
  else
    printf '  Unavailable/cooling providers: none\n'
  fi
fi

[[ "$bad_combo_targets" == 0 && "$agy_active" == 0 && "$agy_combo_targets" == 0 && "$opencode_status" == valid ]]
