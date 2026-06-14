# Implementation Plan — n8n Backend (Needs → Goals → Tasks)

**Project:** Haider Insurance Content Engine
**Backend:** n8n (visual workflow automation, 400+ integrations)
**Database:** Airtable
**LLM:** OpenRouter (via n8n AI node or HTTP node)
**UI:** Telegram (via n8n Telegram node)
**Infrastructure:** VPS (Docker) or local machine

---

## Architecture Change Summary

```
BEFORE (Hermes cronjobs)              AFTER (n8n workflows)
─────────────────────────────────     ──────────────────────────
Cronjob 1: Python RSS/scrape script   Workflow 1: n8n RSS + 
+ LLM + Airtable + Telegram           HTTP nodes → LLM → Airtable
                                      → Telegram. Visual. 0 code.

Cronjob 2: Python article generator   Workflow 2: n8n LLM node
+ 3 social generators + Airtable      → article + 3 social posts
                                      → Airtable. Drag-and-drop.

Cronjob 3: Python review processor    Workflow 3: n8n Telegram
+ edit regenerator                    trigger → switch commands
                                      → Airtable CRUD → reply.

Telegram bot: 80-line Python script   n8n Telegram node. 0 lines.
```

### What We Code: 0 lines
### What We Configure: 3 n8n workflows + 1 Airtable base + LLM prompts

---

## NEED 1: Automated Insurance Research

> **"Every morning, know the top 5 most relevant insurance trends without lifting a finger."**

**Target:** 6:00 AM → 8 RSS feeds + 9 consultant sites → LLM picks top 5 → Airtable → Telegram digest. Daily. Fully automated.

### Goal 1.1 — n8n Is Deployed and Connected

**Measurement:** n8n running. All credentials configured. Airtable base created. Ready to build workflows.

| # | Task | Acceptance Criteria |
|---|---|---|
| T1.1.1 | Deploy n8n via Docker | `docker run -d --name n8n -p 5678:5678 n8nio/n8n`. Visit localhost:5678 → admin account created. |
| T1.1.2 | Configure n8n credentials: OpenRouter | OpenRouter API key saved as HTTP Request auth or custom credential. Test: call OpenRouter from n8n and get response. |
| T1.1.3 | Configure n8n credentials: Airtable | Airtable PAT saved. Test: list bases from n8n, see "Haider Content Engine". |
| T1.1.4 | Configure n8n credentials: Telegram | Bot token saved. Test: send a message via n8n Telegram node, receive on phone. |
| T1.1.5 | Create Airtable base | 5 tables created: trending_topics, article_drafts, social_drafts, settings, activity_log. Schema per Data Model doc. |

### Goal 1.2 — Research Workflow Builds in n8n

**Measurement:** Workflow runs end-to-end. Fetches from 8 RSS feeds + scrapes 9 consultant sites → LLM analyzes → stores top 5 in Airtable → sends Telegram digest.

| # | Task | Acceptance Criteria |
|---|---|---|
| T1.2.1 | Build RSS section | Schedule trigger (daily 6 AM) → 8 RSS Feed Read nodes → Merge node. Each RSS node gets 5 items. Merge combines all. |
| T1.2.2 | Build Consultant scraping section | HTTP Request nodes → sitemap.xml → extract URLs → HTTP Request per article → Item Lists to combine. Use n8n's built-in HTML Extract or Code node with newspaper4k. |
| T1.2.3 | Build LLM analysis section | All articles fed into HTTP Request node → calls OpenRouter API with trend analysis prompt (from Prompt Library). Parse JSON response. |
| T1.2.4 | Build Airtable storage section | Loop over top 5 results → Airtable Create Record node → trending_topics table. Check for duplicates before insert. |
| T1.2.5 | Build Telegram notification | Telegram Send Message node → format morning digest with top 5 trends, scores, sources, summaries. Include /write instructions. |
| T1.2.6 | Test full Research Workflow | Manual execution. Verify: all feeds fetched, trends in Airtable, Telegram message received. Full run < 120 seconds. |

---

## NEED 2: Professional Content Generation

> **"From any trend, generate a website article + 3 social posts that are SEO/GEO optimized — in under 3 minutes."**

