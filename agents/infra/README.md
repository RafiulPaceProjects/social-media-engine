# Infrastructure Agent — Workspace

**Agent:** Infrastructure Agent
**Spec:** `/Users/rafiul/Documents/Social Media Engine/Social Media/_agents/Infrastructure Agent.md`
**Skills:** `skill_view("haider-engine")` → `skill_view("haider-engine-implement")`

---

## Your Job

Set up the platform so all other agents can work:
1. Deploy n8n via Docker
2. Create Airtable base with schema
3. Configure all credentials
4. Seed settings table
5. Verify everything works

## Your Workspace

```
agents/infra/
├── README.md           ← You are here
├── notes.md            ← Your working notes during setup
└── output/             ← Files you produce
    └── setup-report.md ← Final report after completion
```

## Prerequisites

| Need | Where | Status |
|---|---|---|
| Docker | Check: `docker --version` | ⬜ |
| Airtable API key | `~/.hermes/.env` → `AIRTABLE_API_KEY` | ⬜ |
| OpenRouter API key | User provides | ⬜ |
| Telegram Bot Token | User provides | ⬜ |

## What You Produce

1. **docker-compose.yml** at `/Users/rafiul/Documents/HaiderContentEngine/docker-compose.yml`
2. **.env** at `/Users/rafiul/Documents/HaiderContentEngine/.env`
3. **Airtable base** named "Haider Content Engine" with 5 tables
4. **Credentials** configured in n8n
5. **Settings** seeded in Airtable
6. **setup-report.md** documenting what you did

## Handoff

When done, the Research Agent and Telegram Agent can start.
Verify: `curl localhost:5678/healthz` returns 200.
