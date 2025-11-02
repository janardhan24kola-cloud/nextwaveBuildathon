# 🔍 Discovery Layer Architecture

## Overview

The Discovery Layer is the foundation of OpportuneAI's data collection system. It uses **SerpApi** (Google Search Results API) to discover new opportunity URLs from multiple sources before they're scraped.

## 🏗️ Architecture Flow

```
┌─────────────────────────────────────────────────────────────┐
│                     DISCOVERY LAYER                          │
│                                                               │
│  1. SerpApi Queries                                          │
│     - Targeted site-specific searches                       │
│     - Generic opportunity searches                           │
│                                                               │
│  2. URL Extraction & Storage                                 │
│     - Parse SerpApi JSON responses                           │
│     - Store in SerpResults collection                        │
│     - Auto-queue known sources for scraping                   │
│                                                               │
└──────────────────────┬───────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│                    SCRAPER QUEUE LAYER                       │
│                                                               │
│  3. Queue Processing                                         │
│     - Group URLs by source                                    │
│     - Trigger appropriate scrapers                           │
│     - Match scraped opportunities to discovered URLs          │
│                                                               │
└──────────────────────┬───────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│                    SCRAPER LAYER                             │
│                                                               │
│  4. Opportunity Extraction                                   │
│     - Fetch full details from URLs                            │
│     - Normalize to Opportunity schema                         │
│     - Generate embeddings                                     │
│                                                               │
└──────────────────────┬───────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│                    DATABASE LAYER                            │
│                                                               │
│  5. Storage & Matching                                       │
│     - Store in Opportunities collection                       │
│     - Link SerpResults to Opportunities                       │
│     - Update discovery status                                 │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

## 📋 Components

### 1. **DiscoveryService** (`backend/src/services/discoveryService.js`)

**Purpose**: Core service for discovering new opportunity URLs using SerpApi.

**Key Features**:
- Predefined search queries for multiple sources
- Direct HTTP requests to SerpApi REST API (`https://serpapi.com/search.json`)
- URL deduplication
- Auto-queue for known sources
- Opportunity type inference

**Methods**:
- `runDiscovery()` - Execute all discovery queries
- `discoverFromQuery()` - Run a single query
- `getQueuedUrls()` - Get URLs ready for scraping
- `markAsScraped()` - Link discovered URL to opportunity
- `getStats()` - Get discovery statistics

### 2. **SerpResult Model** (`backend/src/models/SerpResult.js`)

**Schema**:
```javascript
{
  query: String,              // Original search query
  source: String,             // devpost, internshala, linkedin, etc.
  opportunityType: String,    // job, internship, hackathon
  url: String (unique),       // Discovered URL
  title: String,
  snippet: String,
  rank: Number,
  status: String,             // discovered, queued, scraped, failed
  discoveredAt: Date,
  scrapedAt: Date,
  opportunityId: ObjectId,    // Link to Opportunity
  errorMessage: String
}
```

**Status Flow**:
```
discovered → queued → scraped ✅
                ↓
            failed ❌
```

### 3. **Discovery Job Scheduler** (`backend/src/jobs/discovery-job.js`)

**Purpose**: Automatically run discovery on schedule.

**Schedule**: Daily at 1:00 AM UTC (before scrapers at 2:00 AM)

**Functions**:
- `initDiscovery()` - Initialize CRON scheduler
- `runDiscoveryManually()` - Manual trigger
- `getDiscoveryStatus()` - Get current status

### 4. **Scraper Queue Service** (`backend/src/services/scraperQueue.js`)

**Purpose**: Bridge between discovery and scraping.

**Functions**:
- `processQueuedUrls()` - Process discovered URLs through scrapers
- `autoProcessQueue()` - Auto-process after discovery runs

**Flow**:
1. Get queued URLs from discovery
2. Group by source (devpost, internshala, etc.)
3. Run appropriate scraper for each source
4. Match scraped opportunities to discovered URLs
5. Update SerpResult status

### 5. **Discovery API Routes** (`backend/src/routes/discovery.js`)

