# Frontend-Backend Endpoint Connections

## ✅ All Connected Endpoints

### Authentication Endpoints (`/api/auth`)
- ✅ `POST /register` - Connected in RegisterPage.jsx
- ✅ `POST /login` - Connected in LoginPage.jsx  
- ✅ `POST /logout` - Connected in Header.jsx
- ✅ `GET /profile` - Connected in App.jsx (auto-load) and ProfilePage.jsx
- ✅ `PUT /profile` - Connected in ProfilePage.jsx
- ✅ `PUT /preferences` - Connected in ProfilePage.jsx

### Opportunities Endpoints (`/api/opportunities`)
- ✅ `GET /` - Connected in HomePage.jsx and FilterPanel.jsx
- ✅ `POST /search` - Connected in SearchBar.jsx
- ✅ `POST /semantic-search` - Available in API (used internally by search endpoint)
- ✅ `GET /:id` - Available in API (not used - detail page not implemented)
- ✅ `POST /` - Available in API (admin endpoint - not used in MVP)
- ✅ `PUT /:id` - Available in API (admin endpoint - not used in MVP)
- ✅ `DELETE /:id` - Available in API (admin endpoint - not used in MVP)

### Bookmarks Endpoints (`/api/bookmarks`)
- ✅ `GET /my-bookmarks` - Connected in BookmarksPage.jsx
- ✅ `GET /check/:opportunityId` - Connected in OpportunityCard.jsx (checks bookmark status)
- ✅ `POST /` - Connected in OpportunityCard.jsx (add bookmark)
- ✅ `DELETE /:opportunityId` - Connected in OpportunityCard.jsx (remove bookmark)

### Scraper Endpoints (`/api/scrapers`)
- ✅ `GET /status` - Connected in ScraperStatsPage.jsx
- ✅ `GET /stats` - Connected in ScraperStatsPage.jsx
- ✅ `GET /logs` - Connected in ScraperStatsPage.jsx
- ✅ `POST /run` - Connected in ScraperStatsPage.jsx (run all scrapers)
- ✅ `POST /run/:source` - Connected in ScraperStatsPage.jsx (run specific scraper)
- ✅ `GET /queue-stats` - Connected in ScraperStatsPage.jsx (email queue stats)

### System Endpoints
- ℹ️ `GET /health` - Backend health check (not used in frontend)
- ℹ️ `GET /ready` - Backend readiness check (not used in frontend)
- ℹ️ `GET /metrics` - Backend metrics (dev only, not used in frontend)

## Error Handling
- ✅ All endpoints have consistent error handling
- ✅ Error messages extracted from backend response structure: `error.response?.data?.error?.message`
- ✅ 401 errors automatically trigger logout and token cleanup
- ✅ All API calls handle network errors gracefully

## Data Flow Verification
- ✅ Opportunities loaded on HomePage mount
- ✅ Filters properly clean empty values before API calls
- ✅ Search uses natural language processing
- ✅ Bookmarks checked on OpportunityCard mount (if authenticated)
- ✅ Profile loads automatically on app start if token exists
- ✅ Scraper stats page loads all data including queue stats (optional)

## Notes
- Admin endpoints (create/update/delete opportunities) are available but not used in MVP frontend
- Semantic search is used internally by the search endpoint when keywords are detected
- Email queue stats are optional and fail silently if not available
- All protected endpoints properly handle authentication tokens

