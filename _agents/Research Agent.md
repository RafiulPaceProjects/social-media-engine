# Research Agent — Specification

**Role:** Build Workflow 1 — the Research Pipeline. Every day at 6 AM, fetch insurance news, analyze trends, store top 5 in Airtable, send morning digest to Telegram.

**Order:** Second agent to execute (parallel with Telegram Agent)
**Depends on:** Infrastructure Agent (n8n running, credentials, Airtable base)

---

## Goals

1. Workflow 1 built in n8n
2. Fetches from 8 RSS feeds + scrapes 9 consultant sites
3. OpenRouter analyzes 60+ articles, returns top 5 trends as structured JSON
4. Trends written to Airtable `trending_topics` table
5. Telegram morning digest delivered
6. Error handling: failed sources don't crash the pipeline

---

## Prerequisites

| Need | Source |
|---|---|
| n8n access | Infrastructure Agent → n8n URL + credentials |
| Airtable base ID | Infrastructure Agent → `appXXXXXXXX` |
| OpenRouter credential name | Infrastructure Agent → "OpenRouter" |
| Telegram credential name | Infrastructure Agent → "Telegram Bot" |
| RSS feed URLs | `_sources/RSS Feeds.md` |
| Consultant URLs | `_sources/Consultant Sites.md` |
| Trend analysis prompt | `_architecture/Prompt Library.md` → Section 1 |

---

## Before Starting

Read these vault docs:
1. [[00 - Vault OS]] — project overview
2. [[System Design]] — architecture
3. [[Data Model]] — Airtable schema (especially `trending_topics` table)
4. [[Prompt Library]] — Section 1 (Trend Analysis)

---

## Tasks

### T1: Create Workflow 1 in n8n

Open n8n → New Workflow → Name: "WF1 - Research Pipeline"

### T2: Add Schedule Trigger

```
Node: Schedule Trigger
  Trigger Times: Custom
  Cron Expression: 0 6 * * *  (6:00 AM daily)
```

**Acceptance:** Node shows next run time. Correct timezone.

### T3: Add RSS Feed Nodes

```
Add 8× RSS Feed Read nodes (one per source):

Node: RSS Feed Read → "Insurance Journal"
  URL: {{ read from Airtable settings }}
  Options: Max Items = 5

...repeat for all 8 feeds...
```

**Pro tip:** To make sources editable without editing the workflow, read URLs from Airtable settings table instead of hardcoding. Use a Code node or Airtable Search to fetch `research.sources.rss`, parse the JSON array, then feed each URL to an RSS node.

**Acceptance:** Each RSS node tested individually. Returns 3-5 articles.

### T4: Add Merge Node

```
Node: Merge
  Mode: Combine
  Combine By: Position
  Options: Keep Source Field = true
```

This combines all RSS articles into one output for the LLM.

**Acceptance:** Merge output contains 30-50 articles.

### T5: Add Scraper Nodes (optional enhancement)

For now, RSS-only is fine for MVP. Consultant scraping can be added as v2 using HTTP Request nodes + HTML Extract.

If building now:
```
Node: HTTP Request → "Fetch Sitemap"
  URL: {consultant_url}/sitemap.xml
  Method: GET
  
Node: Code → "Extract Article URLs"
  Parse XML, get latest 3-5 /blog/ or /news/ URLs
  
Node: HTTP Request → "Fetch Article"
  For each URL, fetch and extract text
```

**Acceptance:** Added or skipped with note in vault.

### T6: Build OpenRouter Analysis Node

```
Node: HTTP Request → "OpenRouter - Trend Analysis"
  Method: POST
  URL: https://openrouter.ai/api/v1/chat/completions
  
  Headers:
    Authorization: Bearer {{ $credentials.openrouter.apiKey }}
    Content-Type: application/json
  
  Body (JSON):
  {
    "model": "deepseek/deepseek-chat",
    "messages": [
      {
        "role": "system",
        "content": "You are an insurance market analyst for Haider Insurance Group, a P&C and LAH agency serving NYC. Analyze articles and pick the top 5 most actionable."
      },
      {
        "role": "user",
        "content": "Analyze these articles:\n\n{{ merged_articles_text }}"
      }
    ],
    "temperature": 0.3,
    "max_tokens": 2000,
    "response_format": { "type": "json_object" }
  }
  
  Options:
    Error Handling: Retry (2 times, 5s interval)
```

