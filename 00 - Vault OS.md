# Social Media Engine — Vault Operating System

**Git:** `git init` ✓ — Initial commit: 30 files, 4,150 lines
**Skills:** 6 Hermes skills (`~/.hermes/skills/haider-content-engine/`)

This vault is the **source of truth** for the Haider Insurance Content Engine project.
Every agent reads from here first. Every decision lives here.

---

## Vault Map

```
Social Media Engine/                    ← Git repo (git init ✓)
├── .gitignore                          ← Git ignore rules
│
├── 00 - Vault OS.md                    ← You are here
├── 01 - Onboarding.md                  ← New agent/developer onboarding
│
├── _agents/                            ← Team specifications (6 agents)
│   ├── 00 - Agent Team.md
│   ├── Infrastructure Agent.md
│   ├── Research Agent.md
│   ├── Content Agent.md
│   ├── Telegram Agent.md
│   ├── Visual Agent.md
│   └── PM Agent.md
│
├── _architecture/                      ← Technical foundation
│   ├── System Design.md
│   ├── Data Model.md
│   └── Prompt Library.md
│
├── _infra/                             ← Infrastructure-as-code
│   ├── README.md
│   ├── docker-compose.yml              ← n8n + services
│   ├── .env.example                    ← Environment template
│   └── scripts/
│       ├── setup.sh                    ← One-command setup
│       └── health-check.sh             ← Service health verification
│
├── _maps/                              ← Visual references
│   ├── Architecture Map.md
│   └── Agent Map.md
│
├── _build/                             ← Execution tracking
│   ├── Build Plan.md
│   ├── Needs-Goals-Tasks n8n Plan.md
│   ├── Session Log.md
│   └── Decisions Log.md
│
├── _sources/                           ← Research inputs
│   ├── RSS Feeds.md (8 feeds)
│   └── Consultant Sites.md (9 sites)
│
├── _settings/                          ← Live configuration
│   └── CRM Connections.md
│
├── _workflows/                         ← n8n exports (git-tracked)
│   └── README.md
│
└── _qa/                                ← Quality assurance
    └── Test Cases.md
```

---

## Quick Start

```bash
# 1. Navigate to project
cd "/Users/rafiul/Documents/Social Media Engine"

# 2. Set up environment
cp _infra/.env.example .env
# Edit .env with your API keys

# 3. Start services
cd _infra && docker compose up -d

# 4. Health check
./_infra/scripts/health-check.sh

# 5. Open n8n
open http://localhost:5678
```

---

## Hermes Skills

| Skill | Phase | Command |
|---|---|---|
| `haider-engine` | Umbrella | `skill_view("haider-engine")` |
| `haider-engine-plan` | Plan | `skill_view("haider-engine-plan")` |
| `haider-engine-implement` | Build | `skill_view("haider-engine-implement")` |
| `haider-engine-review` | Review | `skill_view("haider-engine-review")` |
| `haider-engine-test` | Test | `skill_view("haider-engine-test")` |
| `haider-engine-deploy` | Deploy | `skill_view("haider-engine-deploy")` |

---

## Git Workflow

```bash
# Branch naming
git checkout -b feature/<agent>-<description>
git checkout -b fix/<agent>-<description>

# Commit
git add -A
git commit -m "type(scope): description"

# Review (with git-appraise)
git appraise request
git appraise show
git appraise accept

# Merge
git checkout main
git merge feature/...
git push origin main
```

---

## Status: Ready to Build

```
✅ Git repo initialized (30 files, commit 780a76b)
✅ Docker compose ready (n8n + services)
✅ Health check script ready
✅ Setup script ready
✅ 6 agent specs complete
✅ 6 Hermes skills created
✅ 6 LLM prompts written
✅ 8 RSS sources + 9 consultant sites documented
✅ 46 build tasks with acceptance criteria

⬜ OpenRouter API key (user)
⬜ Telegram Bot Token (user)
⬜ Create .env with credentials
⬜ docker compose up
⬜ Build Workflow 1 (Research Agent)
⬜ Build Workflow 3 (Telegram Agent)
⬜ Build Workflow 2 (Content Agent)
⬜ Configure Canva MCP (Visual Agent)
⬜ Integration test (PM Agent)
```
