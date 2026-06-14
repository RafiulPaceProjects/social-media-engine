# Implementation Plan — Needs → Goals → Tasks

**Project:** Haider Insurance Content Engine
**Owner:** Haider Insurance Group (NYC, P&C + LAH)
**Methodology:** Needs → Goals → Tasks
**Total Build Time:** ~4 hours

---

## NEED 1: Automated Insurance Research

> **"I need to know what's happening in insurance — every day — without manually checking 20 websites."**

**Current State:** Manual. Inconsistent. Misses trends. No systematic source tracking.

**Target State:** Every morning by 6 AM, a digest of the top 5 most relevant insurance trends for a NYC P&C/LAH agency lands in Telegram. Zero human effort.

### Goal 1.1 — Daily Source Fetching Works

**Measurement:** Cronjob 1 runs at 6 AM ET. Pulls from 8 RSS feeds + 9 consultant sites. Returns 60-100 raw articles. Takes < 120 seconds.

| # | Task | Acceptance Criteria | Depends On |
|---|---|---|---|
| T1.1.1 | Test RSS feed fetching via feedparser | All 8 feeds return 3+ articles each. Total > 30 articles. Failing feeds are logged, not crashed. | OPENROUTER_KEY |
| T1.1.2 | Test consultant site scraping via sitemap + newspaper4k | 7 of 9 sites return 3+ clean article texts each. Blocked sites fall back to Jina Reader. | T1.1.1 |
| T1.1.3 | Test Jina Reader API fallback | Feed a URL to `r.jina.ai/{url}`. Returns clean markdown. Works for sites that block newspaper4k. | T1.1.2 |
| T1.1.4 | Write the combined fetcher script | Python script that runs all 3 methods (RSS, sitemap, Jina) and returns a single unified list of articles. | T1.1.3 |

### Goal 1.2 — Trend Analysis Works

**Measurement:** LLM analyzes 60+ articles and returns the top 5 most actionable trends as structured JSON with scores, categories, and summaries. Accuracy: user agrees with 4/5 picks.

| # | Task | Acceptance Criteria | Depends On |
|---|---|---|---|
| T1.2.1 | Test trend analysis prompt on 10-sample articles | LLM returns valid JSON with all required fields. Scores are reasonable (not all 10s). Categories are correct. | OPENROUTER_KEY |
| T1.2.2 | Test trend analysis on full 60-article batch | LLM handles large input. Returns exactly 5 results. No hallucinations (source URLs check out). | T1.1.4 |
| T1.2.3 | Write the analysis wrapper | Function: `analyze(articles) → top_5`. Handles JSON parsing errors, retries on bad output, falls back to simpler prompt. | T1.2.2 |

### Goal 1.3 — Trends Are Stored and Delivered

**Measurement:** Top 5 trends written to Airtable's `trending_topics` table with all fields populated. Telegram notification delivers morning digest. End-to-end completes in one cronjob run.

| # | Task | Acceptance Criteria | Depends On |
|---|---|---|---|
| T1.3.1 | Test Airtable write for trending topics | 5 records created. Status = "New". Date Found = now. Duplicate source_urls skipped. Rate limits handled. | AIRTABLE_KEY ✓ |
| T1.3.2 | Format Telegram morning digest message | Message shows: greeting, 5 trends with scores/sources/summaries, command instructions. Character count < 4096 (Telegram limit). | T1.2.3 |
| T1.3.3 | Create Cronjob 1: haider-research | Cronjob definition created. Schedule: `0 6 * * *` (6 AM ET). Deliver to: Telegram. Self-contained prompt includes all steps above. | T1.1.4, T1.2.3, T1.3.1 |
| T1.3.4 | End-to-end test: Cronjob 1 run | Manual run. Verify: 60+ articles fetched → top 5 in Airtable → Telegram notification received. Full cycle < 120 seconds. | T1.3.3 |

---

## NEED 2: Professional Content Generation

> **"I need website articles and social media posts that are SEO-optimized, rank in AI search results, and sound like an expert wrote them — without hiring writers."**

**Current State:** No consistent content. No SEO strategy. No social media presence. Competitors are publishing weekly.

**Target State:** From any trending topic, generate a 1000-1500 word SEO + GEO-optimized article + 3 platform-specific social posts (Instagram, LinkedIn, Facebook) in under 3 minutes. Output is review-ready.

### Goal 2.1 — Article Generation Works

