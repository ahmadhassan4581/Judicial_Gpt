# 🔐 Complete Security Implementation Guide
## Supabase + Vercel Secure Architecture

This guide implements the security architecture outlined in your security report for a production-grade Supabase + Vercel application.

---

## 📋 Table of Contents

1. [Security Overview](#security-overview)
2. [Critical Security Fixes](#critical-security-fixes)
3. [Environment Variables Setup](#environment-variables-setup)
4. [API Proxy Implementation](#api-proxy-implementation)
5. [Row-Level Security (RLS)](#row-level-security-rls)
6. [HTTP Security Headers](#http-security-headers)
7. [Authentication & Token Management](#authentication--token-management)
8. [Monitoring & Logging](#monitoring--logging)
9. [Secret Rotation](#secret-rotation)
10. [Deployment Checklist](#deployment-checklist)

---

## 🎯 Security Overview

### Architecture Changes

**Before (Insecure):**
```
Browser → Direct Groq API Call (API key exposed)
Browser → Supabase (OK with RLS)
```

**After (Secure):**
```
Browser → Vercel API Proxy → Groq API (Key hidden)
Browser → Supabase (Protected by RLS)
```

### Security Layers Implemented

✅ **Layer 1:** Serverless API proxy hides sensitive API keys  
✅ **Layer 2:** Row-Level Security (RLS) on database  
✅ **Layer 3:** HTTP security headers (CSP, HSTS, etc.)  
✅ **Layer 4:** Rate limiting on API endpoints  
✅ **Layer 5:** Request validation and sanitization  
✅ **Layer 6:** Secure environment variable management  
✅ **Layer 7:** Logging and monitoring  

---

## 🔴 Critical Security Fixes

### Issue 1: Groq API Key Exposed in Client

**Problem:** `VITE_GROQ_API_KEY` was accessible in browser JavaScript.

**Solution:** Created serverless API proxy functions.

**Files Created:**
- `/api/groq-chat.js` - Non-streaming proxy
- `/api/groq-stream.js` - Streaming proxy
- `/api/_middleware.js` - Security middleware
- `/src/services/secureOpenai.js` - Secure client service

**Action Required:**
1. Update your code to import from `secureOpenai.js` instead of `openai.js`
2. Remove `VITE_GROQ_API_KEY` from client environment variables
3. Add `GROQ_API_KEY` (without VITE_) to Vercel environment variables

### Issue 2: Unsafe CSP Directives

**Problem:** Content Security Policy had `unsafe-inline` and `unsafe-eval`.

**Solution:** Updated `vercel.json` with stricter CSP.

**Changes:**
- Removed `unsafe-eval` (kept only `wasm-unsafe-eval` for React)
- Removed direct Groq API access from `connect-src`
- Added `object-src 'none'` and `upgrade-insecure-requests`

### Issue 3: Missing Rate Limiting

**Problem:** No protection against API abuse.

**Solution:** Implemented rate limiting in API proxy.

**Features:**
- 20 requests per minute per IP
- Automatic cleanup of old request records
- 429 status code with retry-after header

---

## 🔧 Environment Variables Setup

### Step 1: Update Local `.env.local`

Create or update `.env.local` with:

```bash
# CLIENT-SIDE (Exposed to browser)
VITE_SUPABASE_URL=https://your-project.supabase.co
VITE_SUPABASE_ANON_KEY=your_anon_key
VITE_IMAGE_OCR_API_URL=your_ocr_url
VITE_VOICE_API_URL=your_voice_url
VITE_WEB_SEARCH_API_URL=your_search_url

# SERVER-SIDE (Hidden from browser)
GROQ_API_KEY=your_groq_api_key
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your_anon_key
SUPABASE_SERVICE_ROLE_KEY=your_service_role_key
ALLOWED_ORIGINS=http://localhost:5173,http://localhost:3000
```

**Important:** Remove `VITE_GROQ_API_KEY` - it's now `GROQ_API_KEY` (server-only).

### Step 2: Configure Vercel Environment Variables

1. Go to Vercel Dashboard → Your Project → Settings → Environment Variables

2. Add these variables:

| Variable Name | Value | Environment | Sensitive? |
|--------------|-------|-------------|------------|
| `VITE_SUPABASE_URL` | Your Supabase URL | All | No |
| `VITE_SUPABASE_ANON_KEY` | Your anon key | All | No |
| `VITE_IMAGE_OCR_API_URL` | Your OCR URL | All | No |
| `VITE_VOICE_API_URL` | Your voice URL | All | No |
| `VITE_WEB_SEARCH_API_URL` | Your search URL | All | No |
| `GROQ_API_KEY` | Your Groq API key | All | ✅ YES |
| `SUPABASE_SERVICE_ROLE_KEY` | Service role key | Production | ✅ YES |
| `SUPABASE_JWT_SECRET` | JWT secret | Production | ✅ YES |
| `ALLOWED_ORIGINS` | Your domain(s) | Production | No |

3. Mark sensitive variables as "Sensitive" in Vercel dashboard
4. Redeploy your application

### Step 3: Update Client Code

Replace imports in files that use the AI service:

**Before:**
```javascript
import { openaiService } from './services/openai.js';
```

**After:**
```javascript
import { secureOpenaiService } from './services/secureOpenai.js';
```

**Or use alias:**
```javascript
import { secureOpenaiService as openaiService } from './services/secureOpenai.js';
```

---

## 🌐 API Proxy Implementation

### Architecture

```
Client Request → Vercel Serverless Function → External API → Response
                     ↓
              - Rate Limiting
              - Authentication Check
              - Request Validation
              - Error Sanitization
```

### Endpoints

#### 1. `/api/groq-chat` - Non-streaming Chat

**Request:**
```javascript
POST /api/groq-chat
Content-Type: application/json

{
  "messages": [
    { "role": "user", "content": "Hello" }
  ],
  "model": "openai/gpt-oss-120b",
  "temperature": 0.7,
  "max_completion_tokens": 8000
}
```

**Response:**
```javascript
{
  "choices": [{
    "message": {
      "content": "Response text"
    }
  }],
  "usage": { ... }
}
```

#### 2. `/api/groq-stream` - Streaming Chat

**Request:** Same as above

**Response:** Server-Sent Events (SSE) stream

### Security Features

✅ **Rate Limiting:** 20 requests/minute per IP  
✅ **Request Validation:** Validates all input parameters  
✅ **Error Sanitization:** Never exposes API keys in errors  
✅ **CORS Control:** Restricts origins in production  
✅ **Security Headers:** Added to all responses  

### Testing the API Proxy

**Local Testing:**
```bash
# Start development server
npm run dev

# Test the proxy
curl -X POST http://localhost:5173/api/groq-chat \
  -H "Content-Type: application/json" \
  -d '{"messages":[{"role":"user","content":"Hello"}]}'
```

**Production Testing:**
```bash
curl -X POST https://your-domain.vercel.app/api/groq-chat \
  -H "Content-Type: application/json" \
  -d '{"messages":[{"role":"user","content":"Hello"}]}'
```

---

## 🔒 Row-Level Security (RLS)

### Why RLS is Critical

RLS is your **last line of defense**. Even if:
- Someone steals a JWT token
- There's a bug in your frontend code
- An attacker bypasses client-side checks

**RLS will still prevent unauthorized data access.**

### Verification Steps

1. **Run the RLS verification script:**
   ```sql
   -- In Supabase SQL Editor, run:
   -- See RLS_SECURITY_VERIFICATION.sql
   ```

2. **Expected Results:**
   - All tables show `rowsecurity = true`
   - Each table has policies for SELECT, INSERT, UPDATE, DELETE
   - Policies use `auth.uid()` to restrict access

3. **Fix Missing Policies:**

   If any table lacks RLS, enable it:
   ```sql
   ALTER TABLE table_name ENABLE ROW LEVEL SECURITY;
   ```

   Then create policies (see `RLS_SECURITY_VERIFICATION.sql` for templates).

### Key Policy Patterns

**User Profiles:**
```sql
CREATE POLICY "Users can view own profile"
ON user_profiles FOR SELECT
USING (auth.uid() = id);
```

**Conversations:**
```sql
CREATE POLICY "Users can view own conversations"
ON conversations FOR SELECT
USING (auth.uid() = user_id);
```

**Messages (via relationship):**
```sql
CREATE POLICY "Users can view own messages"
ON messages FOR SELECT
USING (
  auth.uid() IN (
    SELECT user_id FROM conversations 
    WHERE id = messages.conversation_id
  )
);
```

### Testing RLS

1. Create two test users (User A and User B)
2. Log in as User A, create some data
3. Log in as User B
4. Try to access User A's data using direct SQL or API
5. **Verify:** User B cannot see User A's data

---

## 🛡️ HTTP Security Headers

### Updated Headers in `vercel.json`

```json
{
  "headers": [
    {
      "key": "Content-Security-Policy",
      "value": "default-src 'self'; script-src 'self' 'wasm-unsafe-eval'; style-src 'self' 'unsafe-inline'; img-src 'self' data: https: blob:; connect-src 'self' https://*.supabase.co; object-src 'none';"
    },
    {
      "key": "Strict-Transport-Security",
      "value": "max-age=63072000; includeSubDomains; preload"
    },
    {
      "key": "X-Frame-Options",
      "value": "DENY"
    },
    {
      "key": "X-Content-Type-Options",
      "value": "nosniff"
    }
  ]
}
```

### What Each Header Does

| Header | Purpose | Value |
|--------|---------|-------|
| `Content-Security-Policy` | Prevents XSS attacks | Only loads resources from trusted sources |
| `Strict-Transport-Security` | Forces HTTPS | 2-year max age + preload |
| `X-Frame-Options` | Prevents clickjacking | DENY (no iframes) |
| `X-Content-Type-Options` | Prevents MIME sniffing | nosniff |
| `Referrer-Policy` | Controls referrer info | strict-origin-when-cross-origin |
| `Permissions-Policy` | Disables unnecessary features | No camera, mic, geolocation |

### Testing Headers

**Check headers in production:**
```bash
curl -I https://your-domain.vercel.app
```

**Or use online tools:**
- https://securityheaders.com/
- https://observatory.mozilla.org/

---

## 🔑 Authentication & Token Management

### Current Implementation

**Supabase handles authentication with:**
- JWT tokens for session management
- Automatic token refresh
- LocalStorage for token persistence (XSS risk mitigated by CSP)

### Best Practices Applied

✅ **Short token lifetime:** 1 hour (Supabase default)  
✅ **Auto-refresh:** Enabled in Supabase client  
✅ **Secure token verification:** Done by Supabase/PostgreSQL  
✅ **Session persistence:** Managed by Supabase client library  

### Token Security Settings

**Configure in Supabase Dashboard:**

1. Go to Authentication → Settings
2. Set **JWT expiry:** 3600 seconds (1 hour)
3. Enable **Reuse Interval:** 10 seconds (default)
4. Enable **Refresh Token Reuse Detection**

### Additional Improvements (Optional)

**For maximum security, consider:**

1. **HttpOnly cookies** (requires server-side setup):
   - More secure than localStorage
   - Protected from XSS
   - Requires custom auth flow

2. **Session inactivity timeout:**
   ```javascript
   // Track user activity
   let lastActivity = Date.now();
   
   const INACTIVITY_TIMEOUT = 30 * 60 * 1000; // 30 minutes
   
   setInterval(() => {
     if (Date.now() - lastActivity > INACTIVITY_TIMEOUT) {
       supabase.auth.signOut();
     }
   }, 60000);
   ```

3. **Single session per user:**
   - Configure in Supabase dashboard
   - Limits concurrent sessions

---

## 📊 Monitoring & Logging

### Implemented Logging

**API Middleware logs:**
- Timestamp
- Request method and URL
- User ID (if authenticated)
- IP address
- User agent

**Console output example:**
```json
{
  "timestamp": "2024-01-01T12:00:00Z",
  "method": "POST",
  "url": "/api/groq-chat",
  "ip": "192.168.1.1",
  "userId": "user-uuid-here",
  "userAgent": "Mozilla/5.0..."
}
```

### Integration with Monitoring Services

**For production, integrate with:**

1. **Vercel Analytics** (built-in)
   - Already enabled for your project
   - Tracks API performance and errors

2. **Sentry** (recommended for error tracking)
   ```bash
   npm install @sentry/react
   ```
   
   Configure in `src/main.jsx`:
   ```javascript
   import * as Sentry from "@sentry/react";
   
   Sentry.init({
     dsn: "your-sentry-dsn",
     environment: import.meta.env.MODE
   });
   ```

3. **LogFlare** (for Supabase logs)
   - Integrate via Supabase dashboard
   - Export logs to external service

### Setting Up Alerts

**Create alerts for:**
- High rate limit violations (possible attack)
- Multiple failed authentication attempts
- Unusual spike in API errors
- RLS policy violations (if logged)

**Example with Vercel:**
1. Go to Vercel Dashboard → Logs
2. Set up log drains to external service
3. Configure alerts based on patterns

---

## 🔄 Secret Rotation

### Rotation Schedule

| Secret | Rotation Frequency | Priority |
|--------|-------------------|----------|
| `GROQ_API_KEY` | Every 90 days | High |
| `SUPABASE_SERVICE_ROLE_KEY` | Every 90 days or on team changes | Critical |
| `SUPABASE_JWT_SECRET` | Annually or on breach | Critical |
| `SUPABASE_ANON_KEY` | On abuse detection | Medium |

### Rotation Process

#### 1. Groq API Key

```bash
# 1. Generate new key at https://console.groq.com/
# 2. Update Vercel environment variable
vercel env add GROQ_API_KEY production

# 3. Redeploy
vercel --prod

# 4. Verify new key works
# 5. Delete old key from Groq dashboard
```

#### 2. Supabase Service Role Key

```bash
# 1. Go to Supabase → Settings → API
# 2. Click "Reset" next to service_role key
# 3. Copy new key immediately
# 4. Update in Vercel environment variables
# 5. Redeploy your application
# 6. Verify everything works
```

#### 3. JWT Secret (⚠️ Disruptive)

**Warning:** This logs out all users!

```bash
# 1. In Supabase → Settings → API
# 2. Reset JWT secret (CAREFUL!)
# 3. All user sessions invalidated
# 4. Update in Vercel if you verify JWTs
# 5. Notify users to re-login
```

### Emergency Rotation

**If a key is compromised:**

1. **Immediately** rotate the key
2. Check logs for unauthorized usage
3. Review recent activity for that key
4. Notify affected users if data was accessed
5. Update incident response documentation

---

## ✅ Deployment Checklist

### Pre-Deployment

- [ ] Run `npm run build` locally to check for errors
- [ ] Verify `.env.local` is in `.gitignore`
- [ ] Confirm no API keys in source code (`git grep -i "api.*key"`)
- [ ] Run RLS verification script in Supabase
- [ ] Test API proxy endpoints locally
- [ ] Update imports to use `secureOpenai.js`

### Environment Variables

- [ ] Remove `VITE_GROQ_API_KEY` from Vercel (if exists)
- [ ] Add `GROQ_API_KEY` to Vercel (without VITE_)
- [ ] Verify all `VITE_*` variables are non-sensitive
- [ ] Mark sensitive variables as "Sensitive" in Vercel
- [ ] Add `ALLOWED_ORIGINS` for production domain

### Security Configuration

- [ ] RLS enabled on all user data tables
- [ ] RLS policies verified and tested
- [ ] Security headers in `vercel.json` updated
- [ ] CSP doesn't include `unsafe-eval`
- [ ] HSTS header includes `preload`
- [ ] Rate limiting configured in API endpoints

### Vercel Deployment

```bash
# 1. Commit all changes
git add .
git commit -m "Security improvements: API proxy, RLS, headers"
git push

# 2. Deploy to Vercel
# (Automatic if connected to Git)

# 3. Or manual deploy
vercel --prod
```

### Post-Deployment

- [ ] Test authentication flow
- [ ] Test AI chat functionality
- [ ] Verify API proxy works
- [ ] Check security headers (securityheaders.com)
- [ ] Monitor logs for errors
- [ ] Test rate limiting
- [ ] Confirm no API keys in browser network tab
- [ ] Test RLS with two different user accounts

---

## 🚨 Security Incident Response

### If You Suspect a Breach

1. **Immediately** rotate all API keys
2. Check Vercel and Supabase logs for unusual activity
3. Review database access logs
4. If user data was accessed:
   - Determine scope of breach
   - Notify affected users
   - Follow data breach regulations (GDPR, etc.)
5. Update this documentation with lessons learned

### Monitoring for Issues

**Watch for:**
- Unusual spike in API requests
- High rate limit rejections
- Failed authentication attempts
- RLS policy violations
- Errors in logs

**Set up alerts in:**
- Vercel Dashboard
- Supabase Dashboard
- External monitoring tools (Sentry, LogFlare)

---

## 📚 Additional Resources

- [Supabase Security Best Practices](https://supabase.com/docs/guides/platform/security)
- [Supabase RLS Documentation](https://supabase.com/docs/guides/auth/row-level-security)
- [Vercel Security Headers](https://vercel.com/docs/concepts/projects/project-configuration#headers)
- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [Content Security Policy Reference](https://content-security-policy.com/)

---

## ✨ Summary of Security Improvements

### Before
❌ Groq API key exposed in client  
❌ Direct API calls from browser  
❌ Unsafe CSP directives  
❌ No rate limiting  
❌ No request validation  
⚠️ RLS may not be verified  

### After
✅ API keys hidden in serverless functions  
✅ Secure API proxy layer  
✅ Strict CSP without unsafe-eval  
✅ Rate limiting implemented  
✅ Request validation and sanitization  
✅ RLS verification script provided  
✅ Comprehensive logging  
✅ Secret rotation guide  
✅ Security headers hardened  

---

**Your application now has enterprise-grade security! 🎉**

For questions or issues, refer to this guide or consult the security team.
