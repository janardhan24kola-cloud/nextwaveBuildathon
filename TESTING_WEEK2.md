# Week 2 Testing Guide

## ✅ Week 2 Completion Status

**ALL TASKS COMPLETED:**
- ✅ Batch embeddings for scraper inserts
- ✅ Scraper status/stats UI component  
- ✅ Alerting on consecutive failures (≥3)
- ✅ Resend email provider integration
- ✅ EmailService with templates
- ✅ BullMQ queue with retry & DLQ
- ✅ Notification service with preference checks

---

## 🧪 Testing Instructions

### Prerequisites

1. **Backend running** on `http://localhost:3001`
2. **Frontend running** on `http://localhost:5173` (or your Vite port)
3. **MongoDB connected**
4. **Optional but recommended:**
   - Redis running (for email queue) - defaults to `localhost:6379`
   - Resend API key (for email sending)
   - OpenAI API key (for embeddings)

---

## 📋 Test 1: Batch Embeddings

### Goal: Verify scrapers generate embeddings in batch

**Steps:**
1. Make sure backend is running
2. Run a scraper manually via API or UI
3. Watch the backend console logs

**Expected Output:**
```
🧠 Generating embeddings in batch (X items)...
✅ Batch embeddings generated successfully
```

**How to Test:**
```bash
# Via API (requires auth token)
curl -X POST http://localhost:3001/api/scrapers/run/devpost \
  -H "Authorization: Bearer YOUR_TOKEN"

# Or trigger from UI:
# 1. Login to frontend
# 2. Go to Scraper Stats page (from user menu dropdown)
# 3. Click "Run" button next to a scraper source
```

**Verify:**
- Check console logs show batch embedding generation
- Opportunities in database should have `embedding` field
- Batch processing is faster than individual (watch timing logs)

---

## 📋 Test 2: Scraper Stats UI

### Goal: View scraper statistics in frontend

**Steps:**
1. Login to the frontend
2. Click user menu (top right) → "📊 Scraper Stats"
3. You should see:
   - System status (running/not running)
   - Overall statistics cards
   - Per-source breakdown
   - Recent logs table

**What to Check:**
- ✅ Page loads without errors
- ✅ Stats cards show numbers (may be 0 if no scrapes yet)
- ✅ "Run All Scrapers" button works
- ✅ Individual scraper "Run" buttons work
- ✅ Time period selector changes stats (1, 7, 30, 90 days)
- ✅ Recent logs table shows data

**API Endpoints Used:**
- `GET /api/scrapers/status`
- `GET /api/scrapers/stats?days=7`
- `GET /api/scrapers/logs?page=1&limit=10`

---

## 📋 Test 3: Consecutive Failure Alerting

### Goal: Test that system alerts when scraper fails 3+ times

**Steps:**
1. **Create test failures** (if needed, temporarily break a scraper)
2. Trigger the scraper 3 times and let it fail
3. Check backend console logs

**Expected Output:**
```
🚨 ALERT: devpost scraper has failed 3 consecutive times!
   Last errors: [error messages]
📧 Alert email queued for admin@example.com
```

**How to Test:**
```bash
# Manually trigger same scraper 3 times (let it fail)
# Or wait for CRON to run 3 times with failures

# Check logs in backend console or:
# Check ScrapingLog collection in MongoDB
db.scrapinglogs.find({ source: 'devpost' })
  .sort({ timestamp: -1 })
  .limit(3)
```

**Verify:**
- ✅ Structured alert logged to console
- ✅ Email alert queued (if ADMIN_EMAIL is set)
- ✅ Alert only triggers after exactly 3 consecutive failures

---

## 📋 Test 4: Email Service & Templates

### Goal: Test email sending with Resend

**Setup Required:**
```env
# In backend/.env file:
RESEND_API_KEY=re_xxxxxxxxxxxxx
FROM_EMAIL=noreply@yourdomain.com
```

**Test Welcome Email:**
```javascript
// In Node.js REPL or create test script:
import * as emailService from './backend/src/services/emailService.js';

await emailService.sendWelcomeEmail(
  'test@example.com',
  'John',
  'https://yourapp.com/verify?token=abc123'
);
```

**Test Daily Digest:**
```javascript
await emailService.sendDailyDigest(
  'test@example.com',
  [
    {
      title: 'Software Engineer',
      company: 'Tech Corp',
      location: 'Remote',
      type: 'job',
      url: 'https://example.com/job1'
    }
  ],
  'John'
);
```

**Expected:**
- ✅ Email received in inbox
- ✅ HTML renders correctly (styled templates)
- ✅ Text version also included

---

## 📋 Test 5: Email Queue (BullMQ)

### Goal: Test email queue processing with Redis

**Setup Required:**
```env
# Redis must be running:
REDIS_HOST=localhost
REDIS_PORT=6379
# REDIS_PASSWORD= (if needed)
```

**Steps:**
1. Start Redis: `redis-server` (or Docker: `docker run -p 6379:6379 redis`)
2. Start backend (queue worker starts automatically)
3. Queue an email job

**Test Queueing:**
```javascript
// In Node.js or test script:
import { queueEmail } from './backend/src/services/emailQueue.js';

const result = await queueEmail('welcome', 'test@example.com', {
  firstName: 'John',
  verificationLink: null
});

console.log(result); // Should show { success: true, jobId: '...' }
```

**Check Queue Stats:**
```bash
# Via API (requires auth):
curl http://localhost:3001/api/scrapers/queue-stats \
  -H "Authorization: Bearer YOUR_TOKEN"
```

**Expected Response:**
```json
{
  "waiting": 0,
  "active": 0,
  "completed": 1,
  "failed": 0,
  "delayed": 0
}
```

