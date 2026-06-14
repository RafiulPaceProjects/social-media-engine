# Decisions Log

Every architectural decision that changes the system's direction.

---

## D-001: Use Hermes Cronjobs Instead of Custom Backend

**Date:** June 15, 2026
**Decision:** All intelligence runs as Hermes cronjob prompts. No FastAPI/Flask server.
**Alternatives:** Build custom Python backend; use n8n workflow engine
**Why:** Zero infrastructure. Self-healing (agent can adapt on failure). No deployment pipeline. Cronjobs are the native Hermes primitive.
**Trade-off:** Less control over execution timing. Cronjobs can't be webhook-triggered directly (we solve with Airtable polling).

---

## D-002: Airtable as Primary Database

**Date:** June 15, 2026
**Decision:** All state in Airtable. No PostgreSQL/Supabase.
**Alternatives:** Supabase (Postgres with pgvector), SQLite
**Why:** User can browse/edit in browser. Free tier. No migration scripts. Flexible schema changes without ALTER TABLE. n8n and many tools have native Airtable integration.
**Trade-off:** 5 req/sec rate limit. 100 records per request. Not suitable for high-frequency operations. Acceptable for our volume (5 trends/day, ~4 drafts/day).

---

## D-003: Telegram as Sole UI

**Date:** June 15, 2026
**Decision:** No web dashboard. All user interaction via Telegram bot.
**Alternatives:** Next.js dashboard, n8n web UI
**Why:** User is always on phone. Zero frontend to build. Telegram handles formatting, notifications, and the "read at a glance" experience naturally.
**Trade-off:** Limited formatting (no rich text editor). User must learn commands. Acceptable — the commands are simple and the bot provides guidance.

---

## D-004: OpenRouter for Multi-Model Routing

**Date:** June 15, 2026
**Decision:** One API key → route to cheapest model per task.
**Alternatives:** Direct DeepSeek; direct OpenAI; single provider
**Why:** Trend analysis ($0.001/run with DeepSeek V3) should not cost the same as article writing ($0.02 with Claude Sonnet 4). OpenRouter lets us pick per-task. Also provides automatic failover if a provider goes down.
**Trade-off:** Slightly more complex API calls (model prefix). Worth it for 40-60% cost reduction.

---

## D-005: Stateless Telegram Bot

**Date:** June 15, 2026
**Decision:** Bot is pure I/O. No state. No LLM calls. No scraping. Just reads/writes Airtable.
**Alternatives:** Stateful bot with Redis/database; bot that calls LLM directly
**Why:** If bot crashes, restart it. All state is in Airtable. Hermes cronjobs do the thinking. Bot just pipes commands to Airtable. ~80 lines of code.
**Trade-off:** Bot can't respond instantly to complex commands (waits for cronjob to process). Acceptable — user is told "generating, you'll be notified."

---

## D-006: Airtable Polling for Cronjob Triggering

**Date:** June 15, 2026
**Decision:** Cronjob 2 polls Airtable settings table every 5 minutes for generation requests. Bot writes request → cronjob picks up → processes → clears.
**Alternatives:** Webhook-triggered cronjob; direct API call
**Why:** Hermes cronjobs are schedule-based, not event-based. 5-minute polling ensures content is generated within a few minutes of user request. Acceptable latency for writing task.
**Trade-off:** Up to 5-minute delay between `/write` and generation start. Acceptable — generation itself takes 1-2 minutes.
