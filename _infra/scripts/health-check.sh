#!/bin/bash
# ─────────────────────────────────────────────────────
# Haider Content Engine — Health Check
# ─────────────────────────────────────────────────────
# Usage: ./health-check.sh
# Checks all services and reports status.
# ─────────────────────────────────────────────────────

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Haider Content Engine — Health Check"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Load .env if it exists
if [ -f "$(dirname "$0")/../.env" ]; then
  source "$(dirname "$0")/../.env"
fi

# ═══════════════════════════════════════════
# 1. Docker
# ═══════════════════════════════════════════
echo -n "  Docker ................ "
if docker info > /dev/null 2>&1; then
  echo -e "${GREEN}✓ Running${NC}"
else
  echo -e "${RED}✗ Not running${NC}"
  exit 1
fi

# ═══════════════════════════════════════════
# 2. n8n
# ═══════════════════════════════════════════
echo -n "  n8n ................... "
N8N_URL="${WEBHOOK_URL:-http://localhost:5678}"
if curl -s -o /dev/null -w "%{http_code}" "$N8N_URL/healthz" | grep -q "200"; then
  echo -e "${GREEN}✓ Healthy${NC} ($N8N_URL)"
else
  echo -e "${YELLOW}⚠ Not reachable${NC} (check if Docker container is running)"
fi

# ═══════════════════════════════════════════
# 3. Airtable
# ═══════════════════════════════════════════
echo -n "  Airtable .............. "
if [ -z "$AIRTABLE_API_KEY" ]; then
  echo -e "${YELLOW}⚠ API key not set${NC}"
else
  HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" \
    "https://api.airtable.com/v0/meta/bases" \
    -H "Authorization: Bearer $AIRTABLE_API_KEY")
  if [ "$HTTP_CODE" = "200" ]; then
    echo -e "${GREEN}✓ Connected${NC}"
  else
    echo -e "${RED}✗ HTTP $HTTP_CODE${NC}"
  fi
fi

# ═══════════════════════════════════════════
# 4. OpenRouter
# ═══════════════════════════════════════════
echo -n "  OpenRouter ............ "
if [ -z "$OPENROUTER_API_KEY" ]; then
  echo -e "${YELLOW}⚠ API key not set${NC}"
else
  HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" \
    "https://openrouter.ai/api/v1/models" \
    -H "Authorization: Bearer $OPENROUTER_API_KEY")
  if [ "$HTTP_CODE" = "200" ]; then
    echo -e "${GREEN}✓ Connected${NC}"
  else
    echo -e "${RED}✗ HTTP $HTTP_CODE${NC}"
  fi
fi

# ═══════════════════════════════════════════
# 5. Telegram Bot
# ═══════════════════════════════════════════
echo -n "  Telegram Bot .......... "
if [ -z "$TELEGRAM_BOT_TOKEN" ]; then
  echo -e "${YELLOW}⚠ Token not set${NC}"
else
  HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" \
    "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/getMe")
  if [ "$HTTP_CODE" = "200" ]; then
    BOT_NAME=$(curl -s "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/getMe" | python3 -c "import sys,json; print(json.load(sys.stdin)['result']['username'])" 2>/dev/null || echo "unknown")
    echo -e "${GREEN}✓ @$BOT_NAME${NC}"
  else
    echo -e "${RED}✗ HTTP $HTTP_CODE${NC}"
  fi
fi

# ═══════════════════════════════════════════
# 6. Canva MCP
# ═══════════════════════════════════════════
echo -n "  Canva MCP ............. "
echo -e "${YELLOW}⚠ Check manually${NC} (canva.dev/docs/mcp)"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Health check complete."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
