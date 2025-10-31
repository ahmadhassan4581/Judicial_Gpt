# ⚡ QUICK FIX - Bypass Rate Limit

## Immediate Solution (5 minutes)

Since you're hitting rate limits, here's the **fastest way** to get your app working:

---

## Option A: Create Account Directly in Supabase Dashboard

### Step 1: Go to Supabase Dashboard
1. Open: https://supabase.com/dashboard
2. Select your project
3. Go to **Authentication** → **Users**

### Step 2: Create User Manually
1. Click **"Add user"** or **"Invite user"**
2. Fill in:
   - **Email**: `zubaidr695@gmail.com`
   - **Password**: Your strong password
   - **Auto Confirm User**: ✅ **Check this box** (important!)
3. Click **"Create user"** or **"Send invitation"**

### Step 3: Add User Metadata (Optional)
1. Click on the newly created user
2. Go to **"User Metadata"** section
3. Add:
   ```json
   {
     "full_name": "abc"
   }
   ```
4. Save

### Step 4: Sign In
1. Go back to your app: http://localhost:5173
2. Click **"Sign In"** (not "Create Account")
3. Use the email and password you just created
4. ✅ You should be logged in!

---

## Option B: Disable Rate Limits Temporarily

### Step 1: Supabase Dashboard Settings
1. Go to **Authentication** → **Rate Limits**
2. Set all limits to **999** or **0** (to disable)
3. Click **Save**

### Step 2: Disable Email Confirmation
1. Go to **Authentication** → **Providers** → **Email**
2. Turn OFF **"Confirm email"**
3. Click **Save**

### Step 3: Wait 30 Minutes
The current rate limit will expire after 30-60 minutes.

### Step 4: Try Signup Again
Go to your app and try creating account again.

---

## Option C: Use Demo Account (Temporary)

Your README mentions a demo account. Try logging in with:
- Email: `demo@trendzact.com`
- Password: `demo123`

If this doesn't work, create it manually in Supabase dashboard (Option A).

---

## 🎯 Recommended: Option A (Fastest)

**Option A is the fastest** because:
- ✅ Takes only 2 minutes
- ✅ No waiting for rate limits
- ✅ Works immediately
- ✅ You can start testing your app right away

---

## After This Quick Fix

Once you're logged in and testing:
1. Go to Supabase Dashboard
2. Disable email confirmation (for development)
3. Increase rate limits to 100/hour
4. You'll be able to create more accounts normally

---

## 📞 Need Help?

If you still can't log in after creating the user manually:
1. Check browser console for errors
2. Verify the user was created in Supabase Dashboard → Authentication → Users
3. Make sure "Email Confirmed" shows ✅ (green checkmark) for the user
