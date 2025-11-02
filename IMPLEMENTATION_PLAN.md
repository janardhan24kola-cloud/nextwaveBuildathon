# Phase 2 Implementation Plan: Authentication, Scraping & Notifications

## 📋 Executive Summary

This document outlines the implementation strategy for three critical Phase 2 features:
1. **User Authentication** - JWT-based with optional OAuth
2. **Web Scrapers** - Automated data collection from 5+ sources
3. **Email Notifications** - Event-triggered alerts

**Estimated Timeline**: 3-4 weeks
**Effort**: High complexity, but modular approach allows parallel development

---

## Part 1: TECHNICAL ARCHITECTURE DECISIONS

### 1.1 Authentication Architecture

**Approach**: JWT + Local Storage (with optional OAuth expansion)

```
User Flow:
Registration → Hash Password (bcrypt) → Store User → Return JWT Token
Login → Verify Credentials → Return JWT Token
Protected Routes → Verify JWT → Allow/Deny Access
```

**Tech Stack**:
- `jsonwebtoken` - JWT token generation/verification
- `bcryptjs` - Password hashing
- `passport` - Optional OAuth provider (Phase 2B)

**Database Schema Addition**:
```javascript
User {
  _id: ObjectId,
  email: String (unique),
  username: String (unique),
  passwordHash: String,
  profile: {
    firstName: String,
    lastName: String,
    skills: [String],
    preferences: {
      domains: [String],
      types: [String],
      locations: [String],
      remote: Boolean
    }
  },
  createdAt: Date,
  updatedAt: Date
}
```

**API Endpoints to Add**:
```
POST   /api/auth/register       # Sign up
POST   /api/auth/login          # Sign in
POST   /api/auth/logout         # Sign out
GET    /api/auth/me             # Get current user
PUT    /api/users/:userId       # Update profile
GET    /api/users/:userId       # Get user profile
```

---

### 1.2 Web Scraping Architecture

**Approach**: Modular scrapers + Queue-based processing + DB storage

```
┌─────────────────────────────────────────────────────┐
│         Scraper Manager (Entry Point)               │
└──────────────┬──────────────────────────────────────┘
               │
       ┌───────┴────────┐
       │                │
   ┌───▼──────┐   ┌────▼────┐
   │ LinkedIn │   │ Devpost │
   │ Scraper  │   │ Scraper │
   └─────┬────┘   └────┬────┘
         │             │
    ┌────▼─────────────▼──────┐
    │  Data Normalization     │
    │  (convert to Opp schema)│
    └────┬────────────────────┘
         │
    ┌────▼─────────────────────┐
    │ Duplicate Detection      │
    │ (check by URL)           │
    └────┬────────────────────┘
         │
    ┌────▼──────────────────────┐
    │ Generate Embeddings       │
    │ (OpenAI API)              │
    └────┬──────────────────────┘
         │
    ┌────▼────────────────────┐
    │ Store in MongoDB        │
    └────────────────────────┘
```

**Tech Stack**:
- `axios` / `node-fetch` - HTTP requests
- `cheerio` - DOM parsing (lightweight)
- `puppeteer` / `playwright` - Browser automation (if needed)
- `bullmq` / `bull` - Job queue for scheduled scraping
- `node-cron` - CRON scheduling

**Scraper Pipeline Flow**:
1. Scraper fetches data from source
2. Normalize to standard opportunity schema
3. Check for duplicates (by URL)
4. Generate embeddings
5. Save to MongoDB
6. Log scrape statistics

---

### 1.3 Email Notifications Architecture

**Approach**: Event-driven + Email service integration + Templates

```
Event Triggers:
  ├─ New opportunity matches user preferences
  ├─ Bookmarked opportunity deadline approaching (7 days)
  ├─ New follower / connection
  └─ Opportunity removed/updated

Send Flow:
  Event → Queue → Email Service → User Inbox
```

**Tech Stack**:
- `nodemailer` - Email client
- `SendGrid` / `Resend` - Email service provider (recommended: Resend)
- `ejs` / `handlebars` - Email templates
- `bullmq` - Email queue (prevent spam)

**Email Types**:
1. **Welcome Email** - After registration
2. **Daily Digest** - Top 5 recommendations
3. **Deadline Alert** - 7 days before deadline
4. **New Match** - New opportunity matches filters
5. **Verification Email** - Email verification

---

## Part 2: BEST SCRAPING APPROACH ANALYSIS

