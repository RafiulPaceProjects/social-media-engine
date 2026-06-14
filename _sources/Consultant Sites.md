# Consultant Websites

Active scraped sources for insurance industry insights and consulting perspectives.

Use: Cronjob 1 fetches sitemap.xml from each site, extracts latest 3-5 article URLs, uses newspaper4k for clean text extraction. Jina Reader API as fallback.

---

## Primary Consultant Sources

| # | Source | Sitemap / Blog URL | Category | Active |
|---|---|---|---|---|
| 1 | Marsh & McLennan Agency | `https://www.marshmma.com/insights` | P&C, Market | ✅ |
| 2 | Newfront | `https://www.newfront.com/blog` | Tech, Market | ✅ |
| 3 | Brown & Brown Insurance | `https://www.bbinsurance.com/blog` | P&C, LAH | ✅ |
| 4 | NFP | `https://www.nfp.com/insights` | P&C, LAH | ✅ |
| 5 | Hub International | `https://www.hubinternational.com/resources` | P&C, Market | ✅ |
| 6 | ACORD | `https://www.acord.org/resource-center` | Tech, Standards | ✅ |
| 7 | CIAB (Council of Insurance Agents & Brokers) | `https://www.ciab.com/news` | Market, Regulatory | ✅ |

---

## NY-Specific Sources

| # | Source | Sitemap / Blog URL | Category | Active |
|---|---|---|---|---|
| 8 | IIABNY (Independent Insurance Agents & Brokers of NY) | `https://www.iiabny.org/news` | Regulatory, Market | ✅ |
| 9 | PIANY (Professional Insurance Agents of NY) | `https://www.pia.org/news` | Regulatory, Market | ✅ |
| 10 | Big I New York | `https://www.biginy.org/news` | Regulatory, Market | ⬜ |

---

## Scraping Strategy

1. **Try sitemap first:** `curl {domain}/sitemap.xml` → parse XML → latest 3-5 `/blog/` or `/news/` URLs
2. **Extract clean text:** newspaper4k `Article(url)` → `.title` + `.text`
3. **Fallback:** If sitemap blocks or newspaper4k returns empty, use Jina Reader: `curl https://r.jina.ai/{url}`
4. **Skip on failure:** If both fail, log to activity_log and skip. Don't retry same session.

## Extraction Rules

- Only fetch articles from the last 7 days.
- Articles under 200 words are skipped (likely news snippets, not analysis).
- Remove navigation, ads, footers, sidebars.
- Keep: title, author (if available), date, body text.

**Settings Key:** `research.sources.consultant`
**Format:** JSON array of objects: `[{"name": "...", "url": "...", "category": "..."}]`
