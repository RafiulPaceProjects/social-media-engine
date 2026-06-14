#!/bin/bash
# Haider Content Engine — Setup
# Usage: ./scripts/setup.sh

set -e
GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
D="$(dirname "$0")/.."

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Haider Content Engine — Setup"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

[ ! -f "$D/.env" ] && cp "$D/.env.example" "$D/.env" && echo -e "${YELLOW}Created .env — edit with your API keys${NC}" && exit 0

command -v docker >/dev/null 2>&1 || { echo "❌ Docker required"; exit 1; }

cd "$D"
docker compose up -d
sleep 5
"$D/scripts/health-check.sh"
echo -e "\n${GREEN}Done. Open http://localhost:5678${NC}"
