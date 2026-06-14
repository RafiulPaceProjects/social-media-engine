# Build Plan

**Start Date:** June 15, 2026
**Target Completion:** 3-4 hours from start
**Current Phase:** Architecture Planning ✓ → Build Phase

---

## Phase 0: Pre-Flight (User)

| # | Task | Status |
|---|---|---|
| 0.1 | Get OpenRouter API key (openrouter.ai) | ⬜ Pending |
| 0.2 | Get Telegram Bot Token (@BotFather) | ⬜ Pending |
| 0.3 | Airtable API key | ✅ Done (in ~/.hermes/.env) |

---

## Phase 1: Database (10 min)

| # | Task | Status |
|---|---|---|
| 1.1 | Create Airtable base "Haider Content Engine" | ⬜ |
| 1.2 | Create table: trending_topics (10 fields) | ⬜ |
| 1.3 | Create table: article_drafts (15 fields) | ⬜ |
| 1.4 | Create table: social_drafts (10 fields) | ⬜ |
| 1.5 | Create table: settings (4 fields) | ⬜ |
| 1.6 | Create table: activity_log (5 fields) | ⬜ |
| 1.7 | Seed settings table with default config | ⬜ |
| 1.8 | Seed RSS sources (8 feeds) | ⬜ |
| 1.9 | Seed consultant sources (10 sites) | ⬜ |

---

## Phase 2: Research Pipeline (30 min)

| # | Task | Status |
|---|---|---|
| 2.1 | Test RSS fetcher (feedparser) | ⬜ |
| 2.2 | Test consultant scraper (sitemap + newspaper4k) | ⬜ |
| 2.3 | Test Jina Reader fallback | ⬜ |
| 2.4 | Write Cronjob 1 prompt (research) | ⬜ |
| 2.5 | Create Cronjob 1: haider-research | ⬜ |
| 2.6 | Test research pipeline end-to-end | ⬜ |
| 2.7 | Verify Airtable populated with trends | ⬜ |

---

## Phase 3: Content Generation (30 min)

| # | Task | Status |
|---|---|---|
| 3.1 | Write article generation prompt with SEO+GEO | ⬜ |
| 3.2 | Write Instagram post prompt | ⬜ |
| 3.3 | Write LinkedIn post prompt | ⬜ |
| 3.4 | Write Facebook post prompt | ⬜ |
| 3.5 | Create Cronjob 2: haider-content-generate | ⬜ |
| 3.6 | Test article generation | ⬜ |
| 3.7 | Test social post generation (all 3 platforms) | ⬜ |
| 3.8 | Verify Airtable populated with drafts | ⬜ |

---

## Phase 4: Telegram Bot (30 min)

| # | Task | Status |
|---|---|---|
| 4.1 | Install python-telegram-bot | ⬜ |
| 4.2 | Write bot.py (command handlers) | ⬜ |
| 4.3 | Implement /digest | ⬜ |
| 4.4 | Implement /review | ⬜ |
| 4.5 | Implement /view <ID> | ⬜ |
| 4.6 | Implement /approve | ⬜ |
| 4.7 | Implement /edit | ⬜ |
| 4.8 | Implement /reject | ⬜ |
| 4.9 | Implement /write <N> | ⬜ |
| 4.10 | Implement /status | ⬜ |
| 4.11 | Deploy bot (webhook or polling) | ⬜ |
| 4.12 | Test all commands | ⬜ |

---

## Phase 5: Review Loop & Polish (20 min)

| # | Task | Status |
|---|---|---|
| 5.1 | Create Cronjob 3: haider-review-loop | ⬜ |
| 5.2 | Test edit regeneration flow | ⬜ |
| 5.3 | Test stale draft reminders | ⬜ |
| 5.4 | Verify Telegram notifications work | ⬜ |
| 5.5 | Create Cronjob 2 schedule (poll every 5 min) | ⬜ |

---

## Phase 6: Launch (10 min)

| # | Task | Status |
|---|---|---|
| 6.1 | Final end-to-end test | ⬜ |
| 6.2 | Set Cronjob 1 to daily 6 AM | ⬜ |
| 6.3 | Document how to add/remove sources | ⬜ |
| 6.4 | Document how to edit prompts | ⬜ |
| 6.5 | Document troubleshooting | ⬜ |

---

**Build Order Dependency Graph:**

```
Phase 0 (user keys)
  ↓
Phase 1 (Airtable)
  ↓
Phase 2 (Research) ──┐
  ↓                   │
Phase 3 (Content Gen) │  Phase 4 (Telegram Bot) ← parallel
  ↓                   │         ↓
  └───────────────────┴──→ Phase 5 (Review Loop)
                              ↓
                         Phase 6 (Launch)
```
