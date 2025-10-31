# 🔧 Fix Supabase Rate Limit Issue

## Problem
You're getting "Too many signup attempts" error because Supabase has IP-based rate limiting on authentication endpoints.

---

## ✅ Solution 1: Disable Email Confirmation (Recommended for Development)

### Step 1: Go to Supabase Dashboard
1. Open your Supabase project: https://supabase.com/dashboard
2. Select your project

### Step 2: Disable Email Confirmation
1. Go to **Authentication** → **Providers** → **Email**
2. Find **"Confirm email"** setting
3. **Turn it OFF** (disable it)
4. Click **Save**

### Step 3: Adjust Rate Limits (Optional)
1. Go to **Authentication** → **Rate Limits**
2. Increase these limits for development:
   - **Email signups**: Change from 3-5 to **100 per hour**
   - **Password signups**: Change from 3-5 to **100 per hour**
3. Click **Save**

### Step 4: Clear Rate Limit (If Still Blocked)
**Wait 1 hour** for the rate limit to reset automatically, OR:
1. Go to **Authentication** → **Users**
2. Delete any test accounts you created
3. Wait 15 minutes
4. Try again

---

## ✅ Solution 2: Use Supabase Local Development (Advanced)

If you want to avoid rate limits completely during development:

```bash
# Install Supabase CLI
npm install -g supabase

# Initialize local Supabase
supabase init

# Start local Supabase (includes local auth with no rate limits)
supabase start
```

Then update your `.env.local` to use local Supabase URLs.

---

## ✅ Solution 3: Wait and Retry

The simplest solution:
1. **Wait 60 minutes** for the rate limit to reset
2. Try creating account again
3. Only try **once** to avoid hitting the limit again

---

## ✅ Solution 4: Use Different Network

The rate limit is IP-based, so you can:
1. Use mobile hotspot
2. Use VPN
3. Try from a different location/network

---

## 🎯 Recommended Steps (In Order)

1. **Go to Supabase Dashboard** → Authentication → Providers → Email
2. **Disable "Confirm email"** setting
3. **Increase rate limits** in Authentication → Rate Limits
4. **Wait 30-60 minutes**
5. **Try signup again** with a new email

---

## 📝 After Development

Remember to **re-enable email confirmation** when you deploy to production!

---

## ❓ Still Having Issues?

If you still get rate limit errors after following these steps:
1. Check browser console for the exact error
2. Verify your Supabase project is active
3. Check if your Supabase project has any custom security rules
4. Contact Supabase support if the issue persists
