# Content Agent — Workspace

**Agent:** Content Agent
**Spec:** `/Users/rafiul/Documents/Social Media Engine/Social Media/_agents/Content Agent.md`
**Skills:** `skill_view("haider-engine")` → `skill_view("haider-engine-implement")`

---

## Your Job

Build **Workflow 2 — Content Generation** in n8n:
1. Trigger (webhook or Airtable polling)
2. Read trending topic from Airtable
3. Generate article via OpenRouter (Claude Sonnet 4)
4. Generate Instagram, LinkedIn, Facebook posts (DeepSeek V3)
5. Write all drafts to Airtable
6. Call Hermes for Canva visual generation
7. Send completion notification via Telegram

## Your Workspace

```
agents/content/
├── README.md              ← You are here
├── notes.md               ← Working notes
├── prompts.md             ← Prompt copies for reference
└── output/
    ├── WF2-Content-Generation.json  ← Exported workflow
    └── test-results.md              ← Test output
```

## Dependencies

| Need | Provided by |
|---|---|
| Trending topics in Airtable | Research Agent (WF1) |
| Telegram trigger working | Telegram Agent (WF3) |
| Canva MCP ready | Visual Agent |
| Article prompt | Vault: `_architecture/Prompt Library.md` §2 |
| Social prompts | Vault: `_architecture/Prompt Library.md` §3-5 |

## What You Produce

1. Working WF2 in n8n
2. Exported workflow → `agents/content/output/WF2-Content-Generation.json`
3. At least 1 successful test run with real content

## Handoff

When done, Telegram Agent's `/write` command triggers your workflow.
Verify: Set `content.generate_now` → article + 3 posts in Airtable → designs in Canva → Telegram notified.
