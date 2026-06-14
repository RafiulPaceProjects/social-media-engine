# Onboarding — New Agent / Developer

**Welcome to the Haider Content Engine project.**

This document gets you from zero to productive in 15 minutes.

---

## Step 1: Understand the Project (5 min)

Read these in order:
1. [[00 - Vault OS]] — What we're building and why
2. [[System Design]] — Architecture overview
3. [[Agent Team]] — Who does what

---

## Step 2: Know Your Role (5 min)

Find your agent spec in `_agents/`:
- [[Infrastructure Agent]] — Platform setup
- [[Research Agent]] — Workflow 1 (daily research)
- [[Content Agent]] — Workflow 2 (content generation)
- [[Telegram Agent]] — Workflow 3 (user interface)
- [[Visual Agent]] — Canva MCP integration
- [[PM Agent]] — Coordination and QA

Read your agent spec fully. It has: Goals, Prerequisites, Tasks, Acceptance Criteria.

---

## Step 3: Understand the Rules (5 min)

### The Vault Is Truth
- Every design decision lives here. If it's not in the vault, it doesn't exist.
- If you make a decision, write it in [[Decisions Log]].
- If you finish work, log it in [[Session Log]].

### Prompts Are Sacred
- All LLM prompts live in [[Prompt Library]].
- Never hardcode a prompt in n8n without updating the library.
- If a prompt changes, update the library FIRST.

### Handoffs Go Through Airtable
- You don't talk directly to other agents. You read and write Airtable.
- Research Agent writes `trending_topics` → Content Agent reads `trending_topics`.
- Telegram Agent writes `content.generate_now` → Content Agent's workflow picks it up.

### Error on the Side of Documentation
- If you're not sure whether to document something, document it.
- A future agent will thank you.

---

## Step 4: Start Building

Your agent spec has numbered tasks (T1, T2, T3...). Follow them in order.

Before starting each task:
1. Check prerequisites are met
2. Read any referenced vault docs

After completing each task:
1. Verify acceptance criteria
2. Move to next task

---

## Quick Reference

### Key Files
| Doc | Purpose |
|---|---|
| `00 - Vault OS.md` | Project bible |
| `_architecture/System Design.md` | How everything connects |
| `_architecture/Data Model.md` | Airtable schema |
| `_architecture/Prompt Library.md` | All LLM prompts |
| `_build/Build Plan.md` | Phase-by-phase plan |
| `_build/Session Log.md` | What's been done |
| `_build/Decisions Log.md` | Design decisions |
| `_maps/Architecture Map.md` | Visual diagrams |
| `_maps/Agent Map.md` | Agent responsibilities |
| `_sources/RSS Feeds.md` | Research sources |
| `_sources/Consultant Sites.md` | Scraping targets |
| `_settings/CRM Connections.md` | API keys and endpoints |
| `_qa/Test Cases.md` | Test scenarios |

### Key Tools
| Tool | URL | Credential |
|---|---|---|
| n8n | {n8n_url}:5678 | Admin account |
| Airtable | airtable.com | PAT in env |
| OpenRouter | openrouter.ai | API key in env |
| Telegram | t.me/{bot_name} | Bot token in env |
| Canva MCP | canva.dev/docs/mcp | OAuth |

### Environment Variables
```
OPENROUTER_API_KEY=sk-or-v1-...
AIRTABLE_API_KEY=pat...
AIRTABLE_BASE_ID=app...
TELEGRAM_BOT_TOKEN=123456:ABCdef...
```

---

## FAQ

**Q: I'm blocked on another agent's output. What do I do?**
A: Check the Session Log — has that agent finished? If yes and their output isn't in Airtable, flag to PM Agent. If no, work on tasks that don't depend on them.

**Q: I found a bug in another agent's workflow.**
A: Don't fix it yourself. Log it in `_qa/Test Cases.md` with steps to reproduce. PM Agent will reassign.

**Q: The prompt library has a prompt I need to change.**
A: Edit [[Prompt Library]] first. Then update the n8n HTTP Request node body. Log the change in Session Log.

**Q: I need to add a new RSS source.**
A: Edit Airtable `settings` → `research.sources.rss` → add URL. Then open [[RSS Feeds]] and add it there too. Done. Next WF1 run picks it up.

**Q: The vault seems out of date.**
A: Update it. The vault is everyone's responsibility.
