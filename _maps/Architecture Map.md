# Architecture Map

Visual reference of how everything connects.

---

```
┌─────────────────────────────────────────────────────────────────┐
│                       SYSTEM BOUNDARY                           │
│                                                                  │
│  ┌──────────┐     ┌──────────┐     ┌────────────────────────┐  │
│  │ RESEARCH │     │ CONTENT  │     │      REVIEW LOOP       │  │
│  │  CRON 1  │     │  CRON 2  │     │       CRON 3           │  │
│  │          │     │          │     │                         │  │
│  │ 6 AM ET  │     │ Poll 5m  │     │ Every 30 min            │  │
│  │          │     │          │     │                         │  │
│  │ RSS──────┼──┐  │ Airtable─┼──┐  │ Check Needs Edits ──►  │  │
│  │ feeds    │  │  │ trigger  │  │  │ Regenerate content     │  │
│  │          │  │  │          │  │  │                         │  │
│  │ Sitemap──┼──┤  │ OpenRtr──┼──┤  │ Check stale drafts ──► │  │
│  │ scrape   │  │  │ LLM call │  │  │ Remind user            │  │
│  │          │  │  │          │  │  │                         │  │
│  │ X/       │  │  │ Article──┼──┤  │ Log everything ──────► │  │
│  │ Twitter──┼──┤  │ 1000-1500│  │  │                         │  │
│  │ (future) │  │  │ words    │  │  │                         │  │
│  │          │  │  │          │  │  │                         │  │
│  │ OpenRtr──┼──┘  │ Instagram│  │  │                         │  │
│  │ LLM      │     │ LinkedIn │  │  │                         │  │
│  │ analyze  │     │ Facebook │  │  │                         │  │
│  │          │     │ posts    │  │  │                         │  │
│  │ Airtable─┼──┐  │          │  │  │                         │  │
│  │ store 5  │  │  │ Airtable─┼──┘  │                         │  │
│  │ trends   │  │  │ store     │     │                         │  │
│  │          │  │  │ drafts    │     │                         │  │
│  │ Telegram─┼──┤  │          │     │                         │  │
│  │ notify   │  │  │ Telegram─┼──┐  │                         │  │
│  │          │  │  │ notify    │  │  │                         │  │
│  └──────────┘  │  └──────────┘  │  └────────────────────────┘  │
│                │                │                               │
└────────────────┼────────────────┼───────────────────────────────┘
                 │                │
          ┌──────▼──────┐  ┌──────▼──────┐
          │  AIRTABLE   │  │  TELEGRAM   │
          │             │  │             │
          │ 5 tables    │  │ User phone  │
          │ All state   │  │ Commands    │
          │             │  │ Notifications│
          └─────────────┘  └─────────────┘
```

---

## Data Flow (Morning Research Cycle)

```
6:00 AM  →  Cron 1 fires
            │
            ├─► fetch RSS feeds (8 URLs) ──► 40-50 articles
            ├─► scrape sitemaps (9 URLs) ──► 20-30 articles
            └─► search X/Twitter (future) ──► 10-20 posts
            │
            ▼
          Combine (60-100 items)
            │
            ▼
          OpenRouter → DeepSeek V3
          "Pick top 5 for NYC P&C/LAH agency"
          Cost: $0.001
            │
            ▼
          Airtable ← 5 Records
          trending_topics table
          Status: New
            │
            ▼
          Telegram → User's phone
          ☀️ Morning digest
          5 trends with scores
```

---

## Data Flow (Content Generation Cycle)

```
User sends /write 2
  │
  ▼
Telegram Bot → Airtable settings
  content.generate_now = <topic_record_id>
  │
  ▼ (within 5 minutes)
Cron 2 picks up request
  │
  ├─► OpenRouter → Claude Sonnet 4
  │   Article (1000-1500 words)
  │   Cost: ~$0.02
  │
  ├─► OpenRouter → DeepSeek V3
  │   Instagram post
  │   Cost: ~$0.002
  │
  ├─► OpenRouter → DeepSeek V3
  │   LinkedIn post
  │   Cost: ~$0.002
  │
  └─► OpenRouter → DeepSeek V3
      Facebook post
      Cost: ~$0.002
  │
  ▼
Airtable ← 4 Records
  article_drafts (1) + social_drafts (3)
  Status: Ready for Review
  │
  ▼
Telegram → User's phone
  ✅ Content ready
  1 article + 3 social posts
  /review to see
```

---

## Data Flow (Review & Approval Cycle)

```
User sends /review
  │
  ▼
Bot reads Airtable:
  article_drafts + social_drafts
  WHERE Status = "Ready for Review"
  │
  ▼
Telegram → User's phone
  Lists all pending drafts with IDs

User sends /view A2
  │
  ▼
Bot reads Airtable: article_drafts A2
  │
  ▼
Telegram → Full article with meta

User sends /approve A2
  │
  ▼
Bot updates Airtable:
  article_drafts A2 → Status = "Approved"
  Approved At = now
  Log → activity_log
  │
  ▼
Telegram → "✅ A2 approved"
```

---

## Error Recovery Flow

```
Any step fails:
  │
  ├─► RSS feed down       → Skip, log, continue
  ├─► Sitemap 403         → Try Jina Reader fallback
  ├─► Jina also fails     → Skip site, log
  ├─► LLM bad JSON        → Retry with stricter prompt
  ├─► LLM timeout         → Retry with shorter prompt
  ├─► Airtable rate limit → Back off 5s, retry 3x
  ├─► Airtable auth error → Log, alert, skip
  └─► Any other failure   → Log, next run picks up fresh

No cascading failures. Each cronjob independent.
State stored in Airtable. Nothing lost on crash.
```