### 2.1 Scraping Sources Evaluation

| Source | Difficulty | Data Quality | Legal Risk | Rate Limit | Recommendation |
|--------|-----------|--------------|-----------|-----------|-----------------|
| **LinkedIn Jobs** | ⭐⭐⭐⭐⭐ | Excellent | High | Strict | Use API (requires approval) or skip for now |
| **Devpost** | ⭐⭐ | Excellent | Low | Moderate | ✅ **START HERE** |
| **Internshala** | ⭐⭐⭐ | Excellent | Low | Moderate | ✅ **START HERE** |
| **AngelList** | ⭐⭐⭐ | Good | Low | Moderate | ✅ **PHASE 1** |
| **HackerEarth** | ⭐⭐⭐ | Good | Low | Moderate | ✅ **PHASE 1** |
| **Indeed** | ⭐⭐⭐⭐ | Excellent | Medium | Strict | Skip (use API) |
| **Glassdoor** | ⭐⭐⭐⭐⭐ | Excellent | High | Strict | Skip for MVP |
| **GitHub** | ⭐⭐ | Good | Low | Generous | ✅ **PHASE 2** |
| **RemoteOK** | ⭐⭐ | Good | Low | Generous | ✅ **PHASE 1** |
| **EventBrite** | ⭐⭐⭐ | Good | Low | Moderate | ✅ **PHASE 2** |

### 2.2 Recommended Phased Approach

#### **Phase 1 (MVP - Immediate): START WITH THESE**
- ✅ **Devpost** (hackathons) - Easiest, best data
- ✅ **Internshala** (internships) - Easy, India focus
- ✅ **RemoteOK** (remote jobs) - Easy, niche market

#### **Phase 2 (Scale up)**
- ✅ **AngelList** (startup jobs/internships)
- ✅ **HackerEarth** (hackathons/contests)
- ✅ **GitHub** (organization opportunities)

#### **Phase 3 (Advanced)**
- ⚠️ **Indeed** (needs official API or risk)
- ⚠️ **LinkedIn** (needs official API - difficult)
- ⚠️ **Glassdoor** (high legal risk)

### 2.3 Best Practices for Ethical Scraping

```javascript
// Rate Limiting
- Devpost: 1 request per 2 seconds
- Internshala: 1 request per 2-3 seconds
- RemoteOK: 1 request per 1 second

// Identification
- Use descriptive User-Agent header
- Respect robots.txt
- Check Terms of Service

// Error Handling
- Retry on timeout (exponential backoff)
- Handle pagination gracefully
- Log all scraping activities

// Deduplication
- Check by URL (primary key)
- Check by title + company (fuzzy match)
- Avoid duplicate storage
```

---

## Part 3: STEP-BY-STEP IMPLEMENTATION ROADMAP

### PHASE 1: USER AUTHENTICATION (1 week)

#### Step 1.1: Database Schema & Models
- [ ] Create User model with Mongoose
- [ ] Add password hashing (bcryptjs)
- [ ] Create JWT secret in .env
- [ ] Add indexes for email/username uniqueness

#### Step 1.2: Authentication Service
- [ ] Create `authService.js` with register/login logic
- [ ] Add password validation (min 8 chars, special chars)
- [ ] Add JWT token generation
- [ ] Add JWT verification middleware

#### Step 1.3: Authentication Routes
- [ ] POST `/api/auth/register` - Create new user
- [ ] POST `/api/auth/login` - Login & return token
- [ ] POST `/api/auth/logout` - Clear token
- [ ] GET `/api/auth/me` - Get current user

#### Step 1.4: Protect Existing Routes
- [ ] Add `verifyToken` middleware
- [ ] Modify `/api/bookmarks` to require auth
- [ ] Link bookmarks to userId
- [ ] Test protected endpoints

#### Step 1.5: Frontend Integration
- [ ] Create login/register pages
- [ ] Store JWT in localStorage/sessionStorage
- [ ] Add auth state to Zustand store
- [ ] Add token to API request headers
- [ ] Redirect unauthenticated users

#### Step 1.6: User Profile Management
- [ ] GET `/api/users/:userId` - Get profile
- [ ] PUT `/api/users/:userId` - Update profile
- [ ] Add profile fields (skills, preferences)
- [ ] Frontend profile edit page

---

### PHASE 2: WEB SCRAPERS (1.5 weeks)

