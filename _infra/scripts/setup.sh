#!/bin/bash
# ─────────────────────────────────────────────────────
# Haider Content Engine — Setup Script
# ─────────────────────────────────────────────────────
# Usage: ./setup.sh
# Sets up the project from scratch:
#   1. Checks prerequisites
#   2. Creates .env from template
#   3. Starts Docker services
#   4. Runs health check
# ─────────────────────────────────────────────────────

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Haider Content Engine — Setup"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Check prerequisites
echo "Checking prerequisites..."

command -v docker > /dev/null 2>&1 || { echo "❌ Docker is required but not installed."; exit 1; }
command -v git > /dev/null 2>&1 || { echo "❌ Git is required but not installed."; exit 1; }

echo -e "${GREEN}✓${NC} Docker found: $(docker --version)"
echo -e "${GREEN}✓${NC} Git found: $(git --version)"
echo ""

# Create .env if it doesn't exist
if [ ! -f "$(dirname "$0")/../.env" ]; then
  if [ -f "$(dirname "$0")/../.env.example" ]; then
    echo "Creating .env from .env.example..."
    cp "$(dirname "$0")/../.env.example" "$(dirname "$0")/../.env"
    echo -e "${YELLOW}⚠${NC} .env created. Edit it with your API keys:"
    echo "   vim $(dirname "$0")/../.env"
    echo ""
    echo "Then re-run this script."
    exit 0
  fi
fi

# Start Docker services
echo "Starting services..."
cd "$(dirname "$0")/../"
docker compose up -d

echo ""
echo "Waiting for n8n to be ready..."
sleep 5

# Run health check
echo ""
"$(dirname "$0")/health-check.sh"

echo ""
echo -e "${GREEN}Setup complete!${NC}"
echo ""
echo "Next steps:"
echo "  1. Open http://localhost:5678"
echo "  2. Create admin account in n8n"
echo "  3. Import credentials (OpenRouter, Airtable, Telegram)"
echo "  4. Import workflows from _workflows/"
echo "  5. Run: ./scripts/health-check.sh"
