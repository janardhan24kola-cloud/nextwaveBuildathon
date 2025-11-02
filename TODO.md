# OpportuneAI — Project Status and Ordered TODOs

Source of truth: `README.md` and `IMPLEMENTATION_PLAN.md`. This file reflects current code status and the remaining work in priority order.

## Completed (based on code)
- ✅ Backend auth routes: register, login, logout, get/update profile, update email preferences (`backend/src/routes/auth.js`)
- ✅ JWT middleware and token generation (`backend/src/middleware/authMiddleware.js`)
- ✅ User model with preferences and emailNotifications (`backend/src/models/User.js`)
- ✅ Bookmarks API protected and JWT-based (`backend/src/routes/bookmarks.js`)
- ✅ Opportunities API: filters, natural language search, semantic search, CRUD (`backend/src/routes/opportunities.js` + `services/opportunityService.js`)
- ✅ OpenAI integration: embeddings, summaries, NL parsing (`backend/src/config/openai.js` used by services)
- ✅ Frontend auth integration with token interceptor (`frontend/src/services/api.js`)
- ✅ Frontend pages: `LoginPage`, `RegisterPage`, `ProfilePage` with profile and email preferences
- ✅ Scraper framework: base class, manager, Devpost/Internshala/RemoteOK scaffolds, scraping logs, dedup (URL + fuzzy), CRON job (`backend/src/scrapers/*`, `jobs/scraper-job.js`)

## Gaps / Not Yet Done (from code review)
- ~~Scraper inserts do not generate embeddings before storing~~ ✅ FIXED: Batch embeddings implemented
- ~~No email service/provider integration or email queue processing~~ ✅ FIXED: Resend + BullMQ implemented
- ~~No explicit rate limiting for API endpoints~~ ✅ FIXED: Rate limiting added
- ~~No health/readiness endpoints or basic metrics~~ ✅ FIXED: Health/ready endpoints + metrics added
- Legacy bookmark API methods still exported on the client (back-compat stubs)
- Environment and security hardening for production (JWT secret, HTTPS, CORS policy)
- ~~Scraper status endpoint and scrape stats API not exposed~~ ✅ FIXED: Status/stats API + UI implemented

## Ordered TODOs

### 1) Authentication & Authorization hardening
- [ ] Verify auth flows end-to-end (error states, expiry handling)
- [x] Enforce strong password policy (min 8 chars + complexity) in validation
- [x] Ensure CORS and security headers for production build

### 2) Bookmarks finalization
- [x] Remove legacy client methods using userId params; ensure components use JWT-based endpoints only
- [ ] Data backfill/migration plan if legacy bookmarks exist

### 3) Scraper pipeline completeness
- [x] Generate embeddings when storing scraper-created opportunities (with retry + logging)
- [x] Batch embeddings when feasible to reduce OpenAI cost ✅ COMPLETED
- [x] Expose scrape statistics via API (counts, errors, durations)
- [x] Add manual trigger and status API for scrapers

### 4) Email notifications (Phase 3) ✅ COMPLETED
- [x] Choose provider (Resend) and configure credentials
- [x] Implement `emailService` and templates (welcome, daily digest, deadline alert, new match, verification)
- [x] Implement notification service with triggers and preference checks
- [x] Add BullMQ queue for email sending with retry + DLQ

### 5) Performance, reliability, and safety
- [ ] Add/verify DB indexes: `type`, `domain`, `location`, `createdAt`; bookmarks unique `(userId, opportunityId)`
- [x] Add basic rate limiting on search endpoints
- [ ] Standardize error payloads and timeouts across routes
- [ ] Input validation coverage audit (Joi) on all mutating endpoints

### 6) Observability and operations
- [x] Add health (`/health`) and readiness (`/ready`) endpoints
- [x] Structured logging and minimal metrics (req count, latency, error rate) ✅ COMPLETED
- [x] Scraper alerting on repeated failures (≥3 consecutive) ✅ COMPLETED

### 7) Frontend UX polish
- [ ] Guard protected pages; redirect when not authenticated
- [ ] Persist filters per session and minor UX polish in `ProfilePage`

### 8) Documentation & environment
- [x] Ensure `.env.example` includes JWT, email, and scraping variables
- [x] Update `README.md` with auth, scraper CRON usage, and manual run instructions
- [x] Add short scraper runbook (manual run, logs, common failures)

### 9) Deployment readiness
- [ ] Environment-specific configs (dev/staging/prod) and secure `JWT_SECRET`
- [ ] Frontend build pipeline and `VITE_API_URL` config
- [ ] MongoDB backup/restore notes
- [ ] OpenAI usage guardrails (batching and caps)

---

This TODO list will be updated as items are completed or reprioritized.

---

## Project Completion Plan (Time‑boxed)

### Week 1 — Hardening & Core Ops
- Authentication & Bookmarks
  - Verify auth flows (expiry, error states) and protect routes
  - Remove any lingering legacy usages in UI; confirm JWT-only flows
  - Draft bookmark data backfill/migration plan
- Ops & Safety
  - DB index audit and add missing indexes
  - Standardize error payloads and timeouts; expand Joi validation
  - Basic metrics scaffold and structured logs (API + scrapers)
 - Testing
   - Backend: register/login/logout, 401 on protected routes w/o JWT, token expiry
   - Backend: bookmarks CRUD gated by JWT, legacy endpoints not reachable
   - Frontend: protected pages redirect unauthenticated; token refresh/expiry UX
   - Ops: verify indexes exist; error payload shape consistent; Joi rejects bad input
   - Observability: health/ready endpoints respond; logs include request id and error fields
Deliverables: Auth E2E verified, indexes updated, error/validation baseline, metrics/logging scaffold, migration plan drafted.

### Week 2 — Scrapers & Notifications Foundations ✅ COMPLETED
- Scrapers ✅
  - ✅ Batch embeddings for scraper inserts; measure cost/latency impact
  - ✅ Expose scraper status/stats in UI (simple admin view or API docs)
  - ✅ Add alerting on consecutive failures (≥3) via logs and notifier stub
- Email Notifications ✅
  - ✅ Integrate email provider (Resend) and secrets
  - ✅ Implement `emailService` and templates (welcome, digest, alerts)
  - ✅ Add BullMQ queue, retry, DLQ; wire triggers and preference checks

Deliverables: ✅ Batch embeddings live, scraper visibility improved, email sending functional with queue + retries.

**Testing Guide:** See `TESTING_WEEK2.md` for comprehensive testing instructions.

### Week 3 — UX Polish, Docs, and Release Readiness
- Frontend UX
  - Guard protected pages; filter persistence and profile polish
- Docs & Environment
  - Update `.env.example`, `README.md`, and add scraper runbook
  - Deployment notes (Vite `VITE_API_URL`, prod CORS, HTTPS)
- Deployment
  - Environment configs for dev/staging/prod
  - MongoDB backup/restore plan
  - OpenAI usage guardrails (caps + monitoring)

Deliverables: Polished UX, complete docs, configured environments, and deployment checklist completed.

### Exit Criteria (Go/No-Go)
- Auth and protected routes verified; no legacy auth paths
- Scrapers run daily; embeddings generated; stats visible; alerts in place
- Email notifications deliver reliably with retries; preferences respected
- Monitoring/logging present; health/readiness pass in staging
- Documentation up to date; deployment validated end-to-end


