# 🚀 Quick Security Reference Card

## 📋 Pre-Deployment Checklist

```bash
# 1. Update imports
✅ Change: import { openaiService } from './services/openai.js'
✅ To:     import { secureOpenaiService as openaiService } from './services/secureOpenai.js'

# 2. Environment Variables
❌ Remove: VITE_GROQ_API_KEY
✅ Add:    GROQ_API_KEY (in Vercel, without VITE_)

# 3. Test locally
npm run dev
# Chat should work via /api/groq-chat

# 4. Deploy
git add .
git commit -m "Security: API proxy implementation"
git push
```

---

## 🔐 Vercel Environment Variables

```bash
# CLIENT-SIDE (visible in browser)
VITE_SUPABASE_URL=https://xxx.supabase.co
VITE_SUPABASE_ANON_KEY=eyJhb...
VITE_IMAGE_OCR_API_URL=https://...
VITE_VOICE_API_URL=https://...
VITE_WEB_SEARCH_API_URL=https://...

# SERVER-SIDE (hidden from browser)
GROQ_API_KEY=gsk_xxxxx                    # Mark as Sensitive ✅
SUPABASE_URL=https://xxx.supabase.co
SUPABASE_ANON_KEY=eyJhb...
SUPABASE_SERVICE_ROLE_KEY=eyJhb...        # Mark as Sensitive ✅
ALLOWED_ORIGINS=https://yourdomain.com
```

---

## ✅ Verification Commands

```bash
# Check no API keys in code
git grep -i "VITE_GROQ"
# Should return nothing or only old commented code

# Check API proxy works locally
curl -X POST http://localhost:5173/api/groq-chat \
  -H "Content-Type: application/json" \
  -d '{"messages":[{"role":"user","content":"Hi"}]}'

# Check production security headers
curl -I https://yourdomain.vercel.app | grep -E "(Security|CSP|Frame)"

# Test RLS in Supabase SQL Editor
SELECT * FROM user_profiles WHERE id != auth.uid();
-- Should return 0 rows (you can't see others' data)
```

---

## 🔍 What to Check in Browser

### Network Tab (F12)
✅ **Good:**
- Requests to `/api/groq-chat` or `/api/groq-stream`
- No `Authorization: Bearer gsk_` headers visible

❌ **Bad:**
- Requests to `https://api.groq.com`
- Groq API key visible anywhere

### Console
✅ **Good:**
- `✅ Using secure API proxy for AI services`

❌ **Bad:**
- `VITE_GROQ_API_KEY is missing`
- Any exposed API keys

### Environment Check
```javascript
// Run in browser console
console.log(import.meta.env.VITE_GROQ_API_KEY)
// Should return: undefined ✅
```

---

## 🚨 Common Issues & Quick Fixes

### Issue: 500 Error on /api/groq-chat
```bash
# Check Vercel logs
vercel logs --prod

# Fix: Verify GROQ_API_KEY is set in Vercel
# Go to: Settings → Environment Variables
```

### Issue: CORS Error
```bash
# Fix: Add your domain to ALLOWED_ORIGINS
ALLOWED_ORIGINS=https://yourdomain.com,https://www.yourdomain.com
```

### Issue: Old Code Still Running
```bash
# Clear and rebuild
rm -rf node_modules/.vite
npm run build
vercel --prod --force
```

### Issue: RLS Blocking Legitimate Access
```sql
-- Check policies
SELECT * FROM pg_policies WHERE tablename = 'your_table';

-- Fix: Add missing policy
CREATE POLICY "policy_name"
ON your_table FOR SELECT
USING (auth.uid() = user_id);
```

---

## 📊 Security Monitoring

```javascript
// Import in your app
import { securityMonitor } from './utils/securityMonitor';

// Log auth events
securityMonitor.logAuth('login', true, user.id);

// Check for suspicious activity
const check = securityMonitor.detectSuspiciousActivity();
if (check.suspicious) {
  console.warn(check.reason, check.recommendation);
}
```

---

## 🔄 Key Rotation Schedule

| Key | Frequency | Action |
|-----|-----------|--------|
| GROQ_API_KEY | 90 days | Generate new at console.groq.com |
| SERVICE_ROLE_KEY | 90 days | Reset in Supabase dashboard |
| JWT_SECRET | Yearly | Reset in Supabase (logs out all users!) |

---

## 📱 Quick Test Checklist

- [ ] Login works
- [ ] Chat sends messages
- [ ] AI responds correctly
- [ ] No errors in console
- [ ] Network tab shows `/api/groq-chat`
- [ ] No direct Groq API calls
- [ ] RLS blocks unauthorized access
- [ ] Rate limiting works (send 25 rapid requests)

---

## 🆘 Emergency Contacts

```bash
# Rollback deployment
vercel rollback

# Check logs
vercel logs --prod

# Force redeploy
vercel --prod --force

# View environment variables
vercel env ls
```

---

## 📚 Documentation Links

- Full Guide: `SECURITY_IMPLEMENTATION_GUIDE.md`
- Migration: `MIGRATION_STEPS.md`
- RLS Verification: `RLS_SECURITY_VERIFICATION.sql`
- Audit Summary: `SECURITY_AUDIT_SUMMARY.md`

---

## 🎯 Success Indicators

✅ **Production is secure when:**
1. No `VITE_GROQ_API_KEY` in browser
2. Network shows `/api/groq-chat` requests
3. Security headers present (check with curl)
4. RLS enabled on all tables
5. Chat functionality works
6. No errors in Vercel logs

---

## 💡 Pro Tips

```bash
# Monitor Vercel logs in real-time
vercel logs --prod --follow

# Check environment variables
vercel env ls production

# Test API locally before deploying
npm run dev
# Then test: http://localhost:5173/api/groq-chat

# Backup before changes
git branch backup-before-security-$(date +%Y%m%d)
```

---

**Print this page and keep it handy during deployment! 📄**

Last updated: Today
