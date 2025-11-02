# 📧 Email Notifications Setup Guide

## The Issue
Email notifications are not working because `RESEND_API_KEY` is not configured in your `.env` file.

## ✅ Solution

### Step 1: Get Your Resend API Key

1. **Sign Up**: Go to https://resend.com and create a free account
2. **Get API Key**: 
   - Navigate to https://resend.com/api-keys
   - Create a new API key
   - Copy your API key (looks like: `re_abc123def456...`)

### Step 2: Configure Email Settings

**Add to `.env` file:**

```env
# Email Configuration (Resend)
RESEND_API_KEY=re_your_actual_api_key_here
FROM_EMAIL=noreply@yourdomain.com  # Optional: your verified domain email

# Frontend URL (for email links)
FRONTEND_URL=http://localhost:3000  # Update with your production URL
```

**Important Notes:**
- For **free tier**: You can use `onboarding@resend.dev` as `FROM_EMAIL` for testing
- For **production**: You need to verify a domain in Resend
- **Free tier**: 100 emails/day, 3,000/month

### Step 3: Redis Setup (Optional but Recommended)

Email notifications use a queue system that requires Redis:

**Option A: Local Redis**
```bash
# Install Redis (Windows - using WSL or Docker recommended)
# Or use Redis Cloud (free tier available)
```

**Option B: Redis Cloud (Free)**
1. Sign up at https://redis.com/cloud
2. Create a free database
3. Get connection string

**Add to `.env`:**
```env
REDIS_HOST=your-redis-host:6379
# Or
REDIS_URL=redis://your-redis-host:6379
```

### Step 4: Restart Backend Server

After adding the keys, **restart your backend server**:

```bash
# Stop the current server (Ctrl+C)
# Then restart:
cd backend
npm start
```

## ✅ Verification

After restarting, you should see one of these messages:

**If configured correctly:**
```
✓ Email queue worker started
```

**If not configured:**
```
⚠️  Email queue worker failed to start: RESEND_API_KEY not set
ℹ️  Email queue disabled (Redis and Resend API key not configured)
```

## 📧 How Email Notifications Work

### Current Implementation:

1. **Daily Digest**: Sent daily to users who opt-in
   - Contains top matching opportunities from last 24 hours
   - Based on user preferences (skills, domains, types, locations)

2. **Deadline Alerts**: Sent when opportunities are ending soon
   - Alerts for opportunities ending within 48 hours
   - Only for bookmarked opportunities or matching preferences

3. **New Match Notifications**: When new opportunities match user interests
   - Currently implemented but may need cron job setup

### Frontend Integration:

- **Notifications Page** (`frontend/src/pages/NotificationsPage.jsx`):
  - Shows deadline alerts for bookmarked opportunities
  - Currently only displays local deadline calculations
  - Does not show email delivery status or notification history

- **Profile Page** (`frontend/src/pages/ProfilePage.jsx`):
  - Has email preferences UI
  - Allows users to enable/disable:
    - Daily digest
    - Deadline alerts
    - New match notifications
  - Email frequency settings

## 🔍 Troubleshooting

### Emails Not Sending?

1. **Check `.env` file**:
   ```bash
   # Make sure these are set:
   RESEND_API_KEY=re_...
   FROM_EMAIL=noreply@... (or onboarding@resend.dev for testing)
   ```

2. **Check Backend Logs**:
   - Look for: `✓ Email queue worker started`
   - If not, check error messages

3. **Check Resend Dashboard**:
   - Go to https://resend.com/emails
   - See delivery status and any errors

4. **Test Email Sending**:
   ```javascript
   // You can manually test in backend console:
   const { sendWelcomeEmail } = require('./services/emailService');
   await sendWelcomeEmail('your-email@example.com', 'Test');
   ```

### Redis Connection Issues?

- If Redis is not configured, emails will still work but won't use queue
- Emails will be sent synchronously (may be slower)
- Recommended to set up Redis for production

### Email Preferences Not Saving?

- Check that user profile update API is working
- Verify frontend is calling `/api/auth/profile` endpoint
- Check browser console for errors

## 🚀 Next Steps

1. **Set up RESEND_API_KEY** in `.env`
2. **Restart backend server**
3. **Enable email notifications** in user profile
4. **Wait for daily digest** (or test manually)
5. **Check Resend dashboard** for delivery status

---

**Need Help?**
- Resend Docs: https://resend.com/docs
- Resend Dashboard: https://resend.com/emails
- Free Tier Limits: https://resend.com/pricing

