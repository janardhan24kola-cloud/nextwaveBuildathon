# 🔑 Adding SERP API Key - Quick Guide

## The Error
```
⚠️  SERPAPI_API_KEY not configured. Discovery service will be disabled.
```

This means your `.env` file doesn't have the `SERPAPI_API_KEY` variable set.

## ✅ Solution

### Step 1: Get Your SERP API Key

1. **Sign Up**: Go to https://serpapi.com and create a free account
2. **Get API Key**: 
   - Navigate to https://serpapi.com/dashboard
   - Copy your API key (looks like: `abc123def456ghi789...`)

### Step 2: Add to .env File

**Option A: Use the Setup Script (Easiest)**
```powershell
# Run this from project root
.\setup-serpapi.ps1
```

**Option B: Manually Add to .env**

1. Open `.env` file in the project root: `C:\Buildons\open ai\open ai\.env`
2. Add this line at the end:
   ```env
   SERPAPI_API_KEY=your_actual_api_key_here
   ```
3. Replace `your_actual_api_key_here` with your actual SERP API key

**Example .env file:**
```env
MONGODB_URI=mongodb+srv://...
GEMINI_API_KEY=your_gemini_key
JWT_SECRET=your_secret
SERPAPI_API_KEY=abc123def456ghi789  # <-- Add this line
```

### Step 3: Restart Backend Server

After adding the key, **restart your backend server**:

```bash
# Stop the current server (Ctrl+C)
# Then restart:
cd backend
npm start
```

## ✅ Verification

After restarting, you should **NOT** see this warning:
```
⚠️  SERPAPI_API_KEY not configured
```

Instead, you should see SERP API integration working in your search results!

## 🎯 What This Enables

Once configured, SERP API will:
- ✅ Provide live Google search results when local database results are limited
- ✅ Enhance search for specialized terms (like "quantum internships")
- ✅ Enable discovery service to find new opportunities
- ✅ Expand search coverage beyond your local database

## 💰 Free Tier Limits

- **100 searches/month** (free tier)
- Use strategically for best results
- Consider upgrading if you need more searches

---

**Need Help?**
- SERP API Docs: https://serpapi.com/search-api
- Dashboard: https://serpapi.com/dashboard

