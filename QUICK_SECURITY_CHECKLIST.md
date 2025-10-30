# 🔒 Quick Security Checklist

## Before Every Deployment

### ✅ Git Repository Check
```bash
# 1. Verify .env.local is NOT tracked
git status
# Should NOT show .env.local

# 2. Check .gitignore
cat .gitignore | grep .env
# Should show .env files are ignored

# 3. Search for exposed secrets
git grep -i "gsk_"
git grep -i "sk-proj"
git grep -i "eyJ"
# Should return NOTHING
```

### ✅ Vercel Environment Variables

Go to: **Vercel Dashboard → Settings → Environment Variables**

Required variables:
- [ ] `VITE_SUPABASE_URL`
- [ ] `VITE_SUPABASE_ANON_KEY`
- [ ] `VITE_GROQ_API_KEY`

Optional variables:
- [ ] `VITE_IMAGE_OCR_API_URL`
- [ ] `VITE_VOICE_API_URL`
- [ ] `VITE_WEB_SEARCH_API_URL`

### ✅ After Deployment Test

1. **Open deployed app in browser**
2. **Open DevTools (F12) → Console tab**
3. **Perform actions (login, send message)**
4. **Verify:**
   - [ ] No API keys visible in console
   - [ ] No database URLs exposed
   - [ ] Only user-friendly error messages
   - [ ] No stack traces in production

### ✅ Security Headers Check

Open **DevTools → Network tab → Select any request → Headers**

Should see:
- [ ] `X-Content-Type-Options: nosniff`
- [ ] `X-Frame-Options: DENY`
- [ ] `Content-Security-Policy: ...`
- [ ] `Strict-Transport-Security: ...`

---

## 🚨 If API Key is Exposed

**Act immediately:**

1. **Revoke the exposed key** in service dashboard
2. **Generate new key**
3. **Update in Vercel** (Settings → Environment Variables)
4. **Redeploy** application
5. **Check logs** for unauthorized usage

---

## 📝 Regular Maintenance

### Every 90 Days:
- [ ] Rotate all API keys
- [ ] Update in Vercel environment variables
- [ ] Redeploy application

### Monthly:
- [ ] Review Vercel deployment logs
- [ ] Check API usage patterns
- [ ] Verify security headers still present

---

## ✅ Security Features Implemented

- [x] `.gitignore` protects `.env.local`
- [x] Environment validation without exposing values
- [x] Production errors sanitized (no sensitive data)
- [x] Security headers (CSP, HSTS, etc.)
- [x] Global error handler prevents leakage
- [x] Console logs only in development
- [x] API keys never hardcoded
- [x] Error messages user-friendly in production

---

## 📚 Quick Links

- **Deployment Guide**: `DEPLOYMENT_GUIDE.md`
- **Security Details**: `SECURITY.md`
- **Environment Template**: `.env.example`

---

## ⚡ Quick Commands

```bash
# Check for secrets in code
git grep -i "api.*key"

# Verify .env.local is ignored
git check-ignore .env.local

# Build and test locally
npm run build
npm run preview

# Deploy to Vercel
vercel --prod
```

---

## 🎯 Remember

**NEVER commit:**
- `.env.local`
- API keys
- Database credentials
- Any sensitive configuration

**ALWAYS:**
- Use Vercel environment variables
- Test in production after deployment
- Rotate keys regularly
- Monitor for unusual activity