**Verify:**
- ✅ Queue stats endpoint works
- ✅ Emails are processed (check worker logs)
- ✅ Failed emails go to DLQ after 3 retries
- ✅ Backend console shows: "✅ Email worker started"

---

## 📋 Test 6: Notification Service

### Goal: Test user preference-based notifications

**Steps:**
1. **Create a test user** with email preferences enabled
2. **Run scrapers** to create some opportunities
3. **Trigger notification service**

**Test Daily Digest:**
```javascript
import { sendDailyDigestToUser } from './backend/src/services/notificationService.js';

// User ID must exist in database
await sendDailyDigestToUser('USER_ID_HERE');
```

**Test Deadline Alerts:**
```javascript
import { sendDeadlineAlerts } from './backend/src/services/notificationService.js';

await sendDeadlineAlerts();
// Sends to all users with deadlineAlerts enabled
```

**Verify User Preferences:**
- User must have `emailNotifications.enabled: true`
- User must have `emailNotifications.dailyDigest: true` (for digest)
- User must have `emailNotifications.deadlineAlerts: true` (for alerts)

**Check MongoDB:**
```javascript
// In MongoDB shell:
db.users.findOne({ email: 'test@example.com' })
// Check emailNotifications field
```

---

## 📋 Test 7: Full Integration Test

### Complete End-to-End Test

**Scenario:** Run a scraper → Generate embeddings → Store → Check stats → Trigger email

**Steps:**
1. **Start everything:**
   ```bash
   # Terminal 1: Redis
   redis-server
   
   # Terminal 2: Backend
   cd backend
   npm start
   
   # Terminal 3: Frontend
   cd frontend
   npm run dev
   ```

2. **Configure environment** (backend/.env):
   ```env
   GEMINI_API_KEY=your-gemini-api-key
   RESEND_API_KEY=re_...
   FROM_EMAIL=noreply@yourdomain.com
   ADMIN_EMAIL=admin@yourdomain.com
   REDIS_HOST=localhost
   MONGODB_URI=mongodb://...
   JWT_SECRET=your-secret-key
   ```

3. **Login to frontend**

4. **Run a scraper:**
   - Go to Scraper Stats page
   - Click "Run" for "devpost"
   - Watch backend logs

5. **Check results:**
   - ✅ Opportunities appear in database
   - ✅ Stats page shows new numbers
   - ✅ Logs table shows new entry
   - ✅ Embeddings generated (check logs)

6. **Test email (if configured):**
   - Update user profile → Enable email notifications
   - Manually trigger digest or wait for scheduled send

---

## 🔍 Verification Checklist

### Backend Verification:
- [ ] Backend starts without errors
- [ ] Email worker starts (or warns if Redis missing)
- [ ] Scraper CRON scheduled (logs show: "Scraper jobs scheduled")
- [ ] API endpoints respond:
  - `GET /api/scrapers/status` → 200 OK
  - `GET /api/scrapers/stats` → 200 OK
  - `GET /api/scrapers/logs` → 200 OK
  - `POST /api/scrapers/run` → Requires auth

### Database Verification:
```javascript
// MongoDB shell checks:
db.opportunities.countDocuments() // Should have opportunities
db.scrapinglogs.countDocuments()  // Should have logs
db.opportunities.findOne({}, { embedding: 1 }) // Should have embeddings
```

### Frontend Verification:
- [ ] Login works
- [ ] Scraper Stats page accessible from user menu
- [ ] Stats display correctly
- [ ] "Run Scraper" buttons work
- [ ] No console errors

### Email Verification (if configured):
- [ ] Resend API key set
- [ ] Test email received
- [ ] Templates render correctly
- [ ] Queue processes jobs

---

## 🐛 Common Issues & Solutions

### Issue: "Email queue not started"
**Solution:** Redis not running**
```bash
# Install Redis: https://redis.io/download
# Or use Docker:
docker run -d -p 6379:6379 redis
```

### Issue: "RESEND_API_KEY not set"
**Solution:** Add to backend/.env:
```env
RESEND_API_KEY=re_xxxxxxxxxxxxx
FROM_EMAIL=noreply@yourdomain.com
```

### Issue: "Scraper Stats page not found"
**Solution:** Make sure frontend rebuilt:
```bash
cd frontend
npm run dev
```

### Issue: "Batch embeddings failed"
**Solution:** Check Gemini API key:
```env
GEMINI_API_KEY=your-gemini-api-key
```

### Issue: "Scraper returns 401"
**Solution:** Login first, get token, use in API calls:
```bash
curl -X POST http://localhost:3001/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123"}'
```

---

## 📊 Success Criteria

✅ **Week 2 is fully tested when:**
1. Batch embeddings generate successfully
2. Scraper Stats UI displays and works
3. Failure alerts trigger after 3 consecutive failures
4. Email service can send emails (with Resend configured)
5. Email queue processes jobs (with Redis running)
6. Notification service respects user preferences
7. All API endpoints respond correctly

---

## 🚀 Quick Test Commands

```bash
# Test scraper status
curl http://localhost:3001/api/scrapers/status

# Test scraper stats
curl http://localhost:3001/api/scrapers/stats?days=7

# Test health
curl http://localhost:3001/health

# Test readiness
curl http://localhost:3001/ready

# Test queue stats (requires auth)
curl http://localhost:3001/api/scrapers/queue-stats \
  -H "Authorization: Bearer YOUR_TOKEN"
```

---

**Week 2 Testing Complete!** 🎉

If all tests pass, Week 2 deliverables are fully functional and ready for production.

