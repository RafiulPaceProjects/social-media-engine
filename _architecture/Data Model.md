# Data Model — Airtable Schema

**Base Name:** Haider Content Engine
**Airtable API:** REST API via curl (Personal Access Token)

---

## Table: `trending_topics`

Research pipeline output — what's trending in insurance today.

| # | Field | Type | Options | Description |
|---|---|---|---|---|
| 1 | `Title` | Single line text | — | Primary field. Topic headline. |
| 2 | `Source URL` | URL | — | Link to original article |
| 3 | `Source Name` | Single line text | — | Publication/consultant name |
| 4 | `Summary` | Long text | — | 2-3 sentence executive summary |
| 5 | `Relevance Score` | Number (0-10) | — | LLM-assigned relevance to NYC P&C/LAH |
| 6 | `Category` | Single select | P&C, LAH, Regulatory, Market, Tech, General | Line of business or topic type |
| 7 | `Keywords` | Long text | — | Comma-separated keywords |
| 8 | `Status` | Single select | New, Researched, Used, Archived | Lifecycle state |
| 9 | `Date Found` | DateTime | — | When research cronjob discovered this |
| 10 | `Article Preview` | Long text | — | First 500 chars of source for context |

**API name:** `Trending Topics` (or `tblXXXXXXXX`)

---

## Table: `article_drafts`

Website article content — the main SEO product.

| # | Field | Type | Options | Description |
|---|---|---|---|---|
| 1 | `Title` | Single line text | — | Primary field. Article headline. |
| 2 | `Topic` | Linked record → trending_topics | — | Which trend this is based on |
| 3 | `Slug` | Single line text | — | URL-friendly slug |
| 4 | `Meta Title` | Single line text | — | SEO meta title (50-60 chars) |
| 5 | `Meta Description` | Long text | — | SEO meta description (150-160 chars) |
| 6 | `SEO Keywords` | Long text | — | Comma-separated primary keywords |
| 7 | `GEO Keywords` | Long text | — | Conversational queries for AI search |
| 8 | `Body` | Long text | — | Full article in Markdown |
| 9 | `Word Count` | Number | — | Auto-counted |
| 10 | `Has FAQ` | Checkbox | — | Whether GEO FAQ blocks are included |
| 11 | `Status` | Single select | Draft, Ready for Review, Approved, Needs Edits, Rejected, Published | Workflow state |
| 12 | `Edit Note` | Long text | — | User's edit request if Needs Edits |
| 13 | `Created At` | DateTime | — | Auto on create |
| 14 | `Approved At` | DateTime | — | Set on approval |
| 15 | `Published URL` | URL | — | If published to website |

---

## Table: `social_drafts`

One record per platform per topic.

| # | Field | Type | Options | Description |
|---|---|---|---|---|
| 1 | `Caption Preview` | Long text | — | Primary field. First 100 chars of post. |
| 2 | `Topic` | Linked record → trending_topics | — | Which trend |
| 3 | `Platform` | Single select | Instagram, LinkedIn, Facebook | Target platform |
| 4 | `Post Copy` | Long text | — | Full post text |
| 5 | `Visual Ideas` | Long text | — | Image/carousel/reel description |
| 6 | `Hashtags` | Long text | — | Platform-specific hashtags |
| 7 | `Status` | Single select | Draft, Ready for Review, Approved, Needs Edits, Rejected, Posted | Workflow state |
| 8 | `Edit Note` | Long text | — | User edit request |
| 9 | `Created At` | DateTime | — | Auto |
| 10 | `Approved At` | DateTime | — | On approval |

---

## Table: `settings`

Key-value config for the entire system.

| # | Field | Type | Description |
|---|---|---|---|
| 1 | `Key` | Single line text | Primary. Setting identifier. |
| 2 | `Value` | Long text | Setting value (often JSON). |
| 3 | `Description` | Long text | What this setting controls. |
| 4 | `Updated At` | DateTime | Auto |

**Pre-seeded settings:**

| Key | Value | Description |
|---|---|---|
| `research.sources.rss` | JSON array of URLs | RSS feed URLs for research |
| `research.sources.consultant` | JSON array of URLs | Consultant sitemap URLs |
| `research.max_topics` | `5` | How many trends to pick per run |
| `content.article_min_words` | `1000` | Minimum article length |
| `content.article_max_words` | `1500` | Maximum article length |
| `content.tone` | `authoritative` | authoritative / friendly / urgent |
| `content.auto_approve` | `false` | Skip review for compliant content |
| `content.llm.model_article` | `anthropic/claude-sonnet-4` | Model for article generation |
| `content.llm.model_social` | `deepseek/deepseek-chat` | Model for social posts |
| `content.llm.model_analysis` | `deepseek/deepseek-chat` | Model for trend analysis |
| `content.generate_now` | (empty) | Bot writes topic ID here to trigger generation |

---

## Table: `activity_log`

Immutable audit trail.

| # | Field | Type | Description |
|---|---|---|---|
| 1 | `Action` | Single line text | Primary. What happened. |
| 2 | `Related Article` | Linked → article_drafts | If article-related |
| 3 | `Related Social` | Linked → social_drafts | If social-related |
| 4 | `User Note` | Long text | User comment/feedback |
| 5 | `Timestamp` | DateTime | Auto |

---

## Views

| View | Table | Filter | Purpose |
|---|---|---|---|
| Active Trends | trending_topics | Status = "New" | Today's trends for user review |
| Pending Review | article_drafts & social_drafts | Status = "Ready for Review" | Drafts waiting for user |
| Needs Edits | article_drafts & social_drafts | Status = "Needs Edits" | Cronjob 3 picks these up |
| Approved This Week | article_drafts & social_drafts | Status = "Approved", Approved At this week | Weekly output report |
