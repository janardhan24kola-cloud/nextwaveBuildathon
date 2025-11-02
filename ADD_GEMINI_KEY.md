# 🔑 Adding Gemini API Key - Quick Guide

## The Error
```
⚠️ Failed to process chat message
Error: GEMINI_API_KEY environment variable is not set
```

This means your `.env` file doesn't have the `GEMINI_API_KEY` variable set.

## ✅ Solution

### Step 1: Get Your Gemini API Key

1. **Sign Up**: Go to https://makersuite.google.com/app/apikey (Google AI Studio)
2. **Get API Key**: 
   - Sign in with your Google account
   - Click "Create API Key" or use existing key
   - Copy your API key (looks like: `AIzaSy...`)

**Alternative**: Go to https://aistudio.google.com/apikey

### Step 2: Add to .env File

**Option A: Use the Setup Script (Easiest)**
```powershell
# Run this from project root
.\setup-gemini.ps1
```

**Option B: Manually Add to .env**

1. Open `.env` file in the project root: `C:\Buildons\open ai\open ai\.env`
2. Add this line at the end:
   ```env
   GEMINI_API_KEY=your_actual_gemini_api_key_here
   ```
3. Replace `your_actual_gemini_api_key_here` with your actual Gemini API key

**Example .env file:**
```env
MONGODB_URI=mongodb+srv://...
JWT_SECRET=your_secret
GEMINI_API_KEY=AIzaSy...  # <-- Add this line
SERPAPI_API_KEY=abc123...  # Optional
RESEND_API_KEY=re_...  # Optional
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

After restarting, try chatting again. You should **NOT** see this error:
```
⚠️ Failed to process chat message
```

Instead, the AI should respond to your messages!

## 🎯 What This Enables

Once configured, Gemini AI will:
- ✅ Power the chat assistant
- ✅ Provide semantic search for opportunities
- ✅ Generate embeddings for recommendations
- ✅ Parse natural language queries
- ✅ Analyze opportunity relevance

## 💰 Free Tier Limits

- **Free tier available** (generous limits)
- Rate limits may apply based on usage
- Check Google AI Studio dashboard for quota

---

**Need Help?**
- Google AI Studio: https://aistudio.google.com/
- Gemini API Docs: https://ai.google.dev/docs
- Get API Key: https://makersuite.google.com/app/apikey