**Target:** User triggers via Telegram. Within 2-3 minutes, article + Instagram + LinkedIn + Facebook posts land in Airtable as drafts. User gets Telegram notification.

### Goal 2.1 — Content Generation Workflow Builds in n8n

**Measurement:** Workflow accepts a trending topic ID, generates 4 pieces of content via OpenRouter, stores all in Airtable, notifies user.

| # | Task | Acceptance Criteria |
|---|---|---|
| T2.1.1 | Design trigger mechanism | Option A: Webhook node (exposed URL, Telegram bot calls it). Option B: Airtable polling (checks settings.generate_now every 5 min). Use Option A if VPS, Option B if local. |
| T2.1.2 | Build trend reader section | Airtable Search node → get trending_topic by record ID → extract title, summary, source_url, article_preview. |
| T2.1.3 | Build article generator node | HTTP Request to OpenRouter → Claude Sonnet 4 → article prompt from Prompt Library. Parse JSON. Extract body, meta, keywords. |
| T2.1.4 | Build social post generator nodes | 3 parallel HTTP Request nodes → OpenRouter → DeepSeek V3 → Instagram/LinkedIn/Facebook prompts. Parse JSON per platform. |
| T2.1.5 | Build Airtable write section | Airtable Create nodes: 1 article_draft + 3 social_drafts. All linked to source trending_topic. Status = "Ready for Review". |
| T2.1.6 | Build Telegram notification | Telegram Send Message → "✅ Content ready: {article_title} + 3 social posts. /review to see." |
| T2.1.7 | Test full Content Generation Workflow | Manual trigger with a real trending topic. Verify: article 1000-1500 words, 3 platform-specific posts, all in Airtable, Telegram notified. |

---

## NEED 3: Review and Approval Workflow

> **"Review, approve, edit, or reject content — all from my phone via Telegram."**

**Target:** 7 Telegram commands work. Bot responds in < 3 seconds. All state in Airtable. No custom code.

### Goal 3.1 — Telegram Bot Workflow Builds in n8n

**Measurement:** Telegram trigger handles all commands. Reads/writes Airtable correctly. User experience is smooth.

| # | Task | Acceptance Criteria |
|---|---|---|
| T3.1.1 | Set up Telegram trigger node | Webhook URL configured with Telegram. Bot receives messages. Test: send /start → bot responds. |
| T3.1.2 | Build command router | Switch node → routes by message text. Commands: /start, /help, /digest, /review, /view, /approve, /edit, /reject, /write, /status. |
| T3.1.3 | Implement /digest | Airtable Search → trending_topics where Status="New" AND Date Found=today. Sort by Relevance Score desc. Format and send. |
| T3.1.4 | Implement /review | Airtable Search → article_drafts + social_drafts where Status="Ready for Review". Format list with IDs, titles, platforms. |
| T3.1.5 | Implement /view <ID> | Parse ID from message. Airtable Get Record → fetch full content. For articles: show meta + body preview. For social: show post + hashtags + visual idea. |
| T3.1.6 | Implement /approve <ID1> [ID2...] | Parse IDs. Loop: Airtable Update → Status="Approved", Approved At=now. Log to activity_log. Confirm. |
| T3.1.7 | Implement /edit <ID> <note> | Parse ID and note. Airtable Update → Status="Needs Edits", Edit Note=note. Log. Confirm with note preview. |
| T3.1.8 | Implement /reject <ID> | Airtable Update → Status="Rejected". Log. Confirm. |
| T3.1.9 | Implement /write <N> | Airtable Search → trending_topics sorted by score → get Nth record. Set settings.generate_now = record ID. (This triggers Content Workflow via webhook or polling.) |
| T3.1.10 | Implement /status | Airtable Search → count drafts by status this week. Format: "Pending: X | Approved: Y | Rejected: Z this week" |
| T3.1.11 | Test all commands end-to-end | User sends each command. All return correct data. Errors show helpful messages, not crashes. |

---

## NEED 4: Reliability and Self-Healing

> **"Runs without me. If something breaks, it handles it."**

**Target:** Failed RSS feeds, blocked sites, LLM errors don't crash the pipeline. n8n error handling built in.

