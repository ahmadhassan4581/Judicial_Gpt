# Deployment Guide - Judicial GPT

## 🔒 Security First Deployment

This guide ensures your API keys and sensitive data remain secure during deployment to Vercel.

### 🛡️ Security Architecture

Your app now uses a **secure backend proxy** architecture:

- ✅ **Frontend** (`src/services/secureOpenai.js`) → calls `/api/groq-chat` and `/api/groq-stream`
- ✅ **Backend** (`api/groq-chat.js` & `api/groq-stream.js`) → calls Groq API with server-side key
- ✅ **API Key** stored as `GROQ_API_KEY` (without `VITE_` prefix) → never exposed to browser
- ✅ **Rate limiting** and validation built-in
- ✅ **CSP headers** block unauthorized API calls

---

## Prerequisites

1. **Vercel Account** - Sign up at [vercel.com](https://vercel.com)
2. **GitHub Repository** - Your code should be in a GitHub repository
3. **Environment Variables** - Have all your API keys ready

---

## Step 1: Prepare Your Repository

### ✅ Verify .gitignore

Ensure `.env.local` is **NOT** committed to Git:

```bash
# Check if .env.local is ignored
git check-ignore .env.local

# If it returns ".env.local", you're safe
# If nothing is returned, add it to .gitignore
```

### ✅ Remove Sensitive Data from Git History

If you accidentally committed `.env.local` before:

```bash
# Remove from Git history (CAREFUL!)
git filter-branch --force --index-filter \
  "git rm --cached --ignore-unmatch .env.local" \
  --prune-empty --tag-name-filter cat -- --all

# Force push (only if you're sure!)
git push origin --force --all
```

### ✅ Verify No Secrets in Code

```bash
# Search for potential secrets
git grep -i "gsk_"
git grep -i "sk-proj"
git grep -i "eyJ"

# Should return NO results
```

---

## Step 2: Deploy to Vercel

### Option A: Deploy via Vercel Dashboard

1. Go to [vercel.com/new](https://vercel.com/new)
2. Import your GitHub repository
3. Configure project:
   - **Framework Preset**: Vite
   - **Build Command**: `npm run build`
   - **Output Directory**: `dist`
   - **Install Command**: `npm install`

4. **DO NOT** deploy yet - first add environment variables

### Option B: Deploy via Vercel CLI

```bash
# Install Vercel CLI
npm i -g vercel

# Login to Vercel
vercel login

# Deploy (will prompt for environment variables)
vercel
```

---

## Step 3: Configure Environment Variables in Vercel

### 🔐 Add Environment Variables

1. Go to your project in Vercel Dashboard
2. Navigate to **Settings** → **Environment Variables**
3. Add each variable:

#### Required Variables:

| Variable Name | Description | Example | Environment |
|--------------|-------------|---------|-------------|
| `VITE_SUPABASE_URL` | Your Supabase project URL | `https://xxxxx.supabase.co` | Production, Preview, Development |
| `VITE_SUPABASE_ANON_KEY` | Supabase anonymous key | `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...` | Production, Preview, Development |
| `GROQ_API_KEY` | **SERVER-ONLY** Groq API key | `gsk_xxxxxxxxxxxxx` | Production, Preview |
| `ALLOWED_ORIGINS` | Comma-separated allowed domains | `https://your-app.vercel.app` | Production |

⚠️ **CRITICAL**: Do NOT add `VITE_` prefix to `GROQ_API_KEY` - it must remain server-side only!

#### Optional Variables:

| Variable Name | Description |
|--------------|-------------|
| `VITE_IMAGE_OCR_API_URL` | OCR service endpoint |
| `VITE_VOICE_API_URL` | Voice transcription endpoint |
| `VITE_WEB_SEARCH_API_URL` | Web search service endpoint |

### 📝 Important Notes:

- ✅ Select **Production**, **Preview**, and **Development** for each variable
- ✅ Click **Save** after adding each variable
- ✅ Never share these values publicly
- ✅ Rotate keys if they are ever exposed

---

## Step 4: Deploy Your Application

After adding all environment variables:

1. Click **Deploy** or run `vercel --prod`
2. Wait for build to complete
3. Your app will be live at `https://your-project.vercel.app`

---

## Step 5: Verify Security

### ✅ Test in Production

1. Open your deployed app
2. Open browser DevTools (F12)
3. Go to **Console** tab
4. Check for:
   - ❌ No API keys visible
   - ❌ No database URLs exposed
   - ❌ No sensitive error messages
   - ✅ Only user-friendly errors

### ✅ Test Network Requests

1. Open **Network** tab in DevTools
2. Perform actions (login, send message, etc.)
3. Check request headers:
   - ❌ API keys should NOT be in headers (except Authorization)
   - ✅ Only necessary data should be sent

### ✅ Check Response Headers

Look for security headers:
- ✅ `X-Content-Type-Options: nosniff`
- ✅ `X-Frame-Options: DENY`
- ✅ `Content-Security-Policy: ...`
- ✅ `Strict-Transport-Security: ...`

---

## Step 6: Post-Deployment Checklist

- [ ] Environment variables are set in Vercel
- [ ] `.env.local` is NOT in Git repository
- [ ] No API keys visible in browser console
- [ ] Security headers are present
- [ ] Error messages are user-friendly (not exposing internals)
- [ ] Application functions correctly
- [ ] Authentication works
- [ ] File uploads work
- [ ] AI responses work

---

## Troubleshooting

### Issue: "Application configuration error"

**Solution**: Check that all required environment variables are set in Vercel:
1. Go to Settings → Environment Variables
2. Verify `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`, and `VITE_GROQ_API_KEY` are present
3. Redeploy the application

### Issue: Build fails

**Solution**: Check build logs in Vercel:
1. Go to Deployments → Click on failed deployment
2. Check logs for errors
3. Common issues:
   - Missing dependencies: Run `npm install` locally
   - TypeScript errors: Fix type issues
   - Import errors: Check file paths

### Issue: App works locally but not in production

**Solution**: 
1. Check browser console for errors
2. Verify environment variables are set for **Production** environment
3. Check that API endpoints are accessible from Vercel's servers

---

## Updating Environment Variables

If you need to change an environment variable:

1. Go to Vercel Dashboard → Settings → Environment Variables
2. Find the variable you want to update
3. Click **Edit** → Update value → **Save**
4. **Redeploy** your application for changes to take effect

---

## Security Best Practices

### 🔐 API Key Rotation

Rotate your API keys every 90 days:

1. Generate new keys in respective services
2. Update in Vercel environment variables
3. Redeploy application
4. Revoke old keys

### 🔐 Access Control

- Limit who has access to Vercel project
- Enable 2FA on Vercel account
- Use team permissions appropriately

### 🔐 Monitoring

- Monitor API usage for unusual patterns
- Set up alerts in Vercel
- Review deployment logs regularly

---

## Emergency: API Key Exposed

If an API key is accidentally exposed:

1. **Immediately** revoke the exposed key in the service dashboard
2. Generate a new key
3. Update in Vercel environment variables
4. Redeploy application
5. Check logs for unauthorized usage
6. Consider rotating all related keys

---

## Support

For issues or questions:
- Check [Vercel Documentation](https://vercel.com/docs)
- Review `SECURITY.md` for security guidelines
- Contact your development team

---

## Additional Resources

- [Vercel Environment Variables](https://vercel.com/docs/concepts/projects/environment-variables)
- [Supabase Security](https://supabase.com/docs/guides/platform/security)
- [Groq API Documentation](https://console.groq.com/docs)
