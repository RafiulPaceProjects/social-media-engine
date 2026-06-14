# Agent Map

Which agents/cronjobs do what, and what they need to read before acting.

---

## Agent Registry

| Name | Type | Schedule | Reads | Writes |
|---|---|---|---|---|
| **haider-research** | Cronjob 1 | Daily 6 AM ET | `_sources/RSS Feeds.md`, `_sources/Consultant Sites.md`, `_architecture/Data Model.md`, `settings` table | `trending_topics`, `activity_log` |
| **haider-content-generate** | Cronjob 2 | Poll every 5 min | `_architecture/Prompt Library.md`, `_architecture/Data Model.md`, `settings` table, `trending_topics` | `article_drafts`, `social_drafts`, `activity_log`, `settings` (clear `content.generate_now`) |
| **haider-review-loop** | Cronjob 3 | Every 30 min | `_architecture/Prompt Library.md`, `article_drafts`, `social_drafts` | `article_drafts` (update), `social_drafts` (update), `activity_log` |
| **haider-telegram-bot** | Python process | Always on | `_architecture/Data Model.md`, `_settings/CRM Connections.md`, Airtable | Airtable, `settings` (set `content.generate_now`) |

---

## Agent Pre-Flight Checklist

Before any agent starts working on this project, it MUST:

1. Read `00 - Vault OS.md` (project overview)
2. Read `_architecture/System Design.md` (how everything connects)
3. Read `_architecture/Data Model.md` (the Airtable schema)
4. Read `_build/Build Plan.md` (current status)
5. Read the specific doc for its task:
   - Research agent → `_sources/RSS Feeds.md` + `_sources/Consultant Sites.md`
   - Content agent → `_architecture/Prompt Library.md`
   - Bot agent → `_settings/CRM Connections.md`
   - Review agent → `_architecture/Prompt Library.md`

---

## Inter-Agent Communication

Agents don't talk directly. They communicate through Airtable:

```
Research Agent                      Content Agent
      │                                    │
      ▼                                    ▼
  trending_topics  ────── Topic ID ──►  article_drafts
  (writes)                              social_drafts
                                        (reads + writes)
                                              │
                                              ▼
                                    Review Agent (reads status)
                                              │
                                              ▼
                                    activity_log (all write)
```

---

## Memory & Learning

- **Source performance:** If user repeatedly rejects content from a source, agent should log to activity_log. Future: downweight that source.
- **Tone preferences:** If user consistently edits to make content shorter/more punchy, log the preference.
- **Approval patterns:** Track which article templates and social formats get approved fastest.
- **All learning stored in:** `activity_log` + can be reflected in `settings` table.

---

## Agent Boundaries

| Agent | Can do | Cannot do |
|---|---|---|
| Research | Fetch RSS, scrape sitemaps, call LLM for analysis, write to Airtable | Generate content, publish to social media, reply to user |
| Content Gen | Read Airtable, call LLM for writing, write drafts to Airtable | Fetch new sources, approve content, interact with user directly |
| Review Loop | Read Airtable, call LLM for regenerating edits, update status | Create new content from scratch, add new sources |
| Telegram Bot | Read/write Airtable, send Telegram messages, receive commands | Call LLM, scrape web, generate content, make decisions |