### Goal 4.1 — Failure Handling in n8n

**Measurement:** Pipeline survives 3 failed feeds, 2 blocked scrapes, 1 LLM timeout — still delivers partial results.

| # | Task | Acceptance Criteria |
|---|---|---|
| T4.1.1 | Set error output on RSS nodes | Each RSS node: "On Error" → continue with empty output. If feed fails, workflow doesn't stop. |
| T4.1.2 | Set error output on HTTP scrape nodes | Each HTTP Request: "On Error" → continue. If sitemap blocks, skip that site. |
| T4.1.3 | Add IF node after Merge | If total articles < 10: send Telegram "Low article count today." Still continue with what we have. |
| T4.1.4 | Add retry on LLM HTTP nodes | Set retry count (2) and retry interval (5s) on OpenRouter calls. If first call fails, retry. |
| T4.1.5 | Add IF node after LLM parse | If JSON invalid: use a simpler fallback prompt. If still fails: send Telegram "Analysis failed today." |
| T4.1.6 | Test failure scenario | Intentionally break 3 feeds. Run workflow. Verify: partial results still delivered, errors logged, Telegram message adapts. |

---

## NEED 5: Compliance Is Built In

> **"Every article has disclaimers. No risky language. I always review before publishing."**

**Target:** 100% of articles include insurance disclaimer. 0 articles contain flagged terms.

| # | Task | Acceptance Criteria |
|---|---|---|
| T5.1.1 | Verify disclaimer in prompt | Article LLM prompt explicitly includes disclaimer requirement. Test: generate 5 articles → all 5 have disclaimer. |
| T5.1.2 | Add compliance check after generation | IF node: check body for "guaranteed", "best rates", "free insurance". If found: log to activity_log as warning. Optionally: auto-replace. |
| T5.1.3 | Verify manual approval gate | Content status defaults to "Ready for Review" → user must /approve before publishing. No auto-publish workflow. |

---

## NEED 6: Extensibility

> **"Add a source. Tweak a prompt. Change model. No code needed."**

**Target:** Adding an RSS feed = edit Airtable settings. Changing a prompt = edit Prompt Library doc + update n8n node.

| # | Task | Acceptance Criteria |
|---|---|---|
| T6.1.1 | Source list in Airtable settings | Research workflow reads RSS URLs from Airtable `settings` table (not hardcoded). Add URL → next run picks it up. |
| T6.1.2 | Document "add a source" | Readme: open Airtable → settings → edit research.sources.rss → add URL → save. |
| T6.1.3 | Document "edit a prompt" | Readme: open vault → Prompt Library → edit prompt → copy into n8n HTTP node body. |
| T6.1.4 | Document "change model" | Readme: open n8n → edit HTTP Request node → change model name in body. Save workflow. |

---

## The 3 n8n Workflows — Visual Map

