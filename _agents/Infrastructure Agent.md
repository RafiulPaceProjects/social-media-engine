# Infrastructure Agent — Specification

**Role:** Platform setup. Everything runs on what you build.
**Order:** First agent to execute. All others depend on your output.

---

## Goals

1. n8n running and accessible
2. All credentials configured
3. Airtable base created with schema
4. Handoff documentation complete

---

## Prerequisites

| Need | Status |
|---|---|
| Docker installed on VPS/laptop | Check: `docker --version` |
| Airtable API key | ✅ In `~/.hermes/.env` |
| OpenRouter API key | From user |
| Telegram Bot Token | From user |

---

## Tasks

### T1: Deploy n8n

```bash
# Pull and run n8n
docker run -d \
  --name n8n \
  --restart unless-stopped \
  -p 5678:5678 \
  -v n8n_data:/home/node/.n8n \
  -e N8N_SECURE_COOKIE=false \
  n8nio/n8n
```

**Acceptance:** `curl localhost:5678` returns n8n frontend HTML. Visit in browser → see n8n signup page.

### T2: Initial n8n Setup

1. Open `http://localhost:5678` (or `http://VPS_IP:5678`)
2. Create admin user (email + password)
3. Verify dashboard loads with empty workflows
4. Set timezone to `America/New_York`

**Acceptance:** Logged into n8n. Can create a new workflow.

### T3: Configure Credentials

In n8n → Settings → Credentials → Add:

| Credential Type | Name | Value |
|---|---|---|
| **HTTP Header Auth** | OpenRouter | Header Name: `Authorization`, Value: `Bearer {OPENROUTER_KEY}` |
| **Airtable API** | Airtable PAT | API Key: `{AIRTABLE_API_KEY}` |
| **Telegram API** | Telegram Bot | Access Token: `{TELEGRAM_BOT_TOKEN}` |

**Acceptance:** Each credential is created and testable.

### T4: Create Airtable Base

Use Airtable API to create the base. Order of table creation:

```bash
# 1. Create base (manual via Airtable UI or API)
#    Name: "Haider Content Engine"

# 2. Create tables (use the schema in _architecture/Data Model.md)
#    Order: trending_topics, article_drafts, social_drafts, settings, activity_log
```

**Field creation order per table:**

`trending_topics` (10 fields):
Title (primary), Source URL, Source Name, Summary, Relevance Score, Category, Keywords, Status, Date Found, Article Preview

`article_drafts` (15 fields):
Title (primary), Topic (linked), Slug, Meta Title, Meta Description, SEO Keywords, GEO Keywords, Body, Word Count, Has FAQ, Status, Edit Note, Created At, Approved At, Published URL

`social_drafts` (10 fields):
Caption Preview (primary), Topic (linked), Platform, Post Copy, Visual Ideas, Hashtags, Status, Edit Note, Created At, Approved At

`settings` (4 fields):
Key (primary), Value, Description, Updated At

`activity_log` (5 fields):
Action (primary), Related Article (linked), Related Social (linked), User Note, Timestamp

**Acceptance:** All 5 tables created. Schema matches Data Model doc exactly.

### T5: Seed Settings Table

Insert default configuration records:

| Key | Value |
|---|---|
| `research.sources.rss` | `["https://www.insurancejournal.com/feed", "https://www.propertycasualty360.com/feed", ...]` (8 URLs) |
| `research.sources.consultant` | `[{"name": "Marsh MMA", "url": "https://www.marshmma.com/insights", "category": "P&C"}, ...]` (9 entries) |
| `research.max_topics` | `5` |
| `content.article_min_words` | `1000` |
| `content.article_max_words` | `1500` |
| `content.tone` | `authoritative` |
| `content.auto_approve` | `false` |
| `content.llm.model_article` | `anthropic/claude-sonnet-4` |
| `content.llm.model_social` | `deepseek/deepseek-chat` |
| `content.llm.model_analysis` | `deepseek/deepseek-chat` |
| `content.generate_now` | (empty) |

**Acceptance:** All 11 settings records exist. Each has a `Description` explaining what it controls.

### T6: Verify and Hand Off

```bash
# Verify n8n is reachable
curl -s http://localhost:5678/healthz

# Verify Airtable
curl -s "https://api.airtable.com/v0/meta/bases" -H "Authorization: Bearer $AIRTABLE_API_KEY"

# Verify Telegram
curl -s "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/getMe"
```

**Acceptance:** All 3 return success. Vault updated with: n8n URL, Airtable Base ID, credential names.

### T7: Update Vault

After completion, update:
- `_settings/CRM Connections.md` → add n8n URL, Base ID
- `_build/Session Log.md` → log what was done
- `_build/Decisions Log.md` → any decisions made

---

## Handoff Artifacts

These must exist before other agents can start:

1. ✅ n8n running at `{URL}:5678` with admin access
2. ✅ Airtable Base ID: `appXXXXXXXX`
3. ✅ All credentials configured in n8n
4. ✅ All 5 tables with correct schema
5. ✅ Settings table seeded
6. ✅ Vault updated

## Agent Boundaries

| Can Do | Cannot Do |
|---|---|
| Deploy Docker containers | Write LLM prompts |
| Create Airtable tables | Build n8n workflows |
| Configure credentials | Generate content |
| Seed settings | Interact with Telegram users |

---

**Starts after:** User provides OpenRouter key + Telegram Bot Token
**Estimated time:** 30 minutes
**Depends on:** PM Agent (task assignment)
**Next agents:** Research Agent, Telegram Agent (can work in parallel)
