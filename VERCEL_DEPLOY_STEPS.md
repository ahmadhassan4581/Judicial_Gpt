# ✅ Quick Vercel Deployment Steps

## What I Fixed

### 🔧 Security Issues Resolved:
1. ✅ Replaced **insecure** `openai.js` with **secure** `secureOpenai.js`
2. ✅ Updated all imports to use backend proxy
3. ✅ Updated CSP headers in `vercel.json`
4. ✅ Backend API endpoints already exist: `api/groq-chat.js` and `api/groq-stream.js`

### 📝 Files Modified:
- `src/utils/messageHelpers.js` - Updated import
- `src/components/chat/ChatInput.jsx` - Updated import
- `src/components/chat/ChatView.jsx` - Updated import
- `vercel.json` - Updated CSP to allow backend API
- `DEPLOYMENT_GUIDE.md` - Updated with secure instructions

---

## 🚀 Deploy Now (3 Steps)

### Step 1: Remove Old Environment Variable

If you have `VITE_GROQ_API_KEY` in your Vercel project:

1. Go to Vercel Dashboard → Your Project → Settings → Environment Variables
2. **Delete** `VITE_GROQ_API_KEY` (the one WITH `VITE_` prefix)
3. Click Save

### Step 2: Add New Server-Side Variable

Add the **server-only** API key:

1. Click **Add New** variable
2. **Name**: `GROQ_API_KEY` (NO `VITE_` prefix!)
3. **Value**: Your Groq API key (e.g., `gsk_xxxxx...`)
4. **Environments**: Select **Production** and **Preview**
5. Click Save

### Step 3: Add Allowed Origins

Add your production domain:

1. Click **Add New** variable
2. **Name**: `ALLOWED_ORIGINS`
3. **Value**: Your Vercel app URL (e.g., `https://judicial-gpt.vercel.app`)
4. **Environments**: Select **Production**
5. Click Save

### Step 4: Deploy

```bash
git add .
git commit -m "feat: switch to secure API proxy architecture"
git push origin main
```

Vercel will auto-deploy. Wait 2-3 minutes for build to complete.

---

## ✅ Verify Deployment

### 1. Test API Connection
- Open your deployed app
- Send a message to the AI
- Should work normally

### 2. Check Security (Browser DevTools)
- Press F12 → Console tab
- Look for: `✅ Using secure API proxy for AI services`
- Should NOT see any `gsk_` API keys

### 3. Test CSP is Working
- Open Network tab
- Try to manually call `https://api.groq.com` from console:
```javascript
fetch('https://api.groq.com/openai/v1/chat/completions')
```
- Should be BLOCKED by CSP ✅

---

## 🆘 Troubleshooting

### Error: "Service configuration error"
**Cause**: `GROQ_API_KEY` not set or has wrong name  
**Fix**: Verify environment variable name is exactly `GROQ_API_KEY` (no VITE_ prefix)

### Error: "Forbidden" or "CORS error"
**Cause**: `ALLOWED_ORIGINS` not configured  
**Fix**: Add your Vercel app URL to `ALLOWED_ORIGINS` environment variable

### Error: "Failed to fetch"
**Cause**: API endpoints not deployed  
**Fix**: Make sure `api/` folder is committed to Git and pushed

### Development Mode Not Working
For local development, you can:

**Option A**: Use Vercel CLI
```bash
npm i -g vercel
vercel dev
```

**Option B**: Set environment variable
Create `.env.local`:
```
GROQ_API_KEY=your_key_here
```

---

## 🎉 Success Checklist

- [ ] Removed `VITE_GROQ_API_KEY` from Vercel
- [ ] Added `GROQ_API_KEY` (without VITE prefix)
- [ ] Added `ALLOWED_ORIGINS` with your domain
- [ ] Pushed code to GitHub
- [ ] Vercel deployment succeeded
- [ ] App works in production
- [ ] No API keys visible in browser console
- [ ] CSP blocks direct Groq API calls

---

## 📚 Additional Info

- Full guide: See `DEPLOYMENT_GUIDE.md`
- Security details: See `SECURITY.md`
- Backend proxy code: Check `api/groq-chat.js` and `api/groq-stream.js`