**Endpoints**:
- `GET /api/discovery/status` - Get service status
- `GET /api/discovery/stats` - Get statistics
- `GET /api/discovery/urls` - List discovered URLs
- `GET /api/discovery/queued` - Get queued URLs
- `POST /api/discovery/run` - Trigger discovery manually
- `PUT /api/discovery/urls/:id/status` - Update URL status
- `DELETE /api/discovery/urls/:id` - Delete discovered URL

## 🔄 Complete Flow Example

### Step 1: Discovery Runs (1 AM UTC)
```javascript
// Discovery service executes queries:
- "site:devpost.com hackathon 2025"
- "site:internshala.com AI internships"
- "site:linkedin.com/jobs software developer"
...

// Results stored in SerpResults:
{
  query: "site:devpost.com hackathon 2025",
  source: "devpost",
  url: "https://devpost.com/hackathons/ai-challenge-2025",
  status: "queued"  // Auto-queued because devpost is known source
}
```

### Step 2: Queue Processing (1:05 AM UTC)
```javascript
// ScraperQueue processes queued URLs:
- Groups by source
- Runs DevpostScraper
- Runs InternshalaScraper
...

// Scrapers fetch full opportunity details
```

### Step 3: Matching & Storage (1:10 AM UTC)
```javascript
// After scraping:
- Opportunity created with URL: "https://devpost.com/..."
- SerpResult matched to Opportunity
- Status updated: discovered → scraped
```

### Step 4: Available for Users
- Opportunities appear in search results
- Recommendations include new opportunities
- Users can bookmark and apply

## 🎯 Discovery Queries

### Predefined Queries

**Devpost** (Hackathons):
- `site:devpost.com hackathon 2025`
- `site:devpost.com hackathon 2024`
- `site:devpost.com competition`

**Internshala** (Internships):
- `site:internshala.com AI internships`
- `site:internshala.com software engineering internships`
- `site:internshala.com data science internships`
- `site:internshala.com remote internships`

**LinkedIn** (Jobs):
- `site:linkedin.com/jobs AI engineer remote`
- `site:linkedin.com/jobs software developer`
- `site:linkedin.com/jobs data scientist`
- `site:linkedin.com/jobs machine learning`

**RemoteOK** (Remote Jobs):
- `site:remoteok.com remote jobs`
- `site:remoteok.com software engineer`

**Unstop** (Multiple):
- `site:unstop.com hackathons`
- `site:unstop.com competitions`
- `site:unstop.com internships`

**Generic** (Fallback):
- `remote AI internships 2025`
- `software engineering jobs remote`
- `data science hackathons 2025`

## ⚙️ Configuration

### Environment Variables

```env
# Required for discovery
SERPAPI_API_KEY=your_serpapi_key_here

# Optional (defaults shown)
DISCOVERY_BATCH_SIZE=5        # Queries per batch
DISCOVERY_QUEUE_SIZE=100       # Max URLs to queue
DISCOVERY_ENABLED=true         # Enable/disable discovery
```

### Getting SerpApi Key