#### Step 2.1: Scraper Infrastructure Setup
- [ ] Create `scrapers/` directory
- [ ] Create `scrapers/base-scraper.js` - Abstract base class
- [ ] Install dependencies: `axios`, `cheerio`, `bullmq`
- [ ] Create scraper manager
- [ ] Add CRON scheduling

#### Step 2.2: Implement Phase 1 Scrapers
- [ ] **Devpost Scraper**
  - [ ] Fetch hackathons list
  - [ ] Parse HTML for details
  - [ ] Extract: title, deadline, prize, remote
  - [ ] Handle pagination
  
- [ ] **Internshala Scraper**
  - [ ] Fetch internships list
  - [ ] Parse HTML for details
  - [ ] Extract: title, company, location, salary
  - [ ] Handle pagination
  
- [ ] **RemoteOK Scraper**
  - [ ] Fetch remote jobs
  - [ ] Parse HTML for details
  - [ ] Extract: title, company, salary
  - [ ] Handle pagination

#### Step 2.3: Data Normalization Pipeline
- [ ] Create `normalizer.js`
- [ ] Convert each scraper output to Opportunity schema
- [ ] Handle missing fields with defaults
- [ ] Add source attribution

#### Step 2.4: Duplicate Detection & Storage
- [ ] Implement URL-based duplicate detection
- [ ] Add fuzzy matching for title + company
- [ ] Store scrape metadata (source, timestamp)
- [ ] Create batch insert with error handling

#### Step 2.5: Embedding Generation
- [ ] Modify opportunity creation to generate embeddings
- [ ] Batch process embeddings (cost optimization)
- [ ] Add retry logic for OpenAI API
- [ ] Log embedding generation

#### Step 2.6: CRON Job Setup
- [ ] Schedule Devpost: Daily at 2 AM
- [ ] Schedule Internshala: Daily at 2:30 AM
- [ ] Schedule RemoteOK: Daily at 3 AM
- [ ] Add monitoring & logging
- [ ] Create scrape statistics API

---

### PHASE 3: EMAIL NOTIFICATIONS (1 week)

#### Step 3.1: Email Service Setup
- [ ] Choose email provider (Resend recommended)
- [ ] Create `.env` with email credentials
- [ ] Create `emailService.js`
- [ ] Test email sending

#### Step 3.2: Email Templates
- [ ] Create `templates/` directory
- [ ] Welcome email template
- [ ] Daily digest template
- [ ] Deadline alert template
- [ ] New match notification template
- [ ] Email verification template

#### Step 3.3: Notification Service
- [ ] Create `notificationService.js`
- [ ] Implement event triggers
- [ ] Add user preference checks (opt-in/out)
- [ ] Add frequency controls (daily digest, etc)

#### Step 3.4: Queue Setup
- [ ] Initialize BullMQ queue
- [ ] Add email job to queue
- [ ] Implement retry logic
- [ ] Add dead-letter queue for failed emails

#### Step 3.5: Trigger Events
- [ ] **New Opportunity Match**: When opp matches user filters
- [ ] **Deadline Alert**: 7 days before deadline
- [ ] **Welcome Email**: After registration
- [ ] **Daily Digest**: Top 5 recommendations (7 PM UTC)

#### Step 3.6: Frontend UI
- [ ] Notification preferences page
- [ ] Email opt-in/out toggles
- [ ] Digest frequency selector
- [ ] View notification history

#### Step 3.7: Testing
- [ ] Send test emails
- [ ] Verify templates render correctly
- [ ] Test queue processing
- [ ] Monitor email delivery

---

## Part 4: DEPENDENCY MAP & RECOMMENDED ORDER

```
Week 1: USER AUTHENTICATION
  ├─ Mon-Tue: Database & Models
  ├─ Wed: Auth Service & Routes
  ├─ Thu: Protect Routes & Middleware
  └─ Fri: Frontend Integration

Week 2: WEB SCRAPERS (Foundation)
  ├─ Mon: Infrastructure setup
  ├─ Tue-Wed: Devpost scraper
  ├─ Wed-Thu: Internshala scraper
  └─ Thu-Fri: RemoteOK scraper

Week 2.5: INTEGRATION
  ├─ Data normalization
  ├─ Duplicate detection
  ├─ Embedding generation
  └─ CRON scheduling

Week 3: EMAIL NOTIFICATIONS
  ├─ Mon: Email service setup
  ├─ Tue: Email templates
  ├─ Wed: Notification service
  ├─ Thu: Queue setup
  └─ Fri: Testing & refinement
```