**Measurement:** LLM generates a 1000-1500 word article that includes: SEO meta fields, H1/H2 structure, NYC geo-targeting, FAQ blocks, compliance disclaimer. User approves 3/4 articles without major rewrites.

| # | Task | Acceptance Criteria | Depends On |
|---|---|---|---|
| T2.1.1 | Test article generation prompt on 3 sample topics | All 3 articles: 1000-1500 words, valid JSON output, includes all required fields, "NYC" mentioned 3+ times, disclaimer present. | OPENROUTER_KEY |
| T2.1.2 | Test article generation on real trending topics from Airtable | Read topic from Airtable → generate article → verify SEO fields populated. Article passes compliance red-flag scan (no "guaranteed", "best rates", etc.). | T1.3.4, T2.1.1 |
| T2.1.3 | Write the article generation wrapper | Function: `generate_article(topic) → article_dict`. Handles: reading topic from Airtable, calling LLM, parsing JSON, handling failures. | T2.1.2 |
| T2.1.4 | Write to Airtable article_drafts table | Article draft created. All 15 fields populated. Status = "Ready for Review". Topic linked to source trend. | T2.1.3 |

### Goal 2.2 — Social Post Generation Works

**Measurement:** For a given topic, generate 3 platform-specific posts. Each has: appropriate length, platform-native tone, hashtags, visual idea (Instagram), engagement hook. User approves 3/4 sets without edits.

| # | Task | Acceptance Criteria | Depends On |
|---|---|---|---|
| T2.2.1 | Test Instagram post prompt | Caption 150-200 words. Has hook, visual idea, 8-10 hashtags. Matches IG storytelling style. | OPENROUTER_KEY |
| T2.2.2 | Test LinkedIn post prompt | Post 100-150 words. Professional tone. Ends with question. 3-5 hashtags. | OPENROUTER_KEY |
| T2.2.3 | Test Facebook post prompt | Post 80-120 words. Conversational. Local community voice. 3-4 hashtags. | OPENROUTER_KEY |
| T2.2.4 | Write the social generation wrapper | Function: `generate_social(topic, platform) → post_dict`. Runs appropriate prompt per platform. Handles JSON parsing. | T2.2.1-3 |
| T2.2.5 | Write all 3 posts to Airtable social_drafts table | 3 records created. Platform set correctly. Status = "Ready for Review". Topic linked. | T2.2.4 |

### Goal 2.3 — Content Generation Is Triggerable

**Measurement:** User sends `/write 2` on Telegram. Within 5 minutes, article + 3 social posts appear in Airtable with status "Ready for Review". User gets Telegram notification when done.

| # | Task | Acceptance Criteria | Depends On |
|---|---|---|---|
| T2.3.1 | Implement generation trigger mechanism | Telegram bot writes `content.generate_now` to Airtable settings. Cronjob 2 polls every 5 min, reads this field, processes, clears it. | T2.1.4, T2.2.5 |
| T2.3.2 | Create Cronjob 2: haider-content-generate | Cronjob definition created. Schedule: poll every 5 min. Self-contained prompt orchestrates: read trigger → generate article → generate 3 social posts → write to Airtable → notify Telegram → clear trigger. | T2.3.1 |
| T2.3.3 | End-to-end test: `/write` → content ready | User sends `/write 1`. Within 5 min: article + 3 posts in Airtable. Telegram notification received. Content quality acceptable. | T2.3.2 |

---

## NEED 3: Review and Approval Workflow

> **"I need to review content on my phone, approve with one tap, or request edits — without logging into a dashboard."**

**Current State:** If content exists at all, it's in email threads, Google Docs, or Slack. No structured review process.

**Target State:** All drafts appear in Telegram. Tap to view. Tap to approve. Type `/edit A2 "make it shorter"` to request changes. Edits regenerated automatically within 30 minutes.

### Goal 3.1 — Telegram Bot Handles All Review Commands

**Measurement:** Bot responds to 7 commands correctly. Each command reads/writes Airtable. Response time < 3 seconds per command. Bot runs 24/7.

