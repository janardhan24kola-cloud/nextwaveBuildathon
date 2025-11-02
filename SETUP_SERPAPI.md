# 🔑 Setting Up SerpApi for Discovery

## Quick Setup Guide

### Step 1: Get Your SerpApi Key

1. **Sign Up**: Go to [https://serpapi.com](https://serpapi.com)
2. **Create Account**: Sign up for a free account
3. **Get API Key**: 
   - Navigate to your dashboard
   - Copy your API key (looks like: `abc123def456...`)

### Step 2: Add to .env File

1. **Navigate to project root**:
   ```bash
   cd "C:\Buildons\open ai\open ai"
   ```

2. **Create or edit `.env` file**:
   - If `.env` doesn't exist, create it
   - Add this line:
     ```env
     SERPAPI_API_KEY=your_serpapi_key_here
     ```
   - Replace `your_serpapi_key_here` with your actual key

3. **Example `.env` file**:
   ```env
   MONGODB_URI=mongodb+srv://...
   GEMINI_API_KEY=your_gemini_key
   JWT_SECRET=your_secret
   SERPAPI_API_KEY=abc123def456ghi789  # <-- Add this line
   ```

### Step 3: Test Discovery

```bash
cd backend
npm run discovery
```

You should see:
```
🔍 Starting URL Discovery Process...
📋 Running 22 discovery queries...
  🔍 Discovering from: "site:devpost.com hackathon 2025"...
    ✓ Found 45 results from SerpApi
    ✓ Discovered 38 new URLs...
```

## 📊 Free Tier Limits

- **Free Plan**: 100 searches/month
- **Discovery Usage**: ~20 queries per run
- **Daily Runs**: 20 queries × 30 days = 600 queries/month
- ⚠️ **Note**: Free tier may not support daily runs. Consider:
  - Running discovery manually when needed
  - Upgrading to a paid plan for automated discovery

## 🎯 What Discovery Does

Once configured, discovery will:

1. **Search** for opportunities using 22 predefined queries
2. **Extract** URLs from search results
3. **Store** discovered URLs in MongoDB (`serpresults` collection)
4. **Queue** URLs from known sources (devpost, internshala, etc.)
5. **Auto-scrape** queued URLs during regular scraper runs

## ✅ Verification

After adding your key, verify it works:

```bash
cd backend
npm run discovery
```

**Success looks like**:
- ✅ No "SERPAPI_API_KEY not configured" warning
- ✅ "Starting URL Discovery Process..."
- ✅ URLs being discovered and queued

**If you see errors**:
- Double-check your API key is correct
- Make sure `.env` file is in project root (not in `backend/`)
- Restart your terminal/command prompt

## 🔧 Technical Implementation

The discovery service uses **direct HTTP requests** to SerpApi's REST API:

```javascript
GET https://serpapi.com/search.json?q=query&api_key=key&engine=google&num=50
```

This approach:
- ✅ No extra dependencies needed (uses axios already in project)
- ✅ Simple and straightforward
- ✅ Easy to debug and test
- ✅ Follows SerpApi's recommended REST API pattern

## 🔗 Need Help?

- SerpApi Docs: https://serpapi.com/search-api
- SerpApi REST API: https://serpapi.com/search-api
- SerpApi Dashboard: https://serpapi.com/dashboard
- Support: support@serpapi.com

---

**Next Steps**: Once discovery is working, the system will automatically find new opportunity URLs and queue them for scraping! 🚀

