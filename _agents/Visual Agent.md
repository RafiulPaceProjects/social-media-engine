# Visual Agent — Specification

**Role:** Canva MCP integration + Hermes webhook. When Content Agent generates text posts, this agent creates actual branded images via Canva's MCP server.

**Order:** Fourth agent (parallel with Content Agent)
**Depends on:** Infrastructure Agent + Canva MCP access

---

## Goals

1. Canva MCP server configured on Hermes
2. Brand kit set up in Canva (colors, fonts, logo)
3. Webhook endpoint receives posts from Content Agent
4. Generates Canva designs for Instagram, LinkedIn, Facebook
5. Returns design URLs and export URLs
6. Fails gracefully — text-only posts are acceptable

---

## Prerequisites

| Need | How to get |
|---|---|
| Canva account | User's existing account (free tier works) |
| Canva MCP access | If using existing AI tool (Claude/ChatGPT): already available. If custom: waitlist at canva.dev/docs/mcp |
| Brand kit | Set up once in Canva: logo, colors (#hex), fonts |
| Hermes MCP config | `~/.hermes/config.yaml` → mcp section |

---

## Before Starting

Read:
1. Canva MCP docs: https://www.canva.dev/docs/mcp/
2. [[System Design]] — Canva integration section
3. [[Data Model]] — social_drafts table (Design URL field)

---

## Tasks

### T1: Verify Canva MCP Access

**If using Hermes directly:**

The Canva MCP server endpoint is provided by Canva. For AI tools that already have connectors (Claude, ChatGPT, Codex), the MCP is pre-configured.

Check if Hermes can access Canva MCP:
1. Look at Hermes config.yaml for MCP server configurations
2. Try: `canva-mcp` server URL (provided by Canva after waitlist approval)
3. Alternative: Use the Roentek/Canva_AI_Design_Framework template which has pre-configured MCP settings

**Acceptance:** Canva MCP tools appear in available tools list.

### T2: Set Up Brand Kit (One-Time)

In Canva web app:
1. Go to Brand → Brand Kit
2. Upload logo
3. Set brand colors (primary, secondary, accent)
4. Set fonts (heading + body)

Share brand kit ID with this agent.

**Acceptance:** Brand kit ID documented in `_settings/CRM Connections.md`.

### T3: Build Hermes Webhook Handler

Create a Hermes endpoint that receives content and generates designs:

```
Webhook receives:
{
  "posts": [
    {
      "airtable_id": "recXXXX",
      "platform": "Instagram",
      "caption": "Cyber insurance just got cheaper...",
      "hashtags": "#NYCBusiness #InsuranceNYC...",
      "visual_idea": "Carousel: 3 slides about premium cuts",
      "topic_title": "Cyber Insurance Premiums Drop 12% in 2026"
    },
    {...}, {...}
  ]
}
```

### T4: Generate Canva Designs

For each post, call Canva MCP tools:

```
Step 1: generate-design
  Description: "{platform} post for Haider Insurance Group about {topic_title}. {visual_idea}. Professional insurance brand style. NYC-focused."
  Width: {platform_specific_size}
  Height: {platform_specific_size}

Platform sizes:
  Instagram: 1080 x 1080 (square) or 1080 x 1920 (story)
  LinkedIn: 1200 x 627 (article share)
  Facebook: 1200 x 630 (link share)

→ Returns: {designCandidates: [{designId, previewUrl}, ...]}

Step 2: create-design-from-candidate
  designId: {selected_design_id}
  candidateIndex: 0
  title: "{platform} - {topic_title}"

→ Returns: {designId: "DAF...", designUrl: "https://canva.com/design/DAF..."}

Step 3: If text needs to be added:
  (Canva MCP may auto-populate from description. If not, use design editing tools.)

Step 4: get-design-export-formats
  designId: "DAF..."

Step 5: Export (via Canva MCP or standard Canva API)
  Format: PNG
  → Returns: export URL

Final return: {
  design_url: "https://canva.com/design/DAF...",
  export_url: "https://canva.com/export/...",
  preview_url: "https://canva.com/preview/..."
}
```

**Acceptance:** For a test post, generates an actual Canva design with correct branding.

### T5: Return Design URLs to n8n

```
Response format:
{
  "designs": [
    {
      "airtable_id": "recXXXX",
      "platform": "Instagram",
      "design_url": "https://canva.com/design/DAF...",
      "export_url": "https://...",
      "status": "success"
    },
    {...}
  ],
  "failed": [] // any posts that couldn't be designed
}
```

n8n Content Agent receives this and writes URLs to Airtable.

**Acceptance:** n8n receives valid JSON response. Design URLs are correct.

### T6: Error Handling

```
Canva API error:
  → Log error
  → Return {status: "failed", error: "Canva API unavailable"}
  → n8n continues without designs

Partial success:
  → Return what succeeded, list what failed
  → n8n stores URLs for successful ones, notes failures

Rate limit (20 req/min for generate-design):
  → Batch posts if needed
  → Space requests by 3-5 seconds
```

### T7: Test End-to-End

```
1. Send a test post payload to the Hermes webhook
2. Verify: Canva design created
3. Verify: Brand kit applied (colors, logo)
4. Verify: Export URL generated
5. Verify: Response format matches what n8n expects
6. Verify: Error cases handled gracefully
```

---

## Canva MCP Tools Reference (Key Ones)

| Tool | Rate Limit | Purpose |
|---|---|---|
| `generate-design` | 20/min | Create design from text description |
| `create-design-from-candidate` | 20/min | Pick a generated design |
| `get-design-export-formats` | 100/min | List export options |
| `upload-asset-from-url` | 30/min | Upload images to Canva |
| `get-design` | 100/min | Get design details |
| `search-designs` | 100/min | Find existing designs |

---

## Alternative: Canva REST API (if MCP not available)

If Canva MCP waitlist isn't approved, fall back to Canva Connect API:

```
POST https://api.canva.com/v1/designs
Headers: Authorization: Bearer {CANVA_ACCESS_TOKEN}
Body: {
  design_type: {type: "social_media"},
  title: "Instagram - {topic}"
}
```

This is more manual (requires API app registration) but works without MCP.

---

## Handoff Artifacts

1. ✅ Canva MCP (or REST API) configured and accessible
2. ✅ Brand kit ID documented
3. ✅ Hermes webhook returns design URLs
4. ✅ Test design generated successfully
5. ✅ Error handling tested (API down, rate limits)
6. ✅ Vault updated with Canva setup instructions

---

**Estimated time:** 30 minutes (MCP) / 45 minutes (REST API)
**Depends on:** Infrastructure Agent (credentials)
**Parallel with:** Content Agent
**Note:** This agent is optional for MVP. Text-only posts work fine. Canva designs are the upgrade.
