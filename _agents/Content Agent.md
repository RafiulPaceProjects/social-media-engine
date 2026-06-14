# Content Agent — Specification

**Role:** Build Workflow 2 — Content Generation. Takes a trending topic and produces: 1 SEO/GEO article + 3 platform-specific social posts with Canva designs.

**Order:** Third agent (after Research and Telegram are ready)
**Depends on:** Infrastructure Agent + Research Agent (needs Airtable with trending topics) + Telegram Agent (receives trigger via webhook or Airtable polling)

---

## Goals

1. Workflow 2 built in n8n
2. Accepts trigger: Airtable `settings.content.generate_now` or webhook
3. Reads trending topic from Airtable
4. Generates 4 pieces of content via OpenRouter
5. Calls Hermes for Canva visual generation
6. Writes all drafts to Airtable with status "Ready for Review"
7. Sends completion notification via Telegram

---

## Before Starting

Read:
1. [[Prompt Library]] — Sections 2-5 (all content prompts)
2. [[Data Model]] — article_drafts and social_drafts tables
3. [[Visual Agent]] — how Canva MCP integration works
4. [[System Design]] — Workflow 2 architecture

---

## Tasks

### T1: Create Workflow 2

New Workflow → Name: "WF2 - Content Generation"

### T2: Set Up Trigger

**Option A — Webhook (if n8n has public URL):**

```
Node: Webhook
  Method: POST
  Path: /generate-content
  → n8n gives you a URL like https://your-n8n.com/webhook/generate-content
  Telegram Agent calls this URL from /write command
```

**Option B — Airtable Polling (if no public URL):**

```
Node: Schedule Trigger
  Interval: Every 5 minutes

Node: Airtable Search
  Table: settings
  Filter: {Key}="content.generate_now"
  
Node: IF
  Condition: Value is not empty
  → Continue to Step 3
  → Else: Stop
```

**Acceptance:** Trigger fires correctly. Topic record ID extracted.

### T3: Get Trending Topic

```
Node: Airtable Search
  Table: trending_topics
  Filter: RECORD_ID()="{{ topic_id_or_from_generate_now }}"
  (Use the recorded topic ID from settings or webhook payload)

Node: Set → "Topic Data"
  Keep relevant fields: title, summary, source_url, article_preview, keywords, category
```

### T4: Generate Website Article

```
Node: HTTP Request → "Generate Article"
  Method: POST
  URL: https://openrouter.ai/api/v1/chat/completions
  Headers:
    Authorization: Bearer {{ $credentials.openrouter.apiKey }}
    Content-Type: application/json
  
  Body:
  {
    "model": "anthropic/claude-sonnet-4",
    "messages": [
      {
        "role": "system",
        "content": "You are a senior insurance content writer at Haider Insurance Group, a P&C and LAH agency in NYC. Write SEO + GEO optimized articles. Include FAQ blocks, conversational headers, compliance disclaimer."
      },
      {
        "role": "user",
        "content": "Write article about: {{ topic_title }}\nContext: {{ topic_summary }}\nSource: {{ topic_source_url }}\n\nFull prompt from Prompt Library Section 2."
      }
    ],
    "temperature": 0.7,
    "max_tokens": 4000,
    "response_format": {"type": "json_object"}
  }

Node: Code → "Parse Article JSON"
  Extract: title, slug, meta_title, meta_description, seo_keywords, geo_keywords, body, word_count
```

**Acceptance:** Article returns valid JSON with all fields. 1000-1500 words. Disclaimer present.

### T5: Generate Social Posts (Parallel)

Run 3 HTTP Request nodes IN PARALLEL (connect all 3 to the same previous node):

```
Node: HTTP Request → "Generate Instagram Post"
  Model: "deepseek/deepseek-chat"
  Prompt: Prompt Library Section 3
  → Parse JSON: caption, visual_idea, hashtags

Node: HTTP Request → "Generate LinkedIn Post"  
  Model: "deepseek/deepseek-chat"
  Prompt: Prompt Library Section 4
  → Parse JSON: caption, hashtags

Node: HTTP Request → "Generate Facebook Post"
  Model: "deepseek/deepseek-chat"
  Prompt: Prompt Library Section 5
  → Parse JSON: caption, hashtags
```

**Acceptance:** All 3 return valid JSON. Platform-specific tone correct. Hashtags present.

### T6: Write Content to Airtable

