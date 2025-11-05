# 🔄 Security Migration - Step-by-Step Guide

## Overview
This guide will help you migrate from the insecure (direct API key) implementation to the secure (API proxy) implementation.

---

## ⏱️ Estimated Time: 30 minutes

---

## 📝 Pre-Migration Checklist

- [ ] Backup your current `.env.local` file
- [ ] Have access to Vercel dashboard
- [ ] Have access to Supabase dashboard
- [ ] Current application is working
- [ ] You have your Groq API key ready

---

## 🚀 Step 1: Update Dependencies (Optional)

The new API proxy uses `@supabase/supabase-js` in serverless functions. This is already installed, but verify:

```bash
npm list @supabase/supabase-js
```

If not installed or outdated:
```bash
npm install @supabase/supabase-js@latest
```

---

## 🔧 Step 2: Update Environment Variables

### Local Development

1. **Open your `.env.local` file**

2. **Find this line:**
   ```bash
   VITE_GROQ_API_KEY=gsk_xxxxxxxxxxxxxxxxxxxxx
   ```

3. **Replace it with:**
   ```bash
   # Client-side (keep these)
   VITE_SUPABASE_URL=https://your-project.supabase.co
   VITE_SUPABASE_ANON_KEY=your_anon_key
   VITE_IMAGE_OCR_API_URL=your_ocr_url
   VITE_VOICE_API_URL=your_voice_url
   VITE_WEB_SEARCH_API_URL=your_search_url

   # Server-side (add this)
   GROQ_API_KEY=gsk_xxxxxxxxxxxxxxxxxxxxx
   SUPABASE_URL=https://your-project.supabase.co
   SUPABASE_ANON_KEY=your_anon_key
   ALLOWED_ORIGINS=http://localhost:5173,http://localhost:3000
   ```

4. **Save the file**

### Vercel Dashboard

1. **Go to your Vercel project:** https://vercel.com/dashboard

2. **Navigate to:** Settings → Environment Variables

3. **Remove (if exists):**
   - `VITE_GROQ_API_KEY` (delete this completely)

4. **Add new variables:**

   | Variable | Value | Environment |
   |----------|-------|-------------|
   | `GROQ_API_KEY` | Your Groq API key | All Environments |
   | `SUPABASE_URL` | Your Supabase URL | All Environments |
   | `SUPABASE_ANON_KEY` | Your anon key | All Environments |
   | `ALLOWED_ORIGINS` | Your production domain(s) | Production only |

5. **Mark as sensitive:**
   - Check "Sensitive" for `GROQ_API_KEY`

---

## 📁 Step 3: Code Updates

### Option A: Minimal Change (Recommended)

Update only the import statement where you use the AI service.

**Find files that import openai service:**
```bash
# Search for imports
grep -r "from.*openai" src/
```

**Example - If you have in `App.jsx`:**

**Before:**
```javascript
import { openaiService } from './services/openai.js';
```

**After:**
```javascript
// Use secure proxy service
import { secureOpenaiService as openaiService } from './services/secureOpenai.js';
```

The alias `as openaiService` means you don't need to change anything else in your code!

### Option B: Full Migration (More Explicit)

**Before:**
```javascript
import { openaiService } from './services/openai.js';

const response = await openaiService.sendMessage(messages);
```

**After:**
```javascript
import { secureOpenaiService } from './services/secureOpenai.js';

const response = await secureOpenaiService.sendMessage(messages);
```

And update all references from `openaiService` to `secureOpenaiService`.

---

## 🧪 Step 4: Test Locally

1. **Restart your development server:**
   ```bash
   # Stop current server (Ctrl+C)
   npm run dev
   ```

2. **Check console for messages:**
   - Should see: `✅ Using secure API proxy for AI services`
   - Should NOT see: `VITE_GROQ_API_KEY is missing`

3. **Test AI chat:**
   - Send a message
   - Verify response works
   - Check browser Network tab:
     - Should see request to `/api/groq-chat` or `/api/groq-stream`
     - Should NOT see request to `api.groq.com`

4. **Check for errors:**
   - Open browser console (F12)
   - Look for any red errors
   - If you see 404 on `/api/*`, the API routes aren't deployed yet

---

## 🔍 Step 5: Verify Security

### Browser Network Tab

1. **Open DevTools:** Press F12
2. **Go to Network tab**
3. **Send a chat message**
4. **Check requests:**

   ✅ **Good - You should see:**
   - Request to `/api/groq-chat`
   - No `Authorization: Bearer gsk_...` header visible
   - No `GROQ_API_KEY` anywhere

   ❌ **Bad - If you see:**
   - Request to `https://api.groq.com`
   - Authorization header with your API key
   - → You're still using old service!

### Check Environment

In browser console, run:
```javascript
console.log(import.meta.env.VITE_GROQ_API_KEY);
```

- **Should return:** `undefined` ✅
- **If it shows your key:** ❌ Key still exposed! Re-check step 2.

---

## 🚀 Step 6: Deploy to Vercel

### Option A: Git Push (Automatic)

If Vercel is connected to your Git repo:

```bash
git add .
git commit -m "Security: Implement API proxy for Groq"
git push
```

Vercel will automatically deploy.

### Option B: Manual Deploy

```bash
vercel --prod
```

---

## ✅ Step 7: Verify Production Deployment

### Test Production Site

1. **Visit your production URL**

2. **Test chat functionality:**
   - Send a message
   - Verify AI responds
   - Check for errors

3. **Open Network tab:**
   - Should see requests to `your-domain.vercel.app/api/groq-chat`
   - Should NOT see direct Groq API calls