**Acceptance:** Test manually. Returns valid JSON with 5 trends. Each has: title, source_url, source_name, summary, relevance_score, category, keywords.

### T7: Parse and Loop

```
Node: Code → "Parse JSON"
  Parse the OpenRouter response JSON
  Extract the array of 5 trends
  Return each as an item for the loop

Node: Split In Batches → (if needed)
  Break into individual items
```

**Acceptance:** 5 items output, one per trend.

### T8: Write to Airtable

```
Node: Airtable → "Create Trending Topic"
  Resource: Record
  Operation: Create
  Base: Haider Content Engine
  Table: trending_topics
  
  Fields:
    Title: {{ item.title }}
    Source URL: {{ item.source_url }}
    Source Name: {{ item.source_name }}
    Summary: {{ item.summary }}
    Relevance Score: {{ item.relevance_score }}
    Category: {{ item.category }}
    Keywords: {{ item.keywords }}
    Status: New
    Date Found: {{ $now }}
```

**Acceptance:** 5 records created in Airtable. All fields populated.

### T9: Send Telegram Digest

```
Node: Telegram → "Send Morning Digest"
  Resource: Message
  Operation: Send
  
  Text:
  ☀️ Good morning! Today's insurance research is done.
  
  📊 TOP {{ trends.length }} TRENDING TOPICS
  
  {{ loop: format each trend with score, title, source, summary }}
  
  Type /write <#> to generate content.
  Type /digest for full details.
```

**Acceptance:** Telegram message received on user's phone. Formatted correctly. Under 4096 chars.

### T10: Error Handling

For each RSS node:
```
Node Settings → On Error → Continue (use error output)
```

Add an IF node after Merge:
```
IF: article count < 10
  → Telegram: "⚠️ Low article count today. Only {{ count }} articles found."
  → Still continue
```

Add an IF node after OpenRouter:
```
IF: response contains "error"
  → Telegram: "❌ Trend analysis failed today. Will retry tomorrow."
  → Log to activity_log
```

**Acceptance:** Break 3 feeds intentionally. Workflow still runs. Partial results delivered.

### T11: Test End-to-End

```
1. Manual execution of Workflow 1
2. Verify: 8 feeds fetch → merge → LLM analyzes → 5 trends in Airtable → Telegram message
3. Check Airtable: 5 records with correct fields
4. Check Telegram: formatted digest received
5. Time the run: should complete in < 120 seconds
```

**Acceptance:** All checks pass. Update `_qa/Test Cases.md` → mark RT-01 through RT-04 as passed.

### T12: Update Vault

After completion:
- `_build/Session Log.md` → log what was built
- `_build/Decisions Log.md` → any decisions (e.g., "skipped consultant scraping for MVP")
- Note the n8n workflow ID for reference

---

## Handoff Artifacts

1. ✅ Workflow 1 active in n8n (named "WF1 - Research Pipeline")
2. ✅ Schedule enabled (6 AM ET daily)
3. ✅ 5 trends in Airtable after manual test run
4. ✅ Telegram digest working
5. ✅ Error handling tested
6. ✅ Vault updated

## OpenRouter Call Reference (Quick Copy)

```
POST https://openrouter.ai/api/v1/chat/completions
Authorization: Bearer {{$credentials.openrouter.apiKey}}
Content-Type: application/json

{
  "model": "deepseek/deepseek-chat",
  "messages": [
    {"role": "system", "content": "{{prompt_from_library}}"},
    {"role": "user", "content": "{{articles}}"}
  ],
  "temperature": 0.3,
  "max_tokens": 2000,
  "response_format": {"type": "json_object"}
}
```

---

**Estimated time:** 45 minutes
**Depends on:** Infrastructure Agent complete
**Parallel with:** Telegram Agent
**Next agent:** Content Agent (needs this agent's Airtable output)
