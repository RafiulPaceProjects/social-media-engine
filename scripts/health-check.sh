#!/bin/bash
# Haider Content Engine — Health Check
set -e
G='\033[0;32m'; Y='\033[1;33m'; R='\033[0;31m'; N='\033[0m'
D="$(dirname "$0")/.."
[ -f "$D/.env" ] && source "$D/.env"

check() { echo -n "  $1 "; shift; "$@" 2>/dev/null && echo -e "${G}✓${N}" || echo -e "${R}✗${N}"; }

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Health Check"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
check "Docker     " docker info
check "n8n        " curl -sf "${WEBHOOK_URL:-http://localhost:5678}/healthz"
check "Airtable   " curl -sf -o /dev/null -w "%{http_code}" "https://api.airtable.com/v0/meta/bases" -H "Authorization: Bearer ${AIRTABLE_API_KEY:-x}" | grep -q 200
check "OpenRouter " curl -sf -o /dev/null -w "%{http_code}" "https://openrouter.ai/api/v1/models" -H "Authorization: Bearer ${OPENROUTER_API_KEY:-x}" | grep -q 200
[ -n "$TELEGRAM_BOT_TOKEN" ] && check "Telegram   " curl -sf "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/getMe" | python3 -c "import sys,json;print('@'+json.load(sys.stdin)['result']['username'])" 2>/dev/null
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Complete."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