4. **Test security headers:**
   ```bash
   curl -I https://your-domain.vercel.app
   ```
   
   Should see:
   - `Strict-Transport-Security: max-age=63072000`
   - `Content-Security-Policy: ...`
   - `X-Frame-Options: DENY`

---

## 🔐 Step 8: Run RLS Verification

1. **Open Supabase SQL Editor:**
   https://app.supabase.com/project/your-project/sql

2. **Run the RLS verification script:**
   - Copy contents of `RLS_SECURITY_VERIFICATION.sql`
   - Paste into SQL editor
   - Click "Run"

3. **Check results:**
   - All tables should show `✅ ENABLED`
   - Each table should have policies
   - No tables should show `🚨 CRITICAL`

4. **Fix any issues:**
   - If RLS is disabled, run the fix commands shown
   - If policies are missing, use the policy templates provided

---

## 🎯 Step 9: Monitor for Issues

### First 24 Hours

Monitor your application for:

1. **Vercel Logs:**
   - Go to Vercel Dashboard → Logs
   - Watch for errors in API routes
   - Check for rate limit hits

2. **Supabase Logs:**
   - Go to Supabase Dashboard → Logs
   - Check for authentication errors
   - Look for RLS policy violations

3. **User Reports:**
   - Monitor support channels
   - Check for chat functionality issues
   - Verify no slowdown in responses

### Set Up Alerts

**In Vercel:**
- Enable error alerts
- Set up log drains if available

**In Supabase:**
- Enable email notifications for RLS alerts
- Monitor API usage

---

## 🐛 Troubleshooting

### Issue 1: API Returns 500 Error

**Symptoms:** Chat doesn't work, 500 error in console

**Solution:**
```bash
# Check Vercel logs
vercel logs --prod

# Common causes:
# 1. GROQ_API_KEY not set in Vercel
# 2. GROQ_API_KEY has wrong value
# 3. API route not deployed
```

### Issue 2: CORS Error

**Symptoms:** "CORS policy blocked" in console

**Solution:**
1. Check `ALLOWED_ORIGINS` in Vercel environment variables
2. Add your production domain
3. Redeploy

### Issue 3: Rate Limit Errors

**Symptoms:** 429 errors, "Rate limit exceeded"

**Solution:**
```javascript
// In api/groq-chat.js, increase limits:
const MAX_REQUESTS_PER_WINDOW = 40; // Was 20
```

Redeploy after changing.

### Issue 4: Old Code Still Using Direct API

**Symptoms:** Still see Groq API calls in Network tab

**Solution:**
1. Double-check all imports changed
2. Clear browser cache
3. Hard refresh (Ctrl+Shift+R)
4. Rebuild: `npm run build && vercel --prod`

### Issue 5: Localhost Works, Production Fails

**Symptoms:** Works on `localhost:5173` but not on Vercel

**Solution:**
1. Verify environment variables in Vercel dashboard
2. Check they're set for "Production" environment
3. Redeploy explicitly:
   ```bash
   vercel --prod --force
   ```

---

## 🔄 Rollback Plan

If something goes wrong and you need to rollback:

### Quick Rollback

1. **In Vercel Dashboard:**
   - Go to Deployments
   - Find previous working deployment
   - Click "..." → "Promote to Production"

2. **Revert code changes:**
   ```bash
   git revert HEAD
   git push
   ```

3. **Restore environment variables:**
   - Re-add `VITE_GROQ_API_KEY` if removed

### Partial Rollback

Keep new code but use old service temporarily:

1. **Update import back to:**
   ```javascript
   import { openaiService } from './services/openai.js';
   ```

2. **Add back to Vercel:**
   - `VITE_GROQ_API_KEY` with your key

3. **Redeploy**

This gives you time to debug the new implementation.

---

## ✅ Post-Migration Checklist

- [ ] Local development works
- [ ] Production site works
- [ ] Chat functionality works
- [ ] No API keys visible in browser
- [ ] Network tab shows `/api/groq-chat` requests
- [ ] Security headers present (check with curl)
- [ ] RLS verification script passed
- [ ] Monitoring/alerts configured
- [ ] Team notified of changes
- [ ] Documentation updated

---

## 📊 Success Criteria

Your migration is successful when:

1. ✅ Chat messages work normally
2. ✅ No `VITE_GROQ_API_KEY` in browser environment
3. ✅ Network tab shows API proxy requests
4. ✅ No direct calls to `api.groq.com`
5. ✅ RLS enabled on all tables
6. ✅ Security headers present
7. ✅ No errors in Vercel logs
8. ✅ No user-reported issues

---

## 🎓 What You've Achieved

After completing this migration:

- 🔐 **API keys are secure:** No longer exposed in client code
- 🛡️ **Defense in depth:** Multiple security layers active
- 📊 **Monitoring:** Request logging and rate limiting in place
- 🚀 **Production ready:** Enterprise-grade security architecture
- 📚 **Documented:** Clear security guidelines for team

---

## 🆘 Need Help?

If you encounter issues:

1. **Check troubleshooting section above**
2. **Review logs:**
   - Vercel Dashboard → Logs
   - Browser console (F12)
   - Supabase Dashboard → Logs
3. **Verify environment variables:**
   - Vercel Dashboard → Settings → Environment Variables
4. **Test API routes directly:**
   ```bash
   curl -X POST https://your-domain.vercel.app/api/groq-chat \
     -H "Content-Type: application/json" \
     -d '{"messages":[{"role":"user","content":"test"}]}'
   ```

---

**You're all set! Your application is now secure. 🎉**

Remember to rotate API keys every 90 days and monitor for unusual activity.
