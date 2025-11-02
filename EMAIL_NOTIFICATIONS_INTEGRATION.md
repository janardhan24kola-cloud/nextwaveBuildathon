# 📧 Email & Notifications Integration Guide

## Overview

This document explains where email and notification functionality is integrated in the application and how to fix issues.

---

## 🔍 Where Email/Notifications Are Integrated

### **Frontend Integration**

#### 1. **Notifications Page** (`frontend/src/pages/NotificationsPage.jsx`)
   - **Location**: `frontend/src/pages/NotificationsPage.jsx`
   - **Purpose**: Displays deadline alerts for bookmarked opportunities
   - **Current Behavior**:
     - Shows deadline alerts for opportunities with deadlines within 7 days
     - Calculates alerts locally from bookmarked opportunities
     - Does NOT show email delivery status or backend notifications
   - **Integration Points**:
     - Fetches bookmarks: `bookmarksAPI.getMyBookmarks()`
     - Fetches opportunities: `opportunitiesAPI.getById()`
   - **Issue**: Only shows local deadline calculations, not actual email notifications

#### 2. **Profile Page** (`frontend/src/pages/ProfilePage.jsx`)
   - **Location**: `frontend/src/pages/ProfilePage.jsx` (lines 395-450)
   - **Purpose**: User email notification preferences
   - **Features**:
     - Enable/disable email notifications toggle
     - Daily digest checkbox
     - Deadline alerts checkbox
     - New match notifications checkbox
     - Email frequency selector (daily/weekly)
   - **Integration Points**:
     - Updates preferences: `authAPI.updateProfile()`
     - Saves to: `user.emailNotifications` in database

#### 3. **Header Component** (`frontend/src/components/Header.jsx`)
   - **Location**: `frontend/src/components/Header.jsx` (line 38)
   - **Purpose**: Navigation link to notifications page
   - **Integration**: `onNotificationsClick` prop triggers navigation

#### 4. **App Router** (`frontend/src/App.jsx`)
   - **Location**: `frontend/src/App.jsx` (lines 82-83)
   - **Purpose**: Routes to notifications page
   - **Integration**: `currentPage === 'notifications'` shows NotificationsPage

---

### **Backend Integration**

#### 1. **Email Service** (`backend/src/services/emailService.js`)
   - **Location**: `backend/src/services/emailService.js`
   - **Purpose**: Sends emails using Resend API
   - **Required**: `RESEND_API_KEY` in `.env`
   - **Features**:
     - Welcome emails
     - Daily digest emails
     - Deadline alert emails
     - Scraper alert emails (admin)
   - **Status**: ❌ **NOT CONFIGURED** (RESEND_API_KEY missing)

#### 2. **Notification Service** (`backend/src/services/notificationService.js`)
   - **Location**: `backend/src/services/notificationService.js`
   - **Purpose**: Finds matching opportunities and triggers email notifications
   - **Functions**:
     - `sendDailyDigestToUser(userId)` - Sends daily digest to a user
     - `sendDeadlineAlerts()` - Sends deadline alerts to all eligible users
     - `sendDailyDigestsToAllUsers()` - Sends digests to all eligible users
   - **Status**: ✅ **IMPLEMENTED** (but needs email service configured)

#### 3. **Email Queue** (`backend/src/services/emailQueue.js`)
   - **Location**: `backend/src/services/emailQueue.js`
   - **Purpose**: Queues emails using Redis/BullMQ for async processing
   - **Required**: 
     - `REDIS_HOST` or `REDIS_URL` in `.env`
     - `RESEND_API_KEY` in `.env`
   - **Status**: ❌ **NOT CONFIGURED** (Redis and/or RESEND_API_KEY missing)

#### 4. **Auth Routes** (`backend/src/routes/auth.js`)
   - **Location**: `backend/src/routes/auth.js` (lines 262-266)
   - **Purpose**: Updates user email notification preferences
   - **Endpoint**: `PUT /api/auth/profile`
   - **Fields**:
     - `emailNotifications.enabled`
     - `emailNotifications.dailyDigest`
     - `emailNotifications.deadlineAlerts`
     - `emailNotifications.newMatches`
     - `emailNotifications.frequency`
   - **Status**: ✅ **WORKING**

