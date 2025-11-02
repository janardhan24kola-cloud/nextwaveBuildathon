# 💬 AI Chat Feature - Implementation Guide

## Overview

An AI chat assistant has been added to OpportuneAI using Gemini AI. Users can now interact with an AI assistant to get help finding opportunities, ask questions about job searching, and receive guidance through the platform.

---

## 🎯 What Was Added

### Backend

1. **Chat API Endpoint** (`backend/src/routes/chat.js`)
   - `POST /api/chat` - Send messages to Gemini AI
   - Requires authentication (JWT token)
   - Accepts: `{ message: string, conversationHistory?: array }`
   - Returns: `{ response: string, conversationId: string }`

2. **Chat Function** (`backend/src/config/openai.js`)
   - `chatWithGemini(message, conversationHistory, user)` - Main chat function
   - Uses Gemini 2.5 Flash model
   - Includes user profile context for personalized responses
   - Maintains conversation history (last 10 messages)
   - Configured with temperature: 0.7, max tokens: 1024

3. **Route Registration** (`backend/src/index.js`)
   - Added `chatRouter` to routes
   - Registered at `/api/chat`

### Frontend

1. **Chat Page Component** (`frontend/src/pages/ChatPage.jsx`)
   - Beautiful chat UI with message bubbles
   - User and assistant messages styled differently
   - Loading indicators during AI responses
   - Error handling and display
   - Auto-scroll to latest message
   - Clear chat functionality
   - Helpful tips and example questions

2. **Chat API Service** (`frontend/src/services/api.js`)
   - `chatAPI.sendMessage(message, conversationHistory)` - Send chat messages

3. **Routing** (`frontend/src/App.jsx`)
   - Added ChatPage import
   - Added routing for 'chat' page
   - Integrated with navigation

4. **Navigation** (`frontend/src/components/Header.jsx`)
   - Added "💬 AI Chat" button in header
   - Purple-themed button for visibility

---

## 🚀 How to Use

### For Users

1. **Access Chat**:
   - Click the "💬 AI Chat" button in the header
   - Or navigate to the chat page

2. **Chat with AI**:
   - Type your question or message
   - Click "📤 Send" or press Enter
   - Wait for AI response
   - Continue the conversation

3. **Example Questions**:
   - "What opportunities match my skills?"
   - "How do I improve my profile?"
   - "Tell me about remote software engineering jobs"
   - "What skills are in demand for data science?"
   - "Help me find AI internships"

### Features

- **Conversation History**: AI remembers the last 10 messages in the conversation
- **User Context**: AI has access to user's profile (skills, domains, preferences) for personalized responses
- **Error Handling**: Shows friendly error messages if something goes wrong
- **Loading States**: Shows typing indicators while AI is processing
- **Clear Chat**: Reset conversation with one click

---

## 🔧 Technical Details

### API Endpoint

**POST `/api/chat`**

**Headers:**
```
Authorization: Bearer <JWT_TOKEN>
Content-Type: application/json
```

**Request Body:**
```json
{
  "message": "What opportunities match my skills?",
  "conversationHistory": [
    { "role": "user", "content": "Hello" },
    { "role": "assistant", "content": "Hi! How can I help?" }
  ]
}
```

**Response:**
```json
{
  "response": "Based on your profile...",
  "conversationId": "request-id"
}
```

### Gemini Configuration

- **Model**: `gemini-2.5-flash`
- **Temperature**: 0.7 (balanced creativity)
- **Top K**: 40
- **Top P**: 0.95
- **Max Output Tokens**: 1024

### User Context

The AI receives user profile information when available:
- Skills
- Preferred Domains
- Preferred Opportunity Types
- Preferred Locations
- Career Goals

This allows for personalized, context-aware responses.

---

## 📁 Files Created/Modified

### New Files
- `backend/src/routes/chat.js` - Chat API endpoint
- `frontend/src/pages/ChatPage.jsx` - Chat UI component

### Modified Files
- `backend/src/config/openai.js` - Added `chatWithGemini()` function
- `backend/src/index.js` - Registered chat router
- `frontend/src/services/api.js` - Added chatAPI
- `frontend/src/App.jsx` - Added chat routing
- `frontend/src/components/Header.jsx` - Added chat button

---

## ✅ Testing

### Test the Chat Feature

1. **Start Backend Server**:
   ```bash
   cd backend
   npm start
   ```

2. **Start Frontend Server**:
   ```bash
   cd frontend
   npm run dev
   ```

3. **Test in Browser**:
   - Log in to the application
   - Click "💬 AI Chat" button
   - Try asking questions like:
     - "What opportunities are available?"
     - "How do I update my profile?"
     - "Tell me about internships in AI"

### Expected Behavior

- ✅ Chat page loads with welcome message
- ✅ User can type and send messages
- ✅ AI responds with helpful answers
- ✅ Conversation history is maintained
- ✅ Error messages display if API fails
- ✅ Loading indicators show during processing

---

## 🐛 Troubleshooting

### Chat Not Working?

1. **Check GEMINI_API_KEY**:
   - Ensure `GEMINI_API_KEY` is set in `.env` file
   - Restart backend server after adding key

2. **Check Authentication**:
   - User must be logged in (JWT token required)
   - Check browser console for 401 errors

3. **Check Network**:
   - Verify backend server is running
   - Check API URL in frontend `.env` (should be `http://localhost:3001/api`)

4. **Check Console Logs**:
   - Backend logs will show chat errors
   - Frontend console will show API errors

### Common Issues

**"GEMINI_API_KEY environment variable is not set"**
- Add your Gemini API key to `.env` file
- Get key from: https://makersuite.google.com/app/apikey

**"Failed to get response from AI"**
- Check Gemini API quota/limits
- Verify API key is valid
- Check backend logs for detailed error

**Chat messages not appearing**
- Check browser console for errors
- Verify API endpoint is accessible
- Check network tab in browser DevTools

---

## 🎨 UI Features

- **Message Bubbles**: Different styles for user (blue) and assistant (gray) messages
- **Timestamps**: Each message shows when it was sent
- **Icons**: User (👤) and Assistant (🤖) icons for clarity
- **Auto-scroll**: Automatically scrolls to latest message
- **Loading Indicator**: Animated dots while AI is thinking
- **Error Display**: Red error messages if something fails
- **Clear Button**: Reset conversation easily
- **Tips Section**: Helpful example questions

---

## 🔒 Security

- **Authentication Required**: Only logged-in users can chat
- **JWT Token**: Automatically included in requests
- **Input Validation**: Messages are validated before sending
- **Rate Limiting**: Could be added to prevent abuse (future enhancement)

---

## 🚀 Future Enhancements

Potential improvements:
- [ ] Save chat history to database
- [ ] Multiple chat sessions/conversations
- [ ] File uploads (resume analysis)
- [ ] Voice input/output
- [ ] Suggested responses/quick replies
- [ ] Chat export/download
- [ ] Integration with opportunity search (AI can trigger searches)
- [ ] Rate limiting for chat endpoint

---

## 📚 Related Documentation

- **Gemini API Docs**: https://ai.google.dev/docs
- **Backend Routes**: See `backend/src/routes/chat.js`
- **Frontend Components**: See `frontend/src/pages/ChatPage.jsx`

---

**Enjoy chatting with your AI assistant! 🤖💬**

