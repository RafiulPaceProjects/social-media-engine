# Telegram Agent — Specification

**Role:** Build Workflow 3 — the Telegram Bot. This is the user's entire interface. All commands work through this workflow.

**Order:** Second agent (parallel with Research Agent)
**Depends on:** Infrastructure Agent (n8n, Telegram credential, Airtable base)

---

## Goals

1. Workflow 3 built in n8n
2. 10 commands handled: /start, /help, /digest, /review, /view, /approve, /edit, /reject, /write, /status
3. Each command reads/writes Airtable correctly
4. Response time < 3 seconds per command
5. Webhook set up for Telegram

---

## Prerequisites

| Need | Source |
|---|---|
| n8n access | Infrastructure Agent |
| Airtable base ID | Infrastructure Agent |
| Telegram bot token | Infrastructure Agent → credential |
| Data Model | Read `_architecture/Data Model.md` |

---

## Before Starting

Read:
1. [[Data Model]] — all 5 tables, field names exactly
2. [[System Design]] — telegram bot section
3. [[Prompt Library]] — for article/social preview formatting

---

## Tasks

### T1: Create Workflow 3

Open n8n → New Workflow → Name: "WF3 - Telegram Bot"

### T2: Set Up Telegram Trigger

```
Node: Telegram Trigger
  Credential: {{ Telegram Bot }}
  Updates: All (message, callback_query)
```

After saving, n8n auto-registers the webhook with Telegram.

**Acceptance:** Send /start from Telegram. n8n shows the trigger firing.

### T3: Build Command Router

```
Node: Switch → "Route Command"
  Value: {{ $json.message.text }}
  Mode: Rules
  
  Rules:
    Regex: ^/start        → Route 1
    Regex: ^/help         → Route 2
    Regex: ^/digest       → Route 3
    Regex: ^/review       → Route 4
    Regex: ^/view\s       → Route 5
    Regex: ^/approve\s    → Route 6
    Regex: ^/edit\s       → Route 7
    Regex: ^/reject\s     → Route 8
    Regex: ^/write\s      → Route 9
    Regex: ^/status       → Route 10
    Fallback              → Route 99 (unknown command)
```

**Acceptance:** Each command routes to the correct output.

### T4: Implement /start and /help

```
Route 1: /start
  Telegram Send Message:
    🏢 Haider Insurance Content Engine
    
    Commands:
    /digest — Today's trending topics
    /review — Pending drafts for review
    /view <ID> — Read full draft
    /approve <ID> — Approve for publishing
    /edit <ID> <note> — Request changes
    /reject <ID> — Skip this piece
    /write <N> — Generate content from trend #N
    /status — Pipeline overview

Route 2: /help → Same as /start (reuse the node)
```

### T5: Implement /digest

```
Route 3: /digest

Airtable Search:
  Table: trending_topics
  Filter: AND({Status}="New", IS_SAME({Date Found}, TODAY()))
  Sort: {Relevance Score} desc

Telegram Send Message:
  ☀️ TODAY'S TRENDING TOPICS
  
  {{ loop: for each record }}
  {rank}. [{score}/10] {title}
  → {source_name}
  → {summary (first 120 chars)}
  → Type /write {rank} to generate content
  
  {{ if no results }}
  No new trends today. Research runs at 6 AM.
```

**Acceptance:** Send /digest. Shows today's trends. Correct formatting.

### T6: Implement /review

```
Route 4: /review

Airtable Search:
  Table: article_drafts
  Filter: {Status}="Ready for Review"
  
Airtable Search (parallel):
  Table: social_drafts
  Filter: {Status}="Ready for Review"

Telegram Send Message:
  📋 PENDING REVIEW
  
  ARTICLES:
  {{ loop article_drafts }}
  📄 A{id_short} — {Title}
  
  SOCIAL POSTS:
  {{ loop social_drafts }}
  {platform_emoji} S{id_short} — {Caption Preview (first 80 chars)}
  
  Type /view <ID> to read a draft.
```

**Acceptance:** Shows all pending drafts with readable IDs.

### T7: Implement /view <ID>

```
Route 5: /view ID

Parse ID from message text (extract A2, S4, etc.)

IF ID starts with "A":
  Airtable Get Record:
    Table: article_drafts
    Record ID: resolve A{X} → actual Airtable ID
    
  Telegram Send Message:
    📄 ARTICLE: {Title}
    ━━━━━━━━━━━━━━━━━━━━━
    SEO: {Meta Title}
    Slug: /{Slug}
    Keywords: {SEO Keywords}
    ━━━━━━━━━━━━━━━━━━━━━
    {Body (first 800 chars)}...
    [Full article: {Word Count} words]
    ━━━━━━━━━━━━━━━━━━━━━
    /approve A{id} | /edit A{id} <note> | /reject A{id}

IF ID starts with "S":
  Airtable Get Record:
    Table: social_drafts
    
  Telegram Send Message:
    {platform_emoji} {Platform} POST
    ━━━━━━━━━━━━━━━━━━━━━
    {Post Copy}
    ━━━━━━━━━━━━━━━━━━━━━
    Hashtags: {Hashtags}
    Visual: {Visual Ideas}
    Design: {design_url if exists}
    ━━━━━━━━━━━━━━━━━━━━━
    /approve S{id} | /edit S{id} <note> | /reject S{id}
```

