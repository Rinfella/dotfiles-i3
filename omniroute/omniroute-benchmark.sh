#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
RUN=0
COMBO=""
case "${1:-}" in
  --run) RUN=1; COMBO="${2:-}" ;;
  "") ;;
  *) echo "usage: $0 [--run [combo-name]]" >&2; exit 2 ;;
esac
if (( ! RUN )); then
  echo 'Dry benchmark only. Use --run to send one tiny prompt per selected combo.'
  echo 'This consumes provider quota and is never run by the systemd timer.'
  exit 0
fi
command -v curl >/dev/null || { echo 'ERROR: curl is required' >&2; exit 1; }
command -v jq >/dev/null || { echo 'ERROR: jq is required' >&2; exit 1; }
set -a
[[ -r "$ROOT/.env" ]] && . "$ROOT/.env"
[[ -r "$HOME/.config/ai/env" ]] && . "$HOME/.config/ai/env"
set +a
[[ -n "${OMNIROUTE_API_KEY:-}" ]] || { echo 'ERROR: OMNIROUTE_API_KEY is not configured' >&2; exit 1; }
if [[ -z "$COMBO" ]]; then
  combos=(combo-code-heavy combo-reason-architect combo-fast-chat)
else
  combos=("$COMBO")
fi
for combo in "${combos[@]}"; do
  body="$(jq -nc --arg model "$combo" '{model:$model,messages:[{role:"user",content:"Reply with OK only."}],max_tokens:5,temperature:0}')"
  start="$(date +%s%3N)"
  response="$(curl -fsS --max-time 90 -H "Authorization: Bearer $OMNIROUTE_API_KEY" -H 'Content-Type: application/json' -d "$body" "${OMNIROUTE_BASE_URL:-http://127.0.0.1:20128}/v1/chat/completions")"
  end="$(date +%s%3N)"
  jq -nc --arg combo "$combo" --argjson elapsed "$((end-start))" --argjson response "$response" '{combo:$combo,elapsed_ms:$elapsed,model:($response.model//null),ok:($response.choices|type=="array"),error:($response.error.message//null)}'
done
