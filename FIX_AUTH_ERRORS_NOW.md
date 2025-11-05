# 🚨 Fix Authentication Errors - Quick Guide

## Your Current Errors

1. ❌ **Invalid Refresh Token** - Old session data
2. ❌ **Email rate limit exceeded** - Supabase email limit
3. ⚠️ **DOM autocomplete warnings** - Fixed automatically

---

## ✅ IMMEDIATE FIX (5 minutes)

### Step 1: Clear Browser Data

**In Chrome/Edge:**
1. Press `F12` to open DevTools
2. Go to **Console** tab
3. Type and press Enter:
   ```javascript
   localStorage.clear();
   ```
4. Refresh the page (`F5`)

**Or use keyboard shortcut:**
- Windows: `Ctrl + Shift + Delete`
- Mac: `Cmd + Shift + Delete`
- Select: "Cookies and other site data"
- Click: "Clear data"

### Step 2: Disable Email Confirmation in Supabase

1. **Go to:** https://app.supabase.com
2. **Select your project:** Test_Judicial_GPT (or your project name)
3. **Click:** Authentication (left sidebar)
4. **Click:** Providers
5. **Find:** Email provider
6. **Toggle OFF:** "Confirm email" checkbox
7. **Click:** Save

### Step 3: Restart Dev Server

```bash
# Stop current server (Ctrl+C if running)
# Then restart:
npm run dev
```

### Step 4: Try Again

1. Open http://localhost:5173
2. Try logging in first (user may already exist)
3. If login fails, try signup with a NEW email

---

## 🔍 What Was Fixed Automatically

### 1. Auto-Token Cleanup ✅
**File:** `src/utils/authCleanup.js`

The app now automatically clears invalid tokens on startup. You'll see this message in console:
```
✅ Old authentication data cleared automatically
```

### 2. Better Error Messages ✅
**File:** `src/components/AuthScreen.jsx`

Rate limit errors now show helpful instructions instead of cryptic messages.

### 3. Autocomplete Fixed ✅
**File:** `src/components/AuthScreen.jsx`

Added `autocomplete` attributes to password fields - no more DOM warnings.

### 4. Framer Motion Warning ✅
**File:** `src/components/AuthScreen.jsx`

Fixed the animation warning about `w-full` vs `w-1/3` by using proper CSS transitions.

---

## 🎯 Understanding the Errors

### "Invalid Refresh Token"

**What happened:**
- You have old authentication tokens in localStorage
- Supabase session expired or was invalidated
- App tries to refresh with invalid token

**Solution:**
- Auto-cleanup (already added) ✅
- Manual: Clear localStorage

### "Email Rate Limit Exceeded"

**What happened:**
- Supabase limits confirmation emails to prevent spam
- You hit the limit (3-4 attempts per hour)

**Temporary solutions:**
1. Disable email confirmation (see Step 2 above)
2. Wait 60 minutes
3. Use different email address
4. User might already exist - try login instead

**Permanent solution:**
- Set up custom SMTP (see `SUPABASE_EMAIL_CONFIGURATION.md`)

---

## 🧪 Test That It Works

### Test 1: Login with Existing User

```
Email: your-test-email@example.com
Password: your-password
```

Expected: Should login successfully ✅

### Test 2: Signup New User

```
Name: Test User
Email: new-test@example.com
Password: StrongP@ss123
```

Expected: Should create account immediately (no email confirmation) ✅

### Test 3: Check Console

Expected console messages:
```
✅ Old authentication data cleared automatically
User logged in: Your Name
```

**Should NOT see:**
```
❌ Invalid Refresh Token
❌ email rate limit exceeded
```

---

## ⚡ Troubleshooting

### Still Getting "Invalid Refresh Token"?

**Try this:**
```javascript
// In browser console (F12):
localStorage.clear();
sessionStorage.clear();
location.reload();
```

### Still Getting "Email Rate Limit"?

**Check:**
1. Did you disable email confirmation in Supabase?
2. Did you save the settings?
3. Wait 60 seconds after changing settings
4. Try a completely different email

**If user already exists:**
- Try **Login** instead of Signup
- Use "Forgot Password" to reset

### App Won't Start?

**Clear everything:**
```bash
# Stop server
Ctrl+C

# Clear node modules cache (optional)
npm run dev
```

---

## 📋 Verification Checklist

- [ ] Cleared browser localStorage
- [ ] Disabled email confirmation in Supabase
- [ ] Saved Supabase settings
- [ ] Restarted dev server
- [ ] Tried login (user might exist)
- [ ] No "Invalid Refresh Token" error
- [ ] No "rate limit" error
- [ ] Signup works with new email
- [ ] Console shows "✅ Old authentication data cleared"

---

## 🎉 Success Indicators

### You're Good When You See:

**Console:**
```
[vite] connected
✅ Old authentication data cleared automatically
User logged in: [Your Name]
✅ User profile created successfully
```

**UI:**
- Login screen shows up
- Can enter email/password
- No errors after submit
- Successfully logged in to app

### Still Issues?

See the detailed guides:
- `SUPABASE_EMAIL_CONFIGURATION.md` - Full email configuration
- `SECURITY_IMPLEMENTATION_GUIDE.md` - Overall security setup

---

## 🔄 Next Time This Happens

The app will now **automatically** clear invalid tokens, so you shouldn't see the "Invalid Refresh Token" error again.

For rate limit errors:
1. Keep email confirmation disabled for development
2. Set up custom SMTP before production launch
3. See `SUPABASE_EMAIL_CONFIGURATION.md` for SMTP setup

---

**Quick Fix Summary:**
```bash
1. Clear localStorage (F12 → Console → localStorage.clear())
2. Disable email confirmation in Supabase Dashboard
3. Restart: npm run dev
4. Try login/signup again
```

**Done! Your authentication should now work. 🚀**
