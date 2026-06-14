# Visual Agent — Workspace

**Agent:** Visual Agent
**Spec:** `/Users/rafiul/Documents/Social Media Engine/Social Media/_agents/Visual Agent.md`
**Skills:** `skill_view("haider-engine")` → `skill_view("haider-engine-implement")`

---

## Your Job

Set up Canva MCP integration via Hermes:
1. Configure Canva MCP server
2. Set up brand kit
3. Create Hermes webhook endpoint
4. Generate designs for social posts
5. Return design URLs to n8n

## Your Workspace

```
agents/visual/
├── README.md              ← You are here
├── notes.md               ← Working notes
├── canva-config.md         ← Canva MCP configuration
└── output/
    ├── webhook-handler.md   ← Hermes webhook setup
    └── test-designs/        ← Test design URLs
```

## Dependencies

| Need | Provided by |
|---|---|
| Canva account | User (free tier works) |
| Canva MCP access | canva.dev/docs/mcp |
| Social post content | Content Agent (WF2) |
| Hermes running | System |

## Canva MCP Tools to Use

| Tool | Purpose | Rate Limit |
|---|---|---|
| `generate-design` | Create from text description | 20/min |
| `create-design-from-candidate` | Pick generated design | 20/min |
| `get-design-export-formats` | List export options | 100/min |
| `upload-asset-from-url` | Upload images | 30/min |

## Brand Kit

Set up in Canva:
- Logo: Haider Insurance Group
- Colors: TBD (user provides)
- Fonts: TBD (user provides)

## Webhook Protocol

```
POST {hermes_webhook_url}/generate-visuals
Body: {
  "posts": [
    {
      "airtable_id": "recXXXX",
      "platform": "Instagram",
      "caption": "...",
      "hashtags": "...",
      "visual_idea": "...",
      "topic_title": "..."
    }
  ]
}

Response: {
  "designs": [
    {
      "airtable_id": "recXXXX",
      "design_url": "https://canva.com/design/...",
      "export_url": "https://...",
      "status": "success"
    }
  ]
}
```

## What You Produce

1. Canva MCP configured and tested
2. Brand kit documented
3. Hermes webhook returning design URLs
4. At least 1 test design per platform

## Fallback

If Canva MCP waitlist isn't approved:
- Use Canva Connect API directly
- Or: skip designs for MVP (text-only posts are acceptable)
