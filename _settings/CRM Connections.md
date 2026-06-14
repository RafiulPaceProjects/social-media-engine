# API Keys & Connections Registry

**DO NOT STORE SECRETS HERE.** This document tracks what APIs are connected and where credentials live.

---

## Active Connections

| Service | Purpose | Key Location | Status |
|---|---|---|---|
| **Airtable** | Primary database | `~/.hermes/.env` → `AIRTABLE_API_KEY` | ✅ Connected |
| **OpenRouter** | LLM aggregation | `~/.hermes/.env` → `OPENROUTER_API_KEY` | ⬜ Pending |
| **Telegram Bot** | User interface | `~/.hermes/.env` → `TELEGRAM_BOT_TOKEN` | ⬜ Pending |

---

## Optional / Future

| Service | Purpose | Key Location | Status |
|---|---|---|---|
| **X/Twitter API** | Social research | `~/.xurl` (OAuth) | ⬜ Optional |
| **Jina Reader** | Web scraping fallback | No key needed (free tier) | ✅ Available |
| **Firecrawl** | Advanced web scraping | TBD | ⬜ Not needed yet |

---

## Airtable Details

- **Base Name:** Haider Content Engine
- **Base ID:** (to be set after creation)
- **API Endpoint:** `https://api.airtable.com/v0/{BASE_ID}/{TABLE}`
- **Token scopes:** `data.records:read`, `data.records:write`, `schema.bases:read`

---

## GoHighLevel Integration (Future)

- **Location ID:** 2gey7jjJP4Owp7CJll6b
- **PIT:** Stored in macOS Keychain (service: `Hermes GoHighLevel PIT`)
- **Plan:** v2 — auto-publish approved content to GHL website/blog

---

## Environment Variables (for bot.py)

```bash
# /opt/haider-content-bot/.env (or wherever the bot runs)

AIRTABLE_API_KEY=pat...
AIRTABLE_BASE_ID=app...
TELEGRAM_BOT_TOKEN=123456:ABCdef...
OPENROUTER_API_KEY=sk-or-v1-...
```

---

## Rotation Schedule

- No keys require rotation (all PAT/API key based)
- If a key is compromised: revoke from provider dashboard, update `.env`, restart services