| # | Task | Acceptance Criteria | Depends On |
|---|---|---|---|
| T3.1.1 | Set up Telegram bot project | Python venv created. `python-telegram-bot` installed. Bot token configured via `.env`. Bot starts without errors. | TELEGRAM_TOKEN |
| T3.1.2 | Implement `/start` and `/help` | `/start` returns welcome message with command list. `/help` returns full command reference. | T3.1.1 |
| T3.1.3 | Implement `/digest` | Reads Airtable `trending_topics` where Status="New" and Date Found=today. Returns formatted list with scores, sources, summaries. | T1.3.4, T3.1.1 |
| T3.1.4 | Implement `/review` | Reads Airtable `article_drafts` + `social_drafts` where Status="Ready for Review". Returns formatted list with IDs, titles, platforms. | T2.1.4, T3.1.1 |
| T3.1.5 | Implement `/view <ID>` | Reads single record from Airtable by ID. For articles: shows meta + body. For social: shows post_copy + hashtags + visual_ideas. | T3.1.4 |
| T3.1.6 | Implement `/approve <ID1> [ID2...]` | Updates Status → "Approved". Sets Approved At = now. Logs to activity_log. Confirms single or batch. | T3.1.4 |
| T3.1.7 | Implement `/edit <ID> <note>` | Updates Status → "Needs Edits". Sets Edit Note. Logs to activity_log. Confirms with note preview. | T3.1.4 |
| T3.1.8 | Implement `/reject <ID>` | Updates Status → "Rejected". Logs to activity_log. Confirms. | T3.1.4 |
| T3.1.9 | Implement `/write <N>` | Reads trending_topics, finds Nth by Relevance Score. Writes record ID to `content.generate_now`. Confirms with topic title. | T1.3.4, T3.1.1 |
| T3.1.10 | Implement `/status` | Counts drafts by status for current week. Returns: "X pending, Y approved, Z rejected this week." | T3.1.1 |
| T3.1.11 | Deploy bot | Bot runs on laptop (polling mode, dev) or VPS (webhook, prod). Processes commands. Survives Airtable errors gracefully. | T3.1.2-10 |
| T3.1.12 | Test all commands end-to-end | User sends each command. All return correct data. Errors are caught and reported (not crashes). | T3.1.11 |

### Goal 3.2 — Edit Regeneration Works

**Measurement:** When user requests edits, Cronjob 3 picks up the "Needs Edits" item within 30 minutes, regenerates the content per the edit note, resets status to "Ready for Review", and notifies user.

| # | Task | Acceptance Criteria | Depends On |
|---|---|---|---|
| T3.2.1 | Test edit regeneration prompt | LLM receives original + edit note. Returns revised content. Only changes what was requested. Quality acceptable. | OPENROUTER_KEY |
| T3.2.2 | Create Cronjob 3: haider-review-loop | Cronjob definition created. Schedule: every 30 min. Checks for "Needs Edits" items → regenerates → updates → notifies. Checks for stale "Ready for Review" > 48h → reminds. | T3.2.1 |
| T3.2.3 | End-to-end test: edit → regenerate → approve | User sends `/edit A2 "shorter intro"`. Within 30 min: revised article appears. Status back to "Ready for Review". User approves. | T3.2.2, T3.1.7 |

---

## NEED 4: Reliability and Self-Healing

> **"I need this to run without me babysitting it. If something breaks, it should fix itself or at least not crash the whole pipeline."**

**Current State:** N/A (no system exists).

**Target State:** Individual source failures don't block the pipeline. LLM errors are retried. Airtable rate limits are handled. Crashes don't lose data.

### Goal 4.1 — Graceful Failure Handling

**Measurement:** System survives: 3 failed RSS feeds, 2 blocked consultant sites, 1 LLM timeout, 1 Airtable rate limit — all in the same run — and still delivers partial results.

| # | Task | Acceptance Criteria | Depends On |
|---|---|---|---|
| T4.1.1 | Implement per-source error isolation | Each RSS feed and consultant site is fetched independently. One failure doesn't stop others. Failed sources are logged, not crashed. | T1.1.4 |
| T4.1.2 | Implement LLM retry | If LLM returns bad JSON: retry once with stricter prompt. If timeout: retry with shorter prompt. If both fail: use partial results or skip. | T1.2.3 |
| T4.1.3 | Implement Airtable rate limit handling | If 429: wait 5 seconds, retry up to 3 times. If still fails: log and skip. Next cron run picks up. | T1.3.1 |
| T4.1.4 | Add activity_log for all errors | Every error writes to activity_log with: timestamp, error type, source, action taken. Enables debugging without reading cronjob output. | T4.1.1-3 |
| T4.1.5 | Test failure scenarios | Intentionally break 3 feeds, block 2 sites, trigger rate limit. Verify: pipeline still runs, partial results delivered, errors logged. | T4.1.1-4 |

### Goal 4.2 — Idempotent and Stateless

