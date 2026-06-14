# Welcome to the Haider Content Engine

**One repo. Everything you need to build, run, and document this project.**

📖 [[00 - Vault OS]] — Project bible
🚀 [[01 - Onboarding]] — New agent/dev quick start

---

## What's Here

| Directory | Purpose |
|---|---|
| `_architecture/` | System design, data model, all LLM prompts |
| `_agents/` | 6 agent specifications (Infra → Research → Content → Telegram → Visual → PM) |
| `_build/` | Build plans, session logs, decisions |
| `_maps/` | Architecture diagrams, agent maps |
| `_sources/` | RSS feeds (8), consultant sites (9) |
| `_qa/` | Test cases (44+ checks) |
| `_settings/` | API keys, credentials, endpoints |
| `_workflows/` | n8n workflow exports (git-tracked) |
| `agents/` | Agent workspaces (where agents work) |
| `scripts/` | `setup.sh`, `health-check.sh` |
| `prompts/` | Runtime prompt copies |
| `.hermes/` | Hermes agent project config |

## Quick Start

```bash
cp .env.example .env          # Add API keys
docker compose up -d          # Start n8n
./scripts/health-check.sh     # Verify everything
open http://localhost:5678    # Open n8n
```

## Links

| What | Where |
|---|---|
| Architecture | [[System Design]] |
| Airtable schema | [[Data Model]] |
| LLM prompts | [[Prompt Library]] |
| Build plan | [[Needs-Goals-Tasks n8n Plan]] |
| Agent team | [[00 - Agent Team]] |
| Research sources | [[RSS Feeds]], [[Consultant Sites]] |
| Test cases | [[Test Cases]] |

---

**Repo:** `https://github.com/RafiulPaceProjects/social-media-engine`
**Status:** 🟡 Architecture complete. Awaiting API keys.
