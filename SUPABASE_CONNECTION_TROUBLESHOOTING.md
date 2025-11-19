# Supabase Connection Troubleshooting Guide

## Error: Failed to fetch (api.supabase.com)

This error occurs when the Supabase SQL Editor or Dashboard cannot connect to the Supabase API.

---

## Quick Solutions (Try in Order)

### 1. **Check if Your Project is Paused** ⏸️
- **Supabase Free Tier** projects automatically pause after 7 days of inactivity
- **Solution**: Go to your Supabase dashboard → Project Settings → General
- Click **"Restore Project"** or **"Resume Project"** button
- Wait 2-3 minutes for the project to fully restart

### 2. **Check Supabase Status** 🟢
- Visit: https://status.supabase.com/
- Check if there are any ongoing incidents or outages
- If there's an outage, wait for Supabase to resolve it

### 3. **Clear Browser Cache & Cookies** 🧹
```plaintext
Chrome/Edge:
1. Press Ctrl + Shift + Delete
2. Select "Cached images and files" and "Cookies"
3. Clear data
4. Restart browser
5. Log back into Supabase

Firefox:
1. Press Ctrl + Shift + Delete
2. Select "Cookies" and "Cache"
3. Clear data
4. Restart browser
```

### 4. **Disable Browser Extensions** 🔌
Some extensions (ad blockers, privacy tools) can interfere with Supabase:
- Try opening Supabase in **Incognito/Private mode**
- If it works, disable extensions one by one to find the culprit
- Common culprits: uBlock Origin, Privacy Badger, NoScript

### 5. **Try a Different Browser** 🌐
- Test in Chrome, Firefox, Edge, or Brave
- This helps identify if it's browser-specific

### 6. **Check Your Network/VPN** 🌍

**If using a VPN:**
- Disconnect your VPN temporarily
- Try accessing Supabase again
- Some VPNs/ISPs block Supabase endpoints

**If on a corporate/school network:**
- Your firewall may be blocking `api.supabase.com`
- Try using mobile hotspot or different network
- Contact IT to whitelist Supabase domains

**Required domains to whitelist:**
```plaintext
*.supabase.co
*.supabase.com
api.supabase.com
*.supabase.io
```

### 7. **Test Supabase API Connectivity** 🔍

Open your browser's Developer Console (F12) and run:

```javascript
// Replace with YOUR project URL from .env.local
const supabaseUrl = 'https://your-project-ref.supabase.co'
const anonKey = 'your-anon-key'

fetch(`${supabaseUrl}/rest/v1/`, {
  headers: {
    'apikey': anonKey,
    'Authorization': `Bearer ${anonKey}`
  }
})
.then(res => res.json())
.then(data => console.log('✅ Connection successful:', data))
.catch(err => console.error('❌ Connection failed:', err))
```

If this fails, your network is blocking Supabase.

### 8. **Verify Your Supabase Project Settings** ⚙️

1. Go to Supabase Dashboard → Project Settings → API
2. Check if your **Project URL** is correct
3. Verify your **anon (public)** key is valid
4. Ensure your project hasn't been deleted or archived

---

## Alternative: Run SQL Migrations Locally

If you can't access the SQL Editor, you can run migrations from your local app:

### Option 1: Use Supabase CLI

1. **Install Supabase CLI:**
```powershell
npm install -g supabase
```

2. **Login to Supabase:**
```powershell
supabase login
```

3. **Link your project:**
```powershell
supabase link --project-ref your-project-ref
```

4. **Run your SQL migration:**
```powershell
supabase db push
```

### Option 2: Run SQL from Your App

Create a migration script in your project:

**File: `scripts/run-migration.js`**
```javascript
import { createClient } from '@supabase/supabase-js'
import fs from 'fs'

const supabaseUrl = process.env.VITE_SUPABASE_URL
const supabaseServiceKey = process.env.SUPABASE_SERVICE_ROLE_KEY // Service role key required

const supabase = createClient(supabaseUrl, supabaseServiceKey)

async function runMigration() {
  try {
    const sql = fs.readFileSync('./admin_system_settings_migration.sql', 'utf8')
    
    const { data, error } = await supabase.rpc('exec_sql', { sql_query: sql })
    
    if (error) throw error
    
    console.log('✅ Migration completed successfully')
  } catch (error) {
    console.error('❌ Migration failed:', error.message)
  }
}

runMigration()
```

**Run it:**
```powershell
node scripts/run-migration.js
```

---

## For the Specific SQL You're Running

Your SQL queries are trying to fetch admin users from `auth.users`:

```sql
SELECT id FROM auth.users WHERE email = 'ahmadhassand581947@gmail.com';
```

**Important Notes:**
1. The `auth.users` table is managed by Supabase Auth
2. Regular users cannot query `auth.users` directly
3. You need **service role** key to access auth schema

### Workaround: Use `user_profiles` Table Instead

Instead of querying `auth.users`, use your `user_profiles` table:

```sql
-- Check if user exists in profiles
SELECT id, email, name, role 
FROM user_profiles 
WHERE email = 'ahmadhassand581947@gmail.com';

-- Verify admin role
SELECT up.id, au.email, up.name, up.role
FROM user_profiles up
JOIN auth.users au ON au.id = up.id
WHERE au.email = 'ahmadhassand581947@gmail.com';
```

---

## Still Not Working?

### Last Resort: Contact Supabase Support
1. Go to: https://supabase.com/dashboard/support
2. Describe the issue with:
   - Your project reference ID
   - Screenshots of the error
   - When it started happening
   - What you've tried

### Check Your Supabase Plan
- Free tier has limitations
- Consider upgrading if you need guaranteed uptime

---

## Prevention Tips

1. **Keep your project active** - Query it at least once a week on free tier
2. **Upgrade to paid plan** for production apps
3. **Monitor Supabase status** at https://status.supabase.com
4. **Bookmark this troubleshooting guide** for quick reference

---

## Need Help Running Your Migration?

If you need to run `admin_system_settings_migration.sql` but can't access SQL Editor:

1. **Try the Supabase CLI method above** (recommended)
2. **Use a database client** like DBeaver or pgAdmin
3. **Connect via PostgreSQL directly** using connection string from Project Settings

Connection string format:
```plaintext
postgresql://postgres:[YOUR-PASSWORD]@db.[YOUR-PROJECT-REF].supabase.co:5432/postgres
```
