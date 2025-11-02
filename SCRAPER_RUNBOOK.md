# OpportuneAI Scraper Runbook

> Operational guide for managing and troubleshooting OpportuneAI web scrapers

---

## 📋 Table of Contents

1. [Overview](#overview)
2. [Manual Scraper Execution](#manual-scraper-execution)
3. [Monitoring & Logs](#monitoring--logs)
4. [Troubleshooting](#troubleshooting)
5. [Common Failures](#common-failures)
6. [Performance Optimization](#performance-optimization)

---

## 📖 Overview

OpportuneAI uses automated scrapers to collect opportunities from 6+ sources:

| Source | Type | CRON Schedule | Scraper Class |
|--------|------|---------------|---------------|
| Devpost | Hackathons | Daily 2:00 AM | `DevpostScraper` |
| Internshala | Internships | Daily 2:30 AM | `InternshalaScraper` |
| RemoteOK | Remote Jobs | Daily 3:00 AM | `RemoteOKScraper` |
| Unstop | Contests | Daily 3:30 AM | `UnstopScraper` |
| Google Jobs | Jobs | Daily 4:00 AM | `GoogleJobsScraper` |
| Microsoft Jobs | Jobs | Daily 4:30 AM | `MicrosoftJobsScraper` |

---

## 🚀 Manual Scraper Execution

### Via Command Line

```bash
# Run all scrapers
cd backend
npm run scrapers

# Or via script directly
node scripts/run-scrapers.js
```

**Expected Output:**
```
🔄 SCRAPER BATCH STARTED
════════════════════════════════════════════

🚀 Starting Devpost Scraper...
  📦 Processing 50 items...
  💾 Storing 45 new opportunities...
  ✅ Completed successfully
```

### Via API Endpoint

```bash
# Run all scrapers
curl -X POST http://localhost:3000/api/scrapers/run \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <admin-token>"

# Run specific scraper
curl -X POST http://localhost:3000/api/scrapers/run \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <admin-token>" \
  -d '{"scraper": "devpost"}'
```

### Via Frontend UI

1. Navigate to **Scraper Stats** page (`/scraper-stats`)
2. Click **"Run All"** or select specific scraper
3. Monitor progress in real-time logs

---

## 📊 Monitoring & Logs

### Real-Time Console Logs

```javascript
// Standard output format
🚀 Starting Devpost Scraper...
  📦 Processing 50 items...
  ⚠️  Duplicate detected: URL exists
  💾 Storing 45 new opportunities...
  🔄 Generating embeddings (batch of 45)...
  ✅ Completed successfully
  📊 Summary: 45 new, 5 duplicates, 0 errors
```

### Database Logs

All scraper runs are logged in the `ScrapingLog` collection:

```javascript
// MongoDB query
db.scrapinglogs.find().sort({ createdAt: -1 }).limit(10)

// Example log entry
{
  _id: ObjectId("..."),
  source: "devpost",
  status: "success",
  totalScraped: 50,
  totalNew: 45,
  totalDuplicates: 5,
  totalErrors: 0,
  durationMs: 45000,
  startedAt: ISODate("2024-01-15T02:00:00Z"),
  completedAt: ISODate("2024-01-15T02:00:45Z"),
  errorMessage: null,
  metadata: {
    pagesProcessed: 3,
    itemsProcessed: 50,
    fuzzyMatches: 2,
    urlMatches: 3
  }
}
```

### API Status Endpoints

```bash
# Get scraper status
GET /api/scrapers/status

# Response:
{
  "scraperActive": false,
  "lastRun": "2024-01-15T02:00:00Z",
  "nextRun": "2024-01-16T02:00:00Z"
}

# Get statistics
GET /api/scrapers/stats

# Response:
{
  "totalOpportunities": 1250,
  "bySource": {
    "devpost": 450,
    "internshala": 380,
    "remoteok": 200,
    "unstop": 150,
    "google-jobs": 50,
    "microsoft-jobs": 20
  },
  "lastWeek": {
    "devpost": 28,
    "internshala": 35,
    ...
  }
}
```

---

## 🔧 Troubleshooting

### 1. Scraper Fails to Start

**Symptoms:**
```
✗ Error: Failed to connect to source
```

**Solutions:**
- Check internet connectivity
- Verify source website is accessible
- Check rate limiting (wait 5-10 minutes)
- Review scraper timeout settings

**Debug:**
```bash
# Check scraper configuration
curl http://localhost:3000/api/scrapers/status

# Test network connectivity
curl -I https://devpost.com
curl -I https://internshala.com
```

### 2. No New Opportunities Scraped

**Symptoms:**
```
✅ Completed successfully
📊 Summary: 0 new, 50 duplicates, 0 errors
```

**Solutions:**
- This is normal if all opportunities already exist
- Check source website for new listings
- Verify scraper is parsing correctly

**Debug:**
```bash
# Check recent logs
db.scrapinglogs.find({ source: "devpost" }).sort({ createdAt: -1 }).limit(5)

# Verify opportunity count
db.opportunities.countDocuments({ source: "devpost" })
```

### 3. Embedding Generation Fails

**Symptoms:**
```
⚠️  Error generating embeddings: GEMINI_API_KEY not set
✗ Storing 0 new opportunities...
```

**Solutions:**
- Verify `GEMINI_API_KEY` in `.env`
- Check API quota and billing
- Retry after short delay

**Debug:**
```bash
# Test Gemini API
node -e "
  import('dotenv').then(({ default: dotenv }) => {
    dotenv.config();
    console.log('Gemini Key:', process.env.GEMINI_API_KEY ? 'Set' : 'Missing');
  });
"
```

### 4. Timeout Errors

**Symptoms:**
```
✗ Error: Timeout after 30000ms
```

**Solutions:**
- Increase `SCRAPER_TIMEOUT` in `.env`
- Check source website responsiveness
- Reduce batch size

**Configuration:**
```env
# Increase timeout to 60 seconds
SCRAPER_TIMEOUT=60000
```

### 5. Duplicate Detection Issues

**Symptoms:**
```
📊 Summary: 50 new, 0 duplicates
// But opportunities are duplicates
```

**Solutions:**
- Verify URL normalization
- Check fuzzy matching threshold
- Review deduplication logic

**Debug:**
```javascript
// Check for similar opportunities
db.opportunities.aggregate([
  { $match: { source: "devpost" } },
  { $group: { _id: "$title", count: { $sum: 1 } } },
  { $match: { count: { $gt: 1 } } }
])
```

---

## 🚨 Common Failures

### Devpost Scraper

**Failure:** API endpoint changes
```
✗ Error: 404 Not Found
```

**Solution:** Update `devpost-scraper.js` with new endpoint

**Failure:** Rate limiting
```
✗ Error: 429 Too Many Requests
```

**Solution:** Increase rate limiting delay, use exponential backoff

### Internshala Scraper

**Failure:** HTML structure changes
```
✗ Error: Cannot read property 'text' of undefined
```

**Solution:** Update CSS selectors in scraper

**Failure:** Login required
```
✗ Error: Access denied
```

**Solution:** Review authentication mechanism

### RemoteOK Scraper

**Failure:** API endpoint deprecated
```
✗ Error: API endpoint not found
```

**Solution:** Migrate to new API or use web scraping

**Failure:** IP blocking
```
✗ Error: 403 Forbidden
```

**Solution:** Use proxy rotation, reduce request frequency

### Google Jobs & Microsoft Jobs

**Failure:** Anti-scraping measures
```
✗ Error: bot detection triggered
```

**Solution:** Implement more sophisticated headers, use browser automation (Puppeteer)

---

## ⚡ Performance Optimization

### Batch Processing

Scrapers automatically batch embeddings to reduce API costs:

```javascript
// Batch size: 100 items
const BATCH_SIZE = 100;

// Process in batches with rate limiting
for (let i = 0; i < items.length; i += BATCH_SIZE) {
  const batch = items.slice(i, i + BATCH_SIZE);
  await generateBatchEmbeddings(batch);
  await sleep(100); // Rate limiting
}
```

### Rate Limiting

**Configuration:**
```env
SCRAPER_RATE_LIMIT=2000  # ms between requests
```

**Best Practices:**
- Devpost: 2 seconds between requests
- Internshala: 2-3 seconds between requests
- RemoteOK: 1 second between requests
- Google/Microsoft: 5-10 seconds between requests

### Memory Management

For large batches:

```javascript
// Process in chunks to avoid memory issues
const CHUNK_SIZE = 50;

for (let i = 0; i < opportunities.length; i += CHUNK_SIZE) {
  const chunk = opportunities.slice(i, i + CHUNK_SIZE);
  await Promise.all(chunk.map(storeOpportunity));
  await sleep(1000); // Pause between chunks
}
```

### Parallel Execution

Run independent scrapers in parallel:

```javascript
// Run 3 scrapers at once
const results = await Promise.all([
  devpostScraper.run(),
  remoteokScraper.run(),
  unstopScraper.run()
]);
```

---

## 📈 Monitoring Dashboard

### Scraper Statistics Page

Access at `/scraper-stats` in the frontend:

**Displays:**
- Last run time per scraper
- Success/failure counts
- Total opportunities scraped
- Error messages
- Manual run controls

### Metrics to Track

1. **Success Rate** = (Successful runs / Total runs) × 100%
2. **Average Duration** = Total runtime / Number of runs
3. **New Opportunities/Day** = Daily growth rate
4. **Duplicate Rate** = (Duplicates / Total scraped) × 100%
5. **Error Rate** = (Errors / Total items) × 100%

### Alerting

Set up alerts for:
- Consecutive failures (≥3)
- High error rate (>10%)
- Unusual duration (>5 minutes)
- Zero new opportunities for >7 days

---

## 🔄 Scheduled Jobs (CRON)

### Configuration

Scrapers run automatically via `node-cron`:

```javascript
// backend/src/jobs/scraper-job.js

// Daily at 2 AM
cron.schedule('0 2 * * *', () => {
  scraperManager.runByName('devpost');
});

// Daily at 2:30 AM
cron.schedule('30 2 * * *', () => {
  scraperManager.runByName('internshala');
});
```

### CRON Schedule Format

```
* * * * *
│ │ │ │ │
│ │ │ │ └─── Day of Week (0-7, Sunday = 0 or 7)
│ │ │ └───── Month (1-12)
│ │ └─────── Day of Month (1-31)
│ └───────── Hour (0-23)
└─────────── Minute (0-59)
```

### Adjusting Schedule

Edit `backend/src/jobs/scraper-job.js`:

```javascript
// Run every 6 hours instead of daily
cron.schedule('0 */6 * * *', () => {
  scraperManager.runByName('devpost');
});

// Run only on weekdays
cron.schedule('0 2 * * 1-5', () => {
  scraperManager.runByName('devpost');
});
```

---

## 🛠️ Maintenance Tasks

### Daily

- [ ] Check scraper logs for errors
- [ ] Verify new opportunities are being added
- [ ] Monitor API usage and costs

### Weekly

- [ ] Review duplicate detection accuracy
- [ ] Check source websites for changes
- [ ] Analyze scraping performance metrics

### Monthly

- [ ] Update scraper dependencies
- [ ] Review and optimize rate limiting
- [ ] Audit error logs and recurring issues
- [ ] Update documentation

---

## 📞 Support & Escalation

### Self-Service Resources

1. Check this runbook
2. Review [TESTING_WEEK2.md](TESTING_WEEK2.md)
3. Consult [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md)

### Escalate If

- Consistent failures for >3 days
- Data corruption detected
- API quotas exceeded
- Source website structure changed significantly

### Contact

- Open GitHub issue
- Contact development team
- Check backend logs: `tail -f backend/out.log`

---

## 🎯 Best Practices

1. **Always check logs first** before escalating
2. **Monitor Gemini API costs** (embeddings can be expensive)
3. **Respect rate limits** to avoid IP blocking
4. **Test scrapers manually** before deploying changes
5. **Keep scrapers updated** with source website changes
6. **Document customizations** and hacks
7. **Use staging environment** for testing

---

**Last Updated:** January 2024  
**Maintained By:** OpportuneAI Team

