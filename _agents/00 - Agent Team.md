# Agent Team — Haider Content Engine

**Team Size:** 5 agents + 1 PM
**Methodology:** Each agent owns one workflow or system component. Agents communicate through Airtable and the vault. No agent works on another agent's domain without documentation.

---

## Team Roster

| # | Agent Name | Role | Domain | Tools Needed |
|---|---|---|---|---|
| 1 | **Infrastructure Agent** | Platform setup | n8n, Docker, Airtable base, credentials | Terminal, Browser, Airtable API |
| 2 | **Research Agent** | Workflow 1: Research pipeline | RSS feeds, web scraping, LLM trend analysis, Airtable writes | Terminal, HTTP Request, Airtable API, OpenRouter |
| 3 | **Content Agent** | Workflow 2: Content generation | LLM article writing, social post generation, Airtable reads/writes | HTTP Request, OpenRouter, Airtable API |
| 4 | **Telegram Agent** | Workflow 3: Telegram bot | Command handling, Airtable reads/writes, user interaction | Telegram API, Airtable API |
| 5 | **Visual Agent** | Canva MCP integration | Design generation, brand templating, image export | Canva MCP, Hermes tools |
| 6 | **PM Agent** | Coordination & QA | Vault management, progress tracking, testing, handoffs | All above (read-only) + file tools |

---

## Agent Interaction Map

```
PM AGENT ────────────────────────────────────────────────
  │  Assigns tasks, reviews output, updates vault
  │
  ├──► INFRASTRUCTURE AGENT
  │     Sets up n8n, Airtable, credentials
  │     Output: Running n8n instance, Airtable base
  │     Hands off to: Research Agent, Telegram Agent
  │
  ├──► RESEARCH AGENT
  │     Builds Workflow 1
  │     Output: Daily trending topics in Airtable
  │     Hands off to: Content Agent (via Airtable)
  │
  ├──► CONTENT AGENT
  │     Builds Workflow 2
  │     Output: Article + social post drafts with Canva designs
  │     Calls: Visual Agent (for Canva designs)
  │     Hands off to: Telegram Agent (via Airtable)
  │
  ├──► TELEGRAM AGENT
  │     Builds Workflow 3
  │     Output: Working Telegram bot with all commands
  │     Integrates with: All other agents (triggers Content, reads Research)
  │
  └──► VISUAL AGENT
        Configures Canva MCP + Hermes
        Output: Canva designs for social posts
        Called by: Content Agent (via webhook)
```

---

## Communication Protocol

1. **Inter-agent handoffs go through Airtable.** Agent A writes a record. Agent B reads it.
2. **Status updates go in the vault.** Every agent updates `_build/Session Log.md` after their session.
3. **Decisions go in `_build/Decisions Log.md`.** Any design choice an agent makes.
4. **Blockers go in Airtable `activity_log`.** Flag with `Status: Blocked` and tag the PM Agent.
5. **Prompts are sacred.** Only edit `_architecture/Prompt Library.md`. Never hardcode prompts in n8n without updating the vault.

---

## Agent Specifications
See individual agent docs:
- [[Infrastructure Agent]]
- [[Research Agent]]
- [[Content Agent]]
- [[Telegram Agent]]
- [[Visual Agent]]
- [[PM Agent]]
