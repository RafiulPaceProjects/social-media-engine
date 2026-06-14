# Telegram Agent — Workspace

**Agent:** Telegram Agent
**Spec:** `/Users/rafiul/Documents/Social Media Engine/Social Media/_agents/Telegram Agent.md`
**Skills:** `skill_view("haider-engine")` → `skill_view("haider-engine-implement")`

---

## Your Job

Build **Workflow 3 — Telegram Bot** in n8n:
1. Telegram Trigger (webhook)
2. Switch router for 10 commands
3. /start, /help — welcome
4. /digest — today's trends
5. /review — pending drafts
6. /view <ID> — full content
7. /approve, /edit, /reject — status management
8. /write <N> — trigger content generation
9. /status — pipeline overview

## Your Workspace

```
agents/telegram/
├── README.md              ← You are here
├── notes.md               ← Working notes
├── commands.md             ← Command specifications
└── output/
    ├── WF3-Telegram-Bot.json  ← Exported workflow
    └── test-results.md        ← Command test results
```

## Dependencies

| Need | Provided by |
|---|---|
| n8n running | Infrastructure Agent |
| Telegram credential | Infrastructure Agent |
| Airtable base with schema | Infrastructure Agent |
| Trending topics exist | Research Agent (WF1) |
| Content generator ready | Content Agent (WF2) — for /write command |

## Commands to Implement

| Command | Airtable Operation | Route |
|---|---|---|
| /start | None | 1 |
| /help | None | 2 |
| /digest | Search trending_topics | 3 |
| /review | Search article_drafts + social_drafts | 4 |
| /view A{id} | Get article_drafts | 5 |
| /view S{id} | Get social_drafts | 5 |
| /approve {ids} | Update status + log | 6 |
| /edit {id} {note} | Update status + note + log | 7 |
| /reject {id} | Update status + log | 8 |
| /write {n} | Set content.generate_now | 9 |
| /status | Count by status | 10 |
| default | — | Fallback |

## What You Produce

1. Working WF3 in n8n
2. All 10 commands tested with real data
3. Exported workflow → `agents/telegram/output/WF3-Telegram-Bot.json`

## Handoff

When done, the entire system is usable by the end user.
Verify: Send all 10 commands from Telegram. All respond correctly.
