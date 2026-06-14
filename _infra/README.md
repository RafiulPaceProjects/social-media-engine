# Infrastructure Configuration

This directory contains all infrastructure-as-code for the Haider Content Engine.
Docker, environment configs, deployment scripts.

## Contents

```
_infra/
├── README.md              ← You are here
├── docker-compose.yml     ← n8n + supporting services
├── .env.example           ← Environment template (no secrets)
├── bot/                   ← Telegram bot (if not using n8n Telegram node)
│   └── (future)
├── scripts/               ← Utility scripts
│   ├── health-check.sh
│   └── setup.sh
└── n8n-backups/           ← n8n workflow backups
    └── (exported JSON files)
```

## Quick Start

```bash
# 1. Copy environment template
cp .env.example .env
# Fill in your API keys in .env

# 2. Start services
docker compose up -d

# 3. Access n8n
open http://localhost:5678

# 4. Check health
./scripts/health-check.sh
```