1. Sign up at [serpapi.com](https://serpapi.com)
2. Get your free API key (100 searches/month free)
3. Add to `.env`: `SERPAPI_API_KEY=your_key`

## 📊 Monitoring

### Statistics Available

```javascript
GET /api/discovery/stats?days=7

Response:
{
  period: "Last 7 days",
  totalDiscovered: 1250,
  totalScraped: 980,
  totalQueued: 150,
  totalFailed: 120,
  bySource: {
    devpost: { discovered: 200, scraped: 180, ... },
    internshala: { discovered: 450, scraped: 380, ... },
    ...
  }
}
```

### Status Endpoint

```javascript
GET /api/discovery/status

Response:
{
  status: {
    enabled: true,
    isRunning: false,
    lastRun: "2025-11-02T01:00:00Z",
    nextRun: "Daily at 1:00 AM UTC"
  },
  recentDiscoveries: [...]
}
```

## 🔧 Manual Operations

### Run Discovery Manually

```bash
# Via npm script
cd backend
npm run discovery

# Via API (requires auth)
curl -X POST http://localhost:3001/api/discovery/run \
  -H "Authorization: Bearer <token>"
```

### Process Queued URLs

```bash
# Via API (requires auth)
curl -X POST http://localhost:3001/api/discovery/process-queue \
  -H "Authorization: Bearer <token>"
```

## 🔄 Integration Points

### With Scraper System

Discovery automatically queues URLs from known sources:
- **devpost** → Queued → DevpostScraper runs
- **internshala** → Queued → InternshalaScraper runs
- **remoteok** → Queued → RemoteOKScraper runs
- **unstop** → Queued → UnstopScraper runs

### With Opportunity Service

When scrapers create opportunities:
1. Opportunity stored with URL
2. ScraperQueue matches URL to SerpResult
3. SerpResult.opportunityId set
4. SerpResult.status = 'scraped'

## 🚨 Error Handling

### SerpApi Errors

- **API Key Invalid**: Service disabled gracefully
- **Rate Limit**: Batched processing with delays
- **Network Errors**: Retry logic with exponential backoff
- **Invalid Results**: Skipped, logged, continue processing

### Scraper Integration Errors

- **URL Not Found**: Marked as failed, can be retried
- **Scraper Failure**: URLs stay queued for next run
- **Duplicate URLs**: Detected and skipped

## 📈 Performance Considerations

### Rate Limiting

- **SerpApi**: 100 free searches/month
- **Batching**: 5 queries per batch, 2s delay
- **Total**: ~20 queries per run = ~600/month (well within free tier)

### Implementation Details

The service uses **direct HTTP requests** to SerpApi's REST API:
```javascript
GET https://serpapi.com/search.json?q=query&api_key=key&engine=google&num=50
```

This approach:
- Uses `axios` (already in dependencies)
- No additional packages needed
- Simple and maintainable
- Easy to test with curl commands

### Database Indexing

```javascript
// Optimized indexes for SerpResult
- url (unique) - Fast duplicate detection
- source + status + discoveredAt - Queue queries
- query + discoveredAt - Query history
- status + discoveredAt - Failed/queued processing
```

### Scalability

- **Batch Processing**: Handle 1000+ URLs efficiently
- **Async Operations**: Non-blocking discovery
- **Queue Management**: Automatic retry for failed items

## 🔐 Security

### API Key Protection

- Stored in environment variables only
- Never logged or exposed
- Graceful degradation if missing

### Data Privacy

- Only public URLs stored
- No user data in discovery
- SerpApi results are public information

## 🧪 Testing

### Manual Testing

```bash
# 1. Set up SerpApi key
export SERPAPI_API_KEY=your_key

# 2. Run discovery
npm run discovery

# 3. Check results
curl http://localhost:3001/api/discovery/urls?status=queued

# 4. Process queue (triggers scrapers)
curl -X POST http://localhost:3001/api/discovery/process-queue \
  -H "Authorization: Bearer <token>"
```

### Expected Behavior

1. Discovery runs queries
2. URLs stored in SerpResults
3. Known sources auto-queued
4. Scrapers pick up queued URLs
5. Opportunities created
6. SerpResults linked to Opportunities

## 📝 Logging

Discovery service logs:
- Query execution (with results count)
- URLs discovered
- Queue operations
- Errors and failures
- Statistics summary

Example log:
```
🔍 Starting URL Discovery Process...
📋 Running 22 discovery queries...

📦 Processing batch 1/5
  🔍 Discovering from: "site:devpost.com hackathon 2025" (devpost/hackathon)
    ✓ Found 45 results from SerpApi
    ✓ Discovered 38 new URLs (38 queued)

✅ Discovery process completed!
   📊 Summary:
   - Queries executed: 22
   - URLs discovered: 850
   - URLs queued: 650
   - Errors: 2
```

## 🎯 Best Practices

1. **Monitor API Usage**: Track SerpApi quota
2. **Review Discovered URLs**: Check quality periodically
3. **Adjust Queries**: Add/remove queries based on results
4. **Handle Failures**: Review failed URLs and retry
5. **Update Sources**: Add new sources as needed

## 🔮 Future Enhancements

- **Dynamic Query Generation**: AI-generated queries based on trends
- **Source Expansion**: More platforms (Indeed, Glassdoor, etc.)
- **Quality Scoring**: Rank discovered URLs by relevance
- **Auto-Scheduling**: Intelligent query scheduling based on source patterns
- **Multi-Engine**: Support Bing, DuckDuckGo searches

---

**Last Updated**: 2025-11-02
**Status**: ✅ Implemented and Integrated

