# 🚀 Vercel Environment Variables Setup Guide

## Quick Setup (Step-by-Step)

### 1️⃣ Access Vercel Dashboard

1. Go to https://vercel.com/dashboard
2. Select your project (Test_Judicial_GPT)
3. Click on **Settings** tab
4. Click on **Environment Variables** in the sidebar

### 2️⃣ Add Required Variables

Click **"Add New"** for each variable below:

#### **Required - Groq AI API** (Must have)

```
Key: GROQ_API_KEY
Value: [Your Groq API key from https://console.groq.com/]
Environment: ✅ Production, ✅ Preview, ✅ Development
```

#### **Optional Services** (Only if you use them)

```
Key: IMAGE_OCR_API_URL
Value: [Your OCR service URL, e.g., https://your-ocr-service.com]
Environment: ✅ Production, ✅ Preview, ✅ Development
```

```
Key: VOICE_API_URL
Value: [Your voice transcription service URL]
Environment: ✅ Production, ✅ Preview, ✅ Development
```

```
Key: WEB_SEARCH_API_URL
Value: [Your JudicialGPT web search service URL]
Environment: ✅ Production, ✅ Preview, ✅ Development
```

```
Key: PDF_READER_API_URL
Value: https://judgegpt-file-read-222957019725.europe-west1.run.app
Environment: ✅ Production, ✅ Preview, ✅ Development
```

### 3️⃣ Important Notes

⚠️ **Critical Security Rules:**

1. **DO NOT** prefix these variables with `VITE_`
   - ❌ Wrong: `VITE_GROQ_API_KEY`
   - ✅ Correct: `GROQ_API_KEY`

2. **DO NOT** add these to your `.env.local` file
   - They should ONLY exist in Vercel Dashboard
   - Frontend should never have access to these values

3. **Enable for all environments**
   - Production: For your live site
   - Preview: For PR preview deployments
   - Development: For `vercel dev` command

### 4️⃣ After Adding Variables

1. **Redeploy your application:**
   ```bash
   git commit --allow-empty -m "trigger redeploy"
   git push origin main
   ```

2. **Or manually trigger redeploy:**
   - Go to Vercel Dashboard
   - Go to **Deployments** tab
   - Click on the latest deployment
   - Click **"Redeploy"**

### 5️⃣ Verify Setup

After redeployment:

1. **Test your application features:**
   - ✅ AI chat should work
   - ✅ OCR (if configured) should work
   - ✅ Voice transcription (if configured) should work

2. **Check browser DevTools (F12):**
   - Open **Network** tab
   - Look at API requests
   - ✅ You should see calls to `/api/groq`, `/api/ocr`, etc.
   - ✅ No API keys should be visible anywhere

3. **Check JavaScript bundle:**
   - View page source
   - Search for "GROQ_API_KEY" or your actual key
   - ✅ Should NOT find anything

## 📋 Environment Variables Checklist

- [ ] `GROQ_API_KEY` added (Required)
- [ ] `IMAGE_OCR_API_URL` added (Optional)
- [ ] `VOICE_API_URL` added (Optional)
- [ ] `WEB_SEARCH_API_URL` added (Optional)
- [ ] `PDF_READER_API_URL` added (Optional)
- [ ] All variables enabled for Production, Preview, Development
- [ ] Application redeployed after adding variables
- [ ] Tested all features work correctly
- [ ] Verified no keys visible in browser

## 🔒 Security Verification

### How to Check if Your Keys are Secure:

1. **Open your deployed site**
2. **Press F12** to open DevTools
3. **Go to Sources tab**
4. **Press Ctrl+Shift+F** to search all files
5. **Search for your actual API key**
6. **Result should be:** "No results found"

If you find your API key in the browser:
- ❌ You likely prefixed it with `VITE_`
- ❌ Remove the `VITE_` version from Vercel
- ❌ Ensure only non-prefixed version exists
- 🔄 Redeploy

## 🛠️ Local Development Setup

For local development with Vercel CLI:

```bash
# Install Vercel CLI (if not installed)
npm install -g vercel

# Login to Vercel
vercel login

# Link your project
vercel link

# Pull environment variables
vercel env pull .env.local

# Run local dev server
vercel dev
```

This will create a `.env.local` with your Vercel environment variables for local testing.

## 🚨 Troubleshooting

### Issue: "API configuration error"
**Solution:** 
- Check spelling of environment variables in Vercel
- Ensure all variables are set for the correct environment
- Redeploy after adding variables

### Issue: Features not working after deployment
**Solution:**
- Check Vercel function logs: Dashboard → Functions → Logs
- Verify environment variables are set
- Test serverless functions individually

### Issue: Keys still visible in browser
**Solution:**
- Remove any `VITE_` prefixed versions
- Clear browser cache
- Hard refresh (Ctrl+Shift+R)
- Verify latest deployment is active

## 📞 Need Help?

- **Vercel Docs:** https://vercel.com/docs/concepts/projects/environment-variables
- **Function Logs:** Vercel Dashboard → Your Project → Functions → Logs
- **Deployment Logs:** Vercel Dashboard → Your Project → Deployments → [Latest] → Logs

---

✅ Once you complete this setup, your application will be secure and production-ready!