**Acceptance:** /view A2 shows full article with meta. /view S4 shows social post.

### T8: Implement /approve <ID1> [ID2...]

```
Route 6: /approve

Parse one or more IDs from message.

For each ID:
  Resolve table (article_drafts or social_drafts)
  
  Airtable Update:
    Status: Approved
    Approved At: {{ $now }}
  
  Airtable Create (activity_log):
    Action: "Approved {ID}"
    Related: link to record
    Timestamp: {{ $now }}

Telegram Send Message:
  ✅ Approved:
  {{ list each approved ID }}
  Ready to publish from Airtable.
```

**Acceptance:** Single and batch approval work. Status updated. Logged.

### T9: Implement /edit <ID> <note>

```
Route 7: /edit

Parse ID and note from message.
Example: "/edit A2 make intro shorter and add NYC data"

Airtable Update:
  Status: Needs Edits
  Edit Note: {user's note text}

Airtable Create (activity_log):
  Action: "Edit requested for {ID}: {note}"

Telegram Send Message:
  ✏️ Edit requested for {ID}:
  "{note preview}"
  
  Changes will be applied in the next review cycle.
```

**Acceptance:** Status changes to "Needs Edits". Note saved. Confirmed.

### T10: Implement /reject <ID>

```
Route 8: /reject

Airtable Update:
  Status: Rejected

Airtable Create (activity_log):
  Action: "Rejected {ID}"

Telegram Send Message:
  🗑 {ID} rejected and archived.
```

### T11: Implement /write <N>

```
Route 9: /write N

Parse number from message.

Airtable Search:
  Table: trending_topics
  Filter: AND({Status}="New", IS_SAME({Date Found}, TODAY()))
  Sort: {Relevance Score} desc
  Limit: 1
  (Get the Nth record — use a Code node to pick by index)

Airtable Update (settings):
  Key: content.generate_now
  Value: {selected trending_topic record ID}

Webhook Call (to Workflow 2):
  URL: {Workflow 2 webhook URL}
  Body: {topic_id, topic_title, topic_summary}

Telegram Send Message:
  ⏳ Generating content from:
  "{topic_title}"
  
  You'll be notified when ready.
  (Usually 2-3 minutes)
```

**Pitfall:** Workflow 2 needs a webhook URL. If n8n is local (no public URL), use: Airtable polling instead. Workflow 2 runs every 5 min checking `content.generate_now`. This agent just writes the setting.

**Acceptance:** /write 2 triggers generation. User gets confirmation.

### T12: Implement /status

```
Route 10: /status

Airtable Search: article_drafts → count by status
Airtable Search: social_drafts → count by status

Telegram Send Message:
  📊 PIPELINE STATUS
  
  This week:
  📄 Articles: {pending} pending | {approved} approved | {rejected} rejected
  📱 Social: {pending} pending | {approved} approved | {rejected} rejected
  
  Type /review to see pending drafts.
```

### T13: Fallback for Unknown Commands

```
Route 99: Fallback

Telegram Send Message:
  Unknown command. Type /help for available commands.
```

### T14: Test All Commands

```
Send each command from Telegram:
  /start → Welcome message
  /help → Command list
  /digest → Trends shown
  /review → Drafts listed
  /view A2 → Article displayed
  /view S4 → Social post displayed
  /approve A2 → Confirmed, Airtable updated
  /edit A2 "make shorter" → Confirmed
  /reject S4 → Confirmed
  /write 2 → Triggered, confirmed
  /status → Pipeline shown
  /unknown → Fallback message
```

**Acceptance:** All 10 work. Airtable reflects changes. Under 3s each.

---

## Handoff Artifacts

1. ✅ Workflow 3 active in n8n ("WF3 - Telegram Bot")
2. ✅ Webhook registered with Telegram
3. ✅ All 10 commands working
4. ✅ Batch approve working
5. ✅ Error messages for invalid IDs
6. ✅ Vault updated

---

**Estimated time:** 50 minutes
**Depends on:** Infrastructure Agent complete
**Parallel with:** Research Agent
**Integrates with:** Content Agent (via /write → Workflow 2 trigger)