**Measurement:** Running the same cronjob twice (same day) doesn't create duplicate records. System state fully recoverable from Airtable alone.

| # | Task | Acceptance Criteria | Depends On |
|---|---|---|---|
| T4.2.1 | Implement duplicate detection | Before inserting trending topic: check if source_url already exists in today's records. If yes: skip. | T1.3.1 |
| T4.2.2 | Verify state recovery | Delete all Airtable records. Run Cronjob 1 → records recreated. Delete Telegram bot and restart → works immediately (state in Airtable). | T1.3.4, T3.1.11 |

---

## NEED 5: User Peace of Mind

> **"I need to trust that the content is compliant, on-brand, and won't get me in trouble with regulators."**

**Current State:** No content = no compliance risk. But also no market presence.

**Target State:** Every piece of content includes required disclaimers. High-risk language is flagged. User always reviews before publishing (no auto-post without approval).

### Goal 5.1 — Compliance Is Built In

**Measurement:** 100% of generated articles include the standard insurance disclaimer. 0 articles contain flagged language ("guaranteed", "best rates", "free insurance", investment or medical advice).

| # | Task | Acceptance Criteria | Depends On |
|---|---|---|---|
| T5.1.1 | Verify disclaimer in prompt template | Prompt explicitly requires disclaimer. Test: generate 5 articles. All 5 include disclaimer at the bottom. | T2.1.1 |
| T5.1.2 | Add compliance red-flag check | Post-generation scan for flagged terms. If found: log warning in activity_log. Optionally: auto-insert replacement text. | T2.1.3 |
| T5.1.3 | Verify no auto-publish | System never publishes without user approval. Article moves from "Ready for Review" → "Approved" → user manually publishes. No automatic "Published" status. | T2.1.4 |

---

## NEED 6: Extensibility

> **"I need to be able to add new sources, change prompts, and adjust the system without rewriting code."**

**Current State:** N/A (system not yet built).

**Target State:** Adding a new RSS feed is a 2-minute Airtable settings change. Tweaking an article prompt is editing one document. No code changes needed for routine operations.

### Goal 6.1 — Configuration Lives in Airtable

**Measurement:** All adjustable parameters (sources, model choices, tone, word limits) are in the Airtable `settings` table. Changing a value there changes system behavior on the next cron run.

| # | Task | Acceptance Criteria | Depends On |
|---|---|---|---|
| T6.1.1 | Seed settings table with all config keys | All documented settings populated: model names, source URLs, thresholds, tone. | T1.1.4 |
| T6.1.2 | Cronjobs read settings at runtime | Cronjob 1 reads `research.sources.rss` and `research.sources.consultant` before fetching. Cronjob 2 reads model settings before calling LLM. | T1.3.3, T2.3.2 |
| T6.1.3 | Document the "add a source" workflow | Step-by-step in README: open Airtable → go to settings → find `research.sources.rss` → add URL → save. Next cron run picks it up. | T6.1.1 |
| T6.1.4 | Document the "edit a prompt" workflow | Step-by-step: open vault → `_architecture/Prompt Library.md` → edit prompt → update cronjob prompt in Hermes. | T6.1.1 |

---

## Dependency Map

```
NEED 1: Research ─────────────────────┐
  G1.1 Source Fetching                │
  G1.2 Trend Analysis                 │
  G1.3 Storage & Delivery             │
                                      │
NEED 2: Content Generation ──────────┤
  G2.1 Article Generation             │
  G2.2 Social Post Generation         │
  G2.3 Triggerable                    │
                                      │
NEED 3: Review Workflow ─────────────┤
  G3.1 Telegram Bot (parallel)        │
  G3.2 Edit Regeneration              │
                                      │
NEED 4: Reliability ─────────────────┤
  G4.1 Failure Handling (woven in)    │
  G4.2 Idempotency                    │
                                      │
NEED 5: Compliance ──────────────────┤
  G5.1 Built-in Compliance            │
                                      │
NEED 6: Extensibility ───────────────┘
  G6.1 Airtable Config
```

---

## Immediate Next Action

**Before any build task can start, the user must provide:**

| Prerequisite | Where to Get | Time |
|---|---|---|
| `OPENROUTER_API_KEY` | openrouter.ai → sign up → API Keys | 2 min |
| `TELEGRAM_BOT_TOKEN` | Telegram → @BotFather → /newbot → "HaiderContent" | 2 min |

Once both are ready, we begin with Task T1.1.1 (test RSS fetching).
