# System Design — Haider Insurance Content Engine

**Last Updated:** June 15, 2026
**Status:** Planning Complete → Build Phase

---

## Architecture Overview

```
                          ┌──────────────────────┐
                          │     TELEGRAM APP     │
                          │    (User's phone)    │
                          │  /digest /review     │
                          │  /view /approve       │
                          │  /edit /reject        │
                          │  /write {N}           │
                          └──────────┬───────────┘
                                     │
                              ┌──────▼──────────┐
                              │  TELEGRAM BOT    │
                              │  (Python, 80 loc)│
                              │  Stateless I/O   │
                              │  Reads/writes    │
                              │  Airtable only   │
                              └──────┬──────────┘
                                     │
                          ┌──────────▼──────────┐
                          │      AIRTABLE        │
                          │  Primary Database    │
                          │                      │
                          │  trending_topics     │
                          │  article_drafts      │
                          │  social_drafts       │
                          │  settings            │
                          │  activity_log        │
                          └──────▲───────────────┘
                                 │
  ┌──────────────────────────────┼──────────────────────────────┐
  │                    HERMES AGENT (Cloud)                      │
  │                                                              │
  │  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐   │
  │  │  CRON 1       │  │  CRON 2       │  │  CRON 3       │   │
  │  │  Research     │  │  Content Gen  │  │  Review Loop  │   │
  │  │  Daily 6 AM   │  │  Poll 5 min   │  │  Every 30 min │   │
  │  └───────────────┘  └───────────────┘  └───────────────┘   │
  │                                                              │
  │  ┌────────────────────────────────────────────────────────┐ │
  │  │                 OPENROUTER (LLM Layer)                 │ │
  │  │                                                        │ │
  │  │  Trend analysis → DeepSeek V3          $0.001/run     │ │
  │  │  Article writing → Claude Sonnet 4      $0.02/article  │ │
  │  │  Social posts   → DeepSeek V3          $0.002/post     │ │
  │  │  Edit regenerate → DeepSeek V3          $0.002/edit    │ │
  │  └────────────────────────────────────────────────────────┘ │
  │                                                              │
  │  ┌────────────────────────────────────────────────────────┐ │
  │  │              SOURCE FETCH LAYER                        │ │
  │  │                                                        │ │
  │  │  RSS feeds       → feedparser (Python)                │ │
  │  │  Consultant blogs → sitemap.xml + newspaper4k         │ │
  │  │  Web fallback    → Jina Reader API (r.jina.ai)        │ │
  │  │  X/Twitter       → xurl CLI (optional)                │ │
  │  └────────────────────────────────────────────────────────┘ │
  └──────────────────────────────────────────────────────────────┘
```

## Design Principles

1. **Hermes as the brain.** All intelligence lives in cronjob prompts. No custom backend code for logic.
2. **Airtable as the single database.** All state. Browsable by user. Free tier.
3. **Telegram as the sole UI.** No web dashboard. Already on user's phone.
4. **OpenRouter for cost routing.** Different models for different tasks. Save money.
5. **Self-healing by design.** Every cronjob can fail independently. Next run picks up.

## Key Architectural Decisions

| Decision | Alternatives Considered | Why This Won |
|---|---|---|
| Hermes cronjobs vs custom FastAPI server | n8n, custom backend | Zero infra. Agent self-adapts prompts on failure. |
| Airtable vs PostgreSQL | Supabase, SQLite | User can browse. Free. No migration scripts. Flexible schema. |
| Telegram vs web dashboard | Next.js dashboard | No frontend to build. User is always on phone. Instant. |
| OpenRouter vs single LLM provider | Direct DeepSeek, OpenAI | Per-task model routing saves 40-60% on costs. |
| Stateless bot vs stateful | Full framework | If bot crashes, restart. All state in Airtable. |

## Cost Model

| Component | Monthly Cost |
|---|---|
| OpenRouter LLM (~30 articles + 90 posts) | $3-5 |
| Telegram Bot hosting (VPS) | $0-6 |
| Airtable | $0 (free tier) |
| Hermes cronjobs | $0 (included) |
| **Total** | **$3-11/month** |
