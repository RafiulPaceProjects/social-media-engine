# RSS Feeds

Active research sources for the insurance content engine.

Use: Cronjob 1 fetches these via feedparser (Python). 3-5 articles per feed.

---

## Insurance News (Primary)

| # | Source | Feed URL | Category | Active |
|---|---|---|---|---|
| 1 | Insurance Journal | `https://www.insurancejournal.com/feed` | P&C, LAH | ✅ |
| 2 | PropertyCasualty360 | `https://www.propertycasualty360.com/feed` | P&C | ✅ |
| 3 | NAIC News | `https://content.naic.org/feed` | Regulatory | ✅ |
| 4 | Insurance Information Institute (III) | `https://www.iii.org/feed` | General | ✅ |
| 5 | Carrier Management | `https://www.carriermanagement.com/feed` | Market, Tech | ✅ |
| 6 | Risk & Insurance | `https://riskandinsurance.com/feed` | P&C, Market | ✅ |
| 7 | Insurance Business America | `https://www.insurancebusinessmag.com/us/feed` | General | ✅ |
| 8 | Insurance Thought Leadership | `https://insurancethoughtleadership.com/feed` | Market, Tech | ✅ |

---

## Regulatory (NY-Specific)

| # | Source | Feed URL | Category | Active |
|---|---|---|---|---|
| 9 | NY Department of Financial Services | `https://www.dfs.ny.gov/rss/news` | Regulatory | ✅ |
| 10 | NAIC — Consumer Alerts | `https://content.naic.org/consumer/feed` | Regulatory | ⬜ |

---

## Backup / Future Sources

| # | Source | Feed URL | Notes |
|---|---|---|---|
| 11 | National Underwriter | TBD | Check if RSS available |
| 12 | Insurance Insider | TBD | May require subscription |
| 13 | JD Supra Insurance | TBD | Legal/regulatory focus |
| 14 | A.M. Best / Best's Review | TBD | Rating agency news |

---

**Notes:**
- Feed URLs should be verified before adding to production.
- Some feeds may require user-agent header.
- Feeds that consistently return low-quality results should be removed.

**Settings Key:** `research.sources.rss`
**Format:** JSON array of URLs