**Critical Path**:
1. ✅ Auth must be first (enables user-specific features)
2. ✅ Scraper infrastructure before individual scrapers
3. ✅ Data normalization before storage
4. ✅ Notifications depend on auth + scrapers

---

## Part 5: TECHNOLOGY STACK ADDITIONS

### Backend Dependencies to Add
```json
{
  "jsonwebtoken": "^9.1.0",
  "bcryptjs": "^2.4.3",
  "axios": "^1.6.0",
  "cheerio": "^1.0.0-rc.12",
  "bullmq": "^5.0.0",
  "node-cron": "^3.0.0",
  "nodemailer": "^6.9.0",
  "dotenv": "^16.3.1",
  "joi": "^17.11.0",
  "resend": "^1.0.0"
}
```

### Environment Variables to Add
```env
# Authentication
JWT_SECRET=your_super_secret_key_here
JWT_EXPIRE=7d

# Email Service
RESEND_API_KEY=re_xxxxx
ADMIN_EMAIL=admin@opportuneai.com

# Scraping
SCRAPER_TIMEOUT=30000
SCRAPER_RATE_LIMIT=2000
SCRAPER_USER_AGENT=OpportuneAI-Bot/1.0

# Database
MONGODB_URI=your_mongodb_uri
```

---

## Part 6: SCRAPER TECHNICAL DETAILS

### Devpost Scraper Flow
```
1. Fetch: https://devpost.com/hackathons?filter=upcoming
2. Parse HTML with Cheerio
3. Extract from each hackathon card:
   - Title, dates, prize pool, location, remote status
   - Application URL
4. Normalize to Opportunity schema (type: "hackathon")
5. Check for duplicates by URL
6. Generate embeddings
7. Store in DB
```

### Internshala Scraper Flow
```
1. Fetch: https://internshala.com/internships
2. Parse HTML with Cheerio
3. Extract from each internship card:
   - Title, company, location, salary, duration
   - Application URL
4. Normalize to Opportunity schema (type: "internship")
5. Check for duplicates
6. Generate embeddings
7. Store in DB
```

### RemoteOK Scraper Flow
```
1. Fetch: https://remoteok.com/
2. Parse HTML with Cheerio
3. Extract from each job card:
   - Title, company, salary, description
   - Application URL (remote: true)
4. Normalize to Opportunity schema (type: "job")
5. Check for duplicates
6. Generate embeddings
7. Store in DB
```

---

## Part 7: SUCCESS METRICS

### Authentication
- ✅ Users can register & login
- ✅ JWT tokens work correctly
- ✅ Protected routes return 401 when no token
- ✅ User preferences saved & retrieved

### Scrapers
- ✅ Each scraper runs daily without errors
- ✅ Duplicates detected and skipped
- ✅ 100+ opportunities per source weekly
- ✅ All opportunities have embeddings
- ✅ Scrape time < 5 minutes per source

### Notifications
- ✅ Welcome email sent on registration
- ✅ Daily digest sent at scheduled time
- ✅ Deadline alerts sent 7 days early
- ✅ 95%+ email delivery rate
- ✅ Users can opt-in/out

---

## Part 8: RISKS & MITIGATION

| Risk | Impact | Mitigation |
|------|--------|-----------|
| Scraper breaks (site change) | High | Regular monitoring, multiple sources |
| Rate limiting / IP block | High | Implement backoff, rotate IPs |
| Email bounce rate | Medium | Verify emails, monitor deliverability |
| Auth token leakage | High | HTTPS only, short expiry, refresh tokens |
| Duplicate data | Medium | URL-based deduplication, fuzzy matching |
| OpenAI API costs | Medium | Batch embeddings, cache results |

---

## Part 9: QUICK START CHECKLIST

Before implementation:
- [ ] Read this entire document
- [ ] Review current database schema
- [ ] Check API endpoint structure
- [ ] Review React component structure
- [ ] Install recommended dependencies
- [ ] Set up `.env` variables
- [ ] Create feature branches (auth, scrapers, notifications)

---

## Next Steps

**Ready to implement?** Start with Phase 1 (Authentication):

1. First, I'll create the User model
2. Then auth service with JWT
3. Then auth routes
4. Then frontend login/register pages
5. Finally, link existing features to auth

**Let me know when you're ready to begin!** 🚀