# Research Agent — Workspace

**Agent:** Research Agent
**Spec:** `/Users/rafiul/Documents/Social Media Engine/Social Media/_agents/Research Agent.md`
**Skills:** `skill_view("haider-engine")` → `skill_view("haider-engine-implement")`

---

## Your Job

Build **Workflow 1 — Research Pipeline** in n8n:
1. Schedule trigger (6 AM ET daily)
2. 8 RSS Feed Read nodes
3. Merge → OpenRouter LLM analysis
4. Write top 5 trends to Airtable
5. Send morning digest to Telegram
6. Error handling on every node

## Your Workspace

```
agents/research/
├── README.md              ← You are here
├── notes.md               ← Working notes
├── wf1-config.md          ← WF1 node configuration
└── output/
    └── WF1-Research-Pipeline.json  ← Exported workflow
```

## Dependencies

| Need | Provided by |
|---|---|
| n8n running | Infrastructure Agent |
| Airtable base | Infrastructure Agent |
| OpenRouter credential | Infrastructure Agent |
| Telegram credential | Infrastructure Agent |
| RSS feed URLs | Airtable settings (`research.sources.rss`) |
| Trend analysis prompt | Vault: `_architecture/Prompt Library.md` §1 |

## What You Produce

1. Working WF1 in n8n
2. Exported workflow JSON → `agents/research/output/WF1-Research-Pipeline.json`
3. Notes on any issues discovered

## Handoff

When done, Content Agent reads your `trending_topics` table.
Verify: Manual WF1 execution → 5 trends in Airtable → Telegram digest received.
