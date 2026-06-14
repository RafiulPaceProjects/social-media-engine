# Test Cases

Manual and automated test scenarios for the content engine.

---

## Research Pipeline Tests

### RT-01: RSS Feed Fetch
- **Given:** 8 RSS feeds configured in settings
- **When:** Cronjob 1 runs
- **Then:** All 8 feeds return articles. At least 3 articles per feed. Total > 30 articles.
- **Fallback:** If a feed returns 0, it's logged and skipped. Minimum 2 feeds must succeed.

### RT-02: Consultant Site Scraping
- **Given:** 9 consultant URLs configured
- **When:** Cronjob 1 runs the sitemap scraper
- **Then:** At least 6 of 9 return articles. Each returns 3-5 clean article texts.
- **Fallback:** Failed sites try Jina Reader. If both fail, skip.

### RT-03: Trend Analysis Quality
- **Given:** 60+ articles from Step 1
- **When:** LLM analyzes for top 5 trends
- **Then:** Returns valid JSON with all fields. Relevance scores 1-10. Categories valid.
- **Edge:** If LLM returns fewer than 3, log warning. If 0, alert user.

### RT-04: Airtable Write
- **Given:** 5 trend objects
- **When:** Written to trending_topics table
- **Then:** All 5 records created. Status = "New". Date Found = now.
- **Edge:** Duplicate source_url → skip. Rate limit → retry.

---

## Content Generation Tests

### CT-01: Article Generation
- **Given:** A trending topic with summary and source context
- **When:** Cronjob 2 generates an article
- **Then:** Article is 1000-1500 words. Has H1, H2s, FAQ section, meta fields. 
  Includes "NYC" or "New York" at least 3 times. Has disclaimer.

### CT-02: Instagram Post
- **Given:** Same topic
- **When:** Instagram post generated
- **Then:** 150-200 word caption. 8-10 hashtags. Visual idea included. Has hook.

### CT-03: LinkedIn Post
- **Given:** Same topic
- **When:** LinkedIn post generated
- **Then:** 100-150 words. Professional tone. Ends with question. 3-5 hashtags.

### CT-04: Facebook Post
- **Given:** Same topic
- **When:** Facebook post generated
- **Then:** 80-120 words. Conversational tone. Call to action. 3-4 hashtags.

### CT-05: All Write to Airtable
- **Given:** Article + 3 social posts
- **When:** Written to Airtable
- **Then:** 1 article_draft + 3 social_drafts created. All Status = "Ready for Review".
  Trending topic Status → "Used".

---

## Telegram Bot Tests

### BT-01: /digest
- **When:** User sends /digest
- **Then:** Bot returns today's trending topics from Airtable. Sorted by score.

### BT-02: /review
- **When:** User sends /review
- **Then:** Bot returns all pending drafts (Status = "Ready for Review").

### BT-03: /view
- **When:** User sends /view A2 or /view S4
- **Then:** Bot returns full draft content with meta fields.

### BT-04: /approve
- **When:** User sends /approve A2
- **Then:** Status → "Approved". Logged.

### BT-05: /approve batch
- **When:** User sends /approve A2 S4 S5 S6
- **Then:** All 4 approved. Confirmed.

### BT-06: /edit
- **When:** User sends /edit A2 "add section on NYC rates"
- **Then:** Status → "Needs Edits". Edit Note set. Logged.

### BT-07: /reject
- **When:** User sends /reject S4
- **Then:** Status → "Rejected". Logged.

### BT-08: /write
- **When:** User sends /write 2
- **Then:** Bot finds 2nd highest-scored topic. Sets content.generate_now. Confirms.
  Within 5 min, Cronjob 2 picks up and generates.

---

## Review Loop Tests

### RL-01: Edit Regeneration
- **Given:** Article with Status = "Needs Edits" and Edit Note set
- **When:** Cronjob 3 runs
- **Then:** Article is regenerated. New Status = "Ready for Review". Edit Note cleared.

### RL-02: Stale Draft Reminder
- **Given:** Draft with Status = "Ready for Review" and Created At > 48h ago
- **When:** Cronjob 3 runs
- **Then:** Telegram notification sent: "You have drafts waiting."

---

## Integration Tests

### IT-01: Full Morning Cycle
- **Given:** All sources active, Airtable empty, OpenRouter up
- **When:** Cronjob 1 runs
- **Then:** Telegram receives morning digest. 5 trends in Airtable.

### IT-02: Full Content Cycle
- **Given:** 5 trends in Airtable from IT-01
- **When:** User sends /write 2 → Cronjob 2 runs → User sends /review → /approve
- **Then:** Article + 3 social posts generated, reviewed, approved. All in Airtable.

### IT-03: Edit Cycle
- **Given:** Article generated from IT-02
- **When:** User sends /edit A2 "shorten introduction" → Cronjob 3 runs → User /approve
- **Then:** Article regenerated. User approves revised version.

---

## Performance Tests

### PT-01: Research Runtime
- **Target:** < 120 seconds for full research cycle (fetch + analyze + write)

### PT-02: Content Runtime
- **Target:** < 180 seconds for full content cycle (article + 3 social posts)

### PT-03: Bot Response
- **Target:** < 3 seconds for /review, /view, /approve, /edit, /reject
- **Target:** < 5 seconds for /digest (Airtable query)