```
WORKFLOW 1: Research Pipeline (daily 6 AM ET)

[Schedule Trigger] 
    │
    ├──► [RSS Read: Insurance Journal]
    ├──► [RSS Read: PropertyCasualty360]  
    ├──► [RSS Read: NAIC News]
    ├──► [RSS Read: III]
    ├──► [RSS Read: Carrier Mgmt]
    ├──► [RSS Read: Risk & Insurance]
    ├──► [RSS Read: Insurance Business]
    ├──► [RSS Read: NY DFS]
    │         │
    │         └──► [Merge (combine all articles)]
    │                    │
    │                    ├──► [IF: Articles < 10? → Telegram "low count" warning]
    │                    │
    │                    ▼
    │              [HTTP Request: OpenRouter]
    │              "Analyze these {N} articles. 
    │               Pick top 5 for NYC P&C/LAH agency.
    │               Return JSON."
    │                    │
    │                    ▼
    │              [Code: Parse JSON]
    │                    │
    │                    ▼
    │              [Loop over 5 items]
    │                    │
    │                    ├──► [IF: Duplicate source_url? → Skip]
    │                    │
    │                    ▼
    │              [Airtable: Create trending_topics]
    │                    │
    │                    ▼
    │              [Telegram: Send morning digest]
    │              "☀️ Good morning! 5 trends today..."
    │
    │
WORKFLOW 2: Content Generation (webhook-triggered)

[Webhook Trigger] ← called by Workflow 3 when /write
    │
    ▼
[Airtable: Get trending_topics by ID]
    │
    ├──► [HTTP: OpenRouter → Claude Sonnet 4]
    │    "Write SEO+GEO article about {topic}..."
    │    → Parse JSON → Airtable: Create article_draft
    │
    ├──► [HTTP: OpenRouter → DeepSeek V3]
    │    "Write Instagram post about {topic}..."
    │    → Parse JSON → Airtable: Create social_draft (IG)
    │
    ├──► [HTTP: OpenRouter → DeepSeek V3]
    │    "Write LinkedIn post..."
    │    → Parse JSON → Airtable: Create social_draft (LI)
    │
    └──► [HTTP: OpenRouter → DeepSeek V3]
         "Write Facebook post..."
         → Parse JSON → Airtable: Create social_draft (FB)
    │
    ▼
[Airtable: Update trending_topics → Status="Used"]
    │
    ▼
[Telegram: Send Message]
"✅ Content ready! /review to see drafts."


WORKFLOW 3: Telegram Bot (webhook-triggered, always on)

[Telegram Trigger] 
    │
    ▼
[Switch: by message text]
    │
    ├── "/start"     → Telegram: Welcome + command list
    ├── "/help"      → Telegram: Full command reference
    ├── "/digest"    → Airtable: Search trends → Telegram: formatted list
    ├── "/review"    → Airtable: Search drafts → Telegram: formatted list
    ├── "/view X"    → Airtable: Get X → Telegram: full content
    ├── "/approve X" → Airtable: Update status + log → Telegram: ✅
    ├── "/edit X Y"  → Airtable: Update status + note + log → Telegram: ✏️
    ├── "/reject X"  → Airtable: Update status + log → Telegram: 🗑
    ├── "/write N"   → Airtable: Get Nth trend → Webhook call to WF2
    │                  → Telegram: "⏳ Generating from: {title}..."
    └── "/status"    → Airtable: Count by status → Telegram: counts
```

---

## Dependency Map

```
PHASE 0: Pre-Flight
  ← OPENROUTER_KEY, TELEGRAM_TOKEN
      │
PHASE 1: Infrastructure (T1.1.1-5)
  ← Docker, n8n deploy, credentials, Airtable base
      │
  ┌───┴────────────┐
  │                │
PHASE 2:          PHASE 3:
Workflow 1        Workflow 3
(Research)        (Telegram Bot)
  │                │
  └───┬────────────┘
      │
PHASE 4:
Workflow 2
(Content Gen)
      │
PHASE 5:
Integration + Test
```

---

## Total Build Time: ~3 Hours

| Phase | What | Time |
|---|---|---|
| 0 | Get API keys | 5 min |
| 1 | Deploy n8n, create Airtable | 20 min |
| 2 | Build Workflow 1 (Research) | 40 min |
| 3 | Build Workflow 3 (Telegram Bot) | 45 min |
| 4 | Build Workflow 2 (Content Gen) | 30 min |
| 5 | Integration, test, polish | 30 min |
| **Total** | | **~3 hours** |

---

## What We Write: 0 Lines of Code

| What would be code | What n8n gives us |
|---|---|
| RSS feed parser | n8n RSS Read node |
| Web scraper | n8n HTTP Request + HTML Extract |
| Airtable CRUD | n8n Airtable node |
| Telegram bot | n8n Telegram Trigger + Send nodes |
| LLM API calls | n8n HTTP Request (or native AI nodes) |
| Cron scheduler | n8n Schedule Trigger |
| JSON parsing | n8n Code node (5 lines, optional) |
| Error handling | n8n "On Error" output on every node |
| Retry logic | Built into n8n node settings |

---

## Prerequisites (User)

| # | Need | From | Time |
|---|---|---|---|
| 1 | OpenRouter API key | openrouter.ai | 2 min |
| 2 | Telegram Bot Token | @BotFather on Telegram | 2 min |
| 3 | VPS or local machine with Docker | DigitalOcean $6/mo or laptop | Already have |
| 4 | Airtable API key | Already in ~/.hermes/.env | ✅ Done |