#### 5. **Main Server** (`backend/src/index.js`)
   - **Location**: `backend/src/index.js` (lines 229-240)
   - **Purpose**: Initializes email queue worker on startup
   - **Status Check**:
     ```javascript
     if (process.env.REDIS_HOST && process.env.RESEND_API_KEY) {
       startEmailWorker();
     } else {
       console.log('ℹ️  Email queue disabled (Redis and Resend API key not configured)');
     }
     ```
   - **Current Status**: ❌ **DISABLED** (missing configuration)

---

## ❌ Current Issues

### Issue 1: RESEND_API_KEY Not Configured
- **Problem**: Email service requires `RESEND_API_KEY` but it's missing from `.env`
- **Impact**: All emails fail silently
- **Fix**: Add `RESEND_API_KEY=re_...` to `.env` file
- **See**: `ADD_EMAIL_SETUP.md` for setup instructions

### Issue 2: Redis Not Configured (Optional but Recommended)
- **Problem**: Email queue requires Redis for async processing
- **Impact**: Emails will send synchronously (slower, may timeout)
- **Fix**: Add `REDIS_HOST=...` or `REDIS_URL=...` to `.env` file
- **Note**: Can work without Redis, but not recommended for production

### Issue 3: Frontend Not Showing Email Status
- **Problem**: `NotificationsPage` only shows deadline calculations, not actual email delivery status
- **Impact**: Users can't see if emails were sent or failed
- **Fix**: Need to create backend API endpoint to fetch notification history
- **Status**: Not yet implemented

### Issue 4: No Cron Job for Daily Digests
- **Problem**: Daily digest emails need to be triggered by a scheduled job
- **Impact**: Daily digests won't send automatically
- **Fix**: Need to set up cron job calling `sendDailyDigestsToAllUsers()`
- **Status**: Not yet implemented

---

## 🔧 How to Fix

### Step 1: Add RESEND_API_KEY to .env

```env
# Get your key from https://resend.com/api-keys
RESEND_API_KEY=re_your_actual_key_here
FROM_EMAIL=noreply@yourdomain.com  # Or onboarding@resend.dev for testing
```

### Step 2: (Optional) Add Redis Configuration

```env
REDIS_HOST=localhost:6379
# Or for Redis Cloud:
REDIS_URL=redis://your-redis-host:6379
```

### Step 3: Restart Backend Server

After adding configuration:
```bash
cd backend
npm start
```

You should see:
```
✓ Email queue worker started
```

### Step 4: Enable Email Notifications in Profile

1. Go to Profile page
2. Enable "Email notifications" toggle
3. Check desired notification types:
   - Daily digest
   - Deadline alerts
   - New match notifications
4. Save preferences

---

## 📊 Current Status Summary

| Component | Status | Issue |
|-----------|--------|-------|
| Frontend Notifications Page | ⚠️ Working (limited) | Only shows local deadline calculations |
| Frontend Profile Preferences | ✅ Working | Can enable/disable email notifications |
| Backend Email Service | ❌ Not Working | Missing RESEND_API_KEY |
| Backend Notification Service | ✅ Implemented | Ready but needs email service |
| Email Queue Worker | ❌ Disabled | Missing RESEND_API_KEY and/or Redis |
| Auth API (preferences) | ✅ Working | Saves preferences correctly |

---

## 🚀 Next Steps

1. **Immediate Fix**: Add `RESEND_API_KEY` to `.env` file
2. **Recommended**: Set up Redis for email queue
3. **Future Enhancement**: Create notification history API
4. **Future Enhancement**: Set up cron job for daily digests
5. **Future Enhancement**: Show email delivery status in frontend

---

## 📝 Testing Email Notifications

### Test Welcome Email (Manual)
```javascript
// In backend console or test script:
const { sendWelcomeEmail } = require('./services/emailService');
await sendWelcomeEmail('test@example.com', 'Test User');
```

### Test Daily Digest (Manual)
```javascript
const { sendDailyDigestToUser } = require('./services/notificationService');
await sendDailyDigestToUser('user-id-here');
```

### Check Email Delivery
- Go to https://resend.com/emails
- See delivery status and any errors
- Check spam folder if email doesn't arrive

---

## 📚 Related Files

- **Frontend**:
  - `frontend/src/pages/NotificationsPage.jsx` - UI for notifications
  - `frontend/src/pages/ProfilePage.jsx` - Email preferences UI
  - `frontend/src/components/Header.jsx` - Navigation to notifications

- **Backend**:
  - `backend/src/services/emailService.js` - Email sending
  - `backend/src/services/notificationService.js` - Notification logic
  - `backend/src/services/emailQueue.js` - Email queue system
  - `backend/src/routes/auth.js` - User preferences API

