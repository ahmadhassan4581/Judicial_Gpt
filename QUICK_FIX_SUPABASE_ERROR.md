# Quick Fix: Failed to fetch (api.supabase.com)

## 🚨 Immediate Actions (Do These First)

### Step 1: Check if Project is Paused ⏸️
**This is the #1 most common cause!**

1. Go to https://app.supabase.com/
2. Select your project
3. Look for a **"Project Paused"** banner at the top
4. Click **"Restore Project"** or **"Resume Project"**
5. Wait 2-3 minutes for it to fully restart
6. Try running your SQL again

**Why this happens:**
- Supabase Free tier automatically pauses projects after 1 week of inactivity
- This is normal behavior for free tier

---

### Step 2: Try Incognito/Private Mode 🔒
1. Open a new **Incognito/Private browser window** (Ctrl+Shift+N)
2. Log into Supabase
3. Try running your SQL query
4. **If this works**, the problem is a browser extension or cache

**If it works in incognito:**
- Clear your browser cache (Ctrl+Shift+Delete)
- Disable ad blocker extensions
- Try again in regular mode

---

### Step 3: Check Supabase Status 🟢
1. Visit: https://status.supabase.com/
2. Look for any "Operational Issues" or outages
3. If there's an outage, you just need to wait

---

### Step 4: Disable VPN 🌍
If you're using a VPN:
1. **Disconnect your VPN**
2. Try accessing Supabase again
3. Some VPNs block Supabase endpoints

If you're on a corporate/school network:
- Try using your phone's mobile hotspot
- If that works, your network firewall is blocking Supabase

---

## ✅ Test Your Connection

Run this command to diagnose the issue:

```powershell
npm run check-supabase
```

This will test:
- ✓ Environment variables
- ✓ Network connectivity
- ✓ Database access
- ✓ Auth system

---

## 🔄 Alternative: Run SQL from Your Local App

If you still can't access the SQL Editor, you can run migrations from your local machine.

### Quick Method: Using Supabase CLI

1. **Install Supabase CLI:**
```powershell
npm install -g supabase
```

2. **Login:**
```powershell
supabase login
```

3. **Link your project:**
```powershell
supabase link --project-ref your-project-ref
```
*Find your project ref in Supabase Dashboard → Settings → General*

4. **Open SQL Editor locally:**
```powershell
supabase db reset --linked
```

5. **Or push a migration:**
```powershell
# Copy your SQL file to supabase/migrations/
# Then run:
supabase db push
```

---

## 📋 What You're Trying to Run

Your SQL queries are checking for admin users:

```sql
-- Line 9: Get user ID by email
SELECT id FROM auth.users WHERE email = 'ahmadhassand581947@gmail.com';

-- Lines 12-15: Join with user profiles
SELECT up.id, au.email, up.name, up.role
FROM user_profiles up
JOIN auth.users au ON au.id = up.id
WHERE au.email = 'ahmadhassand581947@gmail.com';
```

### Important Notes:
1. **auth.users** table requires **service role** key to query
2. Regular users can't access `auth.users` directly
3. You should use **user_profiles** table instead

### Better Query (Try This Instead):
```sql
-- This works without service role key
SELECT id, email, name, role, email_verified
FROM user_profiles
WHERE email = 'ahmadhassand581947@gmail.com';

-- Check if they're an admin
SELECT id, email, name, role
FROM user_profiles
WHERE email = 'ahmadhassand581947@gmail.com'
AND role = 'admin';
```

---

## 🆘 Still Not Working?

### Option 1: Use a Database Client
Connect directly to your database using PostgreSQL connection string:

1. **Get connection string:**
   - Supabase Dashboard → Settings → Database
   - Copy "Connection string" (URI format)

2. **Use with a client:**
   - [DBeaver](https://dbeaver.io/) (Free, cross-platform)
   - [pgAdmin](https://www.pgadmin.org/) (Free, official PostgreSQL tool)
   - [TablePlus](https://tableplus.com/) (Paid, nice UI)

### Option 2: Contact Supabase Support
1. Go to: https://supabase.com/dashboard/support
2. Provide:
   - Your project reference ID
   - Screenshot of the error
   - What you've tried

---

## 💡 Prevention Tips

1. **Keep project active** - Query it at least once a week on free tier
2. **Bookmark project** to quickly check status
3. **Upgrade to Pro** for production apps (never pauses)
4. **Test in incognito** first when troubleshooting

---

## Next Steps After Connection is Fixed

Once you can access Supabase again:

1. **Run your migration:**
   - `admin_system_settings_migration.sql`

2. **Create or verify admin user:**
   ```sql
   -- Create profile if doesn't exist
   INSERT INTO user_profiles (id, email, name, role, email_verified)
   VALUES (
     (SELECT id FROM auth.users WHERE email = 'ahmadhassand581947@gmail.com'),
     'ahmadhassand581947@gmail.com',
     'Ahmad Hassan',
     'admin',
     true
   )
   ON CONFLICT (id) DO UPDATE SET
     role = 'admin',
     email_verified = true;
   ```

3. **Test admin login**

---

**Need more help?** See: `SUPABASE_CONNECTION_TROUBLESHOOTING.md`