```
Node: Airtable Create → "Save Article"
  Table: article_drafts
  Fields: {
    Title, Topic (linked), Slug, Meta Title, Meta Description,
    SEO Keywords, GEO Keywords, Body, Word Count, Has FAQ (true),
    Status: "Ready for Review", Created At: {{ $now }}
  }

Node: Airtable Create → "Save Instagram"
  Table: social_drafts
  Fields: {
    Caption Preview: first 100 chars, Topic (linked),
    Platform: "Instagram", Post Copy, Visual Ideas, Hashtags,
    Status: "Ready for Review", Created At: {{ $now }}
  }

Node: Airtable Create → "Save LinkedIn" → same pattern
Node: Airtable Create → "Save Facebook" → same pattern

Node: Airtable Update → "Mark Topic Used"
  Table: trending_topics
  Record ID: {{ topic_id }}
  Status: "Used"
```

**Acceptance:** 4 records created. All fields populated. Topic marked Used.

### T7: Call Hermes for Canva Visuals

```
Node: HTTP Request → "Generate Canva Designs"
  Method: POST
  URL: {Hermes webhook URL for visual generation}
  
  Body:
  {
    "posts": [
      {
        "airtable_id": "{{ instagram_record_id }}",
        "platform": "Instagram",
        "caption": "{{ ig_caption }}",
        "hashtags": "{{ ig_hashtags }}",
        "visual_idea": "{{ ig_visual_idea }}",
        "topic_title": "{{ topic_title }}"
      },
      {
        "airtable_id": "{{ linkedin_record_id }}",
        "platform": "LinkedIn",
        "caption": "{{ li_caption }}",
        "hashtags": "{{ li_hashtags }}",
        "topic_title": "{{ topic_title }}"
      },
      {
        "airtable_id": "{{ facebook_record_id }}",
        "platform": "Facebook",
        "caption": "{{ fb_caption }}",
        "hashtags": "{{ fb_hashtags }}",
        "topic_title": "{{ topic_title }}"
      }
    ]
  }
  
  Options:
    Timeout: 120 seconds (Canva generation takes time)
    Error Handling: Continue on error (designs are optional)
```

**Acceptance:** Hermes responds with design URLs for each post.

### T8: Store Design URLs

```
Node: Airtable Update → "Update Instagram Design URL"
  Table: social_drafts
  Record ID: {{ ig_id }}
  Fields: { Design URL: {{ response.instagram_design_url }} }

...repeat for LinkedIn and Facebook...
```

### T9: Send Completion Notification

```
Node: Telegram Send → "Content Ready"
  Text:
  ✅ Content generated from: "{topic_title}"
  
  📄 {article_title} — {word_count} words
  📸 Instagram post with design
  💼 LinkedIn post with design
  👥 Facebook post with design
  
  All drafts ready for review. Type /review to see them.
```

### T10: Error Handling

```
IF article generation fails:
  → Log to activity_log
  → Telegram: "❌ Article generation failed. Trying social posts only..."
  → Continue with social posts

IF Canva fails:
  → Log warning
  → Continue without designs (text-only posts are fine)
  → Telegram: "Content ready (designs will follow later)"

IF Airtable write fails:
  → Retry once
  → Log error
  → Continue with what was saved
```

### T11: Clean Up

```
Node: Airtable Update
  Table: settings
  Key: content.generate_now
  Value: "" (clear the trigger)
```

**Acceptance:** Trigger cleared. Ready for next /write command.

### T12: Test End-to-End

```
1. Have Research Agent run first (to have trending topics in Airtable)
2. Set content.generate_now to a topic ID
3. Manual execution of Workflow 2
4. Verify:
   - Article 1000-1500 words, SEO fields, FAQ, disclaimer
   - Instagram 150-200 words, 8-10 hashtags, visual idea
   - LinkedIn 100-150 words, 3-5 hashtags
   - Facebook 80-120 words, 3-4 hashtags
   - All in Airtable with status "Ready for Review"
   - Canva design URLs in social_drafts (if Visual Agent is ready)
   - Telegram notification received
   - Trigger cleared
```

---

## Handoff Artifacts

1. ✅ Workflow 2 active in n8n ("WF2 - Content Generation")
2. ✅ Triggered by webhook or Airtable polling
3. ✅ Article generation working (all SEO/GEO fields)
4. ✅ Social post generation working (all 3 platforms)
5. ✅ Canva integration working (or noted as "pending Visual Agent")
6. ✅ Airtable writes working
7. ✅ Telegram notification working
8. ✅ Error handling tested

---

**Estimated time:** 40 minutes (without Canva) / 50 minutes (with Canva)
**Depends on:** Research Agent (Airtable populated) + Telegram Agent (notification)
**Parallel with:** Visual Agent (for Canva MCP setup)
**Next agent:** PM Agent (integration testing)
