# Social Media Engine — Vault Operating System

This vault is the **source of truth** for the Haider Insurance Content Engine project.
Every agent reads from here first. Every decision lives here.

---

## Vault Map

```
Social Media Engine/
├── 00 - Vault OS.md            ← You are here
├── 01 - Onboarding.md          ← New agent/developer onboarding
│
├── _agents/                    ← Team specifications (6 agents)
│   ├── 00 - Agent Team.md      ← Full roster + interaction map
│   ├── Infrastructure Agent.md ← Platform setup (n8n, Airtable)
│   ├── Research Agent.md       ← Workflow 1: Daily research
│   ├── Content Agent.md        ← Workflow 2: Content generation
│   ├── Telegram Agent.md       ← Workflow 3: User interface
│   ├── Visual Agent.md         ← Canva MCP integration
│   └── PM Agent.md             ← Coordination + QA
│
├── _architecture/              ← Technical foundation
│   ├── System Design.md        ← Full architecture (n8n + Canva MCP)
│   ├── Data Model.md           ← Airtable schema (5 tables)
│   └── Prompt Library.md       ← All 6 LLM prompts
│
├── _maps/                      ← Visual references
│   ├── Architecture Map.md     ← Data flow diagrams
│   └── Agent Map.md            ← Agent boundaries + communication
│
├── _build/                     ← Execution tracking
│   ├── Build Plan.md           ← Phase-by-phase plan
│   ├── Needs-Goals-Tasks n8n Plan.md  ← Current build plan
│   ├── Session Log.md          ← What's been done
│   └── Decisions Log.md        ← Architectural choices
│
├── _sources/                   ← Research inputs
│   ├── RSS Feeds.md            ← 8 insurance news feeds
│   └── Consultant Sites.md     ← 9 consultant scraping targets
│
├── _settings/                  ← Live configuration
│   └── CRM Connections.md      ← API keys, endpoints, credentials
│
├── _workflows/                 ← n8n workflow exports (git-tracked)
│   └── README.md               ← Import/export instructions
│
└── _qa/                        ← Quality assurance
    └── Test Cases.md           ← 20+ test scenarios
```

---

## Hermes Skills

These skills teach any Hermes agent how to work on this project following best practices:

| Skill | Phase | Purpose |
|---|---|---|
| `haider-engine` | All | Umbrella — load this first |
| `haider-engine-plan` | Plan | How to plan features, assess impact, write plans |
| `haider-engine-implement` | Build | How to build n8n workflows, OpenRouter calls, Airtable patterns |
| `haider-engine-review` | Review | Code review with git-appraise, review checklists |
| `haider-engine-test` | Test | Workflow tests, integration tests, content quality tests |
| `haider-engine-deploy` | Deploy | Merge to main, activate workflows, health checks, rollback |

**To load a skill:** `skill_view(name='haider-engine-plan')`

---

## Project Quick Reference

| Field | Value |
|---|---|
| **Project** | Haider Insurance Content Engine |
| **Stack** | n8n + Airtable + OpenRouter + Telegram + Canva MCP |
| **Team** | 5 specialist agents + 1 PM agent |
| **Skills** | 6 Hermes skills covering full SDLC |
| **Status** | 🟡 Architecture complete. Awaiting API keys → Build phase. |

---

## Key Rules for All Agents

1. **Read before acting.** Start every task by reading this doc + your agent spec.
2. **Vault is truth.** Document everything here.
3. **Load the skill.** Before each phase, `skill_view` the relevant skill.
4. **Prompts are sacred.** All LLM prompts live in [[Prompt Library]].
5. **Handoffs go through Airtable.** No direct agent-to-agent dependencies.
6. **Review with git-appraise.** Every change reviewed before merge.
7. **Test before deploy.** All gates must pass before production.
