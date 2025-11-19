# 🧪 Admin Panel Testing Guide

## Complete Test Checklist

Follow these steps to ensure your admin panel is working correctly and fetching real data from the database.

---

## Step 1: Enable Database Access (CRITICAL!)

### Run RLS Policies

If data shows as **0** or **"No users found"**, you MUST run these SQL commands in Supabase:

1. **Open Supabase Dashboard**
2. **Go to SQL Editor**
3. **Paste and run this SQL**:

```sql
-- Allow admin panel to read data
CREATE POLICY IF NOT EXISTS "Admin read access for user_profiles"
ON user_profiles FOR SELECT
USING (true);

CREATE POLICY IF NOT EXISTS "Admin read access for conversations"
ON conversations FOR SELECT
USING (true);

CREATE POLICY IF NOT EXISTS "Admin read access for messages"
ON messages FOR SELECT
USING (true);
```

4. **Click "Run"**

---

## Step 2: Create Test Data

### A. Create a Test User

1. Go to main app: `http://localhost:5173/`
2. Click **"Create Account"** (switch to signup)
3. Register with:
   - **Name**: Test User
   - **Email**: test@example.com
   - **Password**: Test123!@# (strong password)
4. Sign in with these credentials

### B. Create Conversations & Messages

1. Once logged in, create a new conversation
2. Send a few test messages like:
   - "Hello, this is a test message"
   - "What is the law regarding contracts?"
   - "Can you help with legal research?"
3. Create 2-3 more conversations
4. Send multiple messages in each

### C. Create More Test Users (Optional)

Repeat the process with different emails:
- user2@example.com
- user3@example.com

---

## Step 3: Test Admin Panel

### A. Access Admin Panel

1. **From Login Page**:
   - Go to `http://localhost:5173/`
   - Click **"Admin Portal"** button (blue gradient at bottom)

2. **Direct URL**:
   - Navigate to `http://localhost:5173/admin.html`

### B. Login to Admin

```
Username: admin
Password: admin123
```

### C. Verify Dashboard Loads

You should see:
- ✅ **Total Users**: Should show 1, 2, 3, etc. (based on test users created)
- ✅ **Conversations**: Should show actual count
- ✅ **Total Messages**: Should show actual count
- ✅ **Active Users (24h)**: Should show recent users

---

## Step 4: Test Data Persistence on Refresh

### Test 1: Refresh Page

1. Note the current numbers (users, conversations, messages)
2. Press **F5** or **Ctrl+R** to refresh
3. ✅ **Expected**: Numbers should remain the same
4. ❌ **If numbers become 0**: Check RLS policies (Step 1)

### Test 2: Logout and Login Again

1. Click **"Logout"** button in admin panel
2. Login again with admin credentials
3. ✅ **Expected**: All data should still be there
4. Check browser console (F12) for errors

### Test 3: Close and Reopen Browser

1. Close the browser completely
2. Reopen and go to `http://localhost:5173/admin.html`
3. Login with admin credentials
4. ✅ **Expected**: All data still displays correctly

---

## Step 5: View All Users

### A. Click "View All Users" Button

1. In the **Quick Actions** section (right sidebar)
2. Click **"View All Users (X)"** button
3. A table should expand below showing:
   - User names
   - Email addresses
   - Conversation count per user
   - Message count per user
   - Join date
   - Last active time

### B. Verify User Data

Each row should show:
- ✅ Avatar (first letter of name)
- ✅ Name and email
- ✅ Conversation count (matches actual)
- ✅ Message count (matches actual)
- ✅ Correct dates

---

## Step 6: Test Recent Activity

Check the **"Recent Activity"** section shows:
- ✅ Latest 10 conversations
- ✅ User names/emails
- ✅ Conversation titles
- ✅ Time ago (e.g., "5m ago", "2h ago")
- ✅ Green checkmark status

---

## Step 7: Test System Status

In the **"System Status"** section, verify:
- ✅ **Database**: Green checkmark
- ✅ **API Service**: Green checkmark
- ✅ **Auth System**: Green checkmark
- ✅ **Storage**: Green checkmark

If any show red ❌:
- Check Supabase connection in `.env.local`
- Verify database tables exist
- Check browser console for errors

---

## Step 8: Test Manual Refresh

1. Create a new message in the main app
2. Go back to admin panel
3. Click the **"Refresh"** button (top right, next to admin name)
4. ✅ **Expected**: Message count increases immediately

---

## Step 9: Test Auto-Refresh

1. Leave admin panel open
2. In another tab, create new conversations/messages
3. Wait 30 seconds
4. ✅ **Expected**: Dashboard auto-updates with new data

---

## 🔍 Debugging Checklist

### If Dashboard Shows All Zeros:

1. ✅ **Check Browser Console** (F12):
   ```
   Look for:
   📊 Loading dashboard statistics...
   ✅ Stats loaded successfully: {...}
   ✅ Activity loaded: X items
   ✅ Users loaded: X users
   ```

2. ✅ **Check Network Tab**:
   - Look for requests to Supabase
   - Should see status 200 (success)
   - If 401/403: RLS policy issue

3. ✅ **Check Supabase Dashboard**:
   - Verify tables exist: `user_profiles`, `conversations`, `messages`
   - Check row counts in each table
   - Verify RLS policies are active

4. ✅ **Check .env.local**:
   ```
   VITE_SUPABASE_URL=https://xxx.supabase.co
   VITE_SUPABASE_ANON_KEY=eyJxxx...
   ```

### If Users List is Empty:

1. Create test users in main app first
2. Check `user_profiles` table in Supabase has data
3. Run RLS policies (Step 1)
4. Click Refresh button in admin panel

### If Data Disappears on Refresh:

This means data is NOT being fetched from database:
1. **Run RLS policies** (most common cause)
2. Check browser console for errors
3. Verify Supabase connection
4. Check that queries are actually running (Network tab)

---

## ✅ Success Criteria

Your admin panel is working correctly when:

- [x] Dashboard loads without errors
- [x] Statistics show real numbers (not zeros)
- [x] Recent activity shows actual conversations
- [x] System status shows green checkmarks
- [x] **Data persists after page refresh**
- [x] **Data persists after logout/login**
- [x] **Data persists after browser restart**
- [x] "View All Users" shows complete user list
- [x] Each user shows correct conversation/message counts
- [x] Manual refresh updates data
- [x] Auto-refresh works (every 30 seconds)

---

## 📊 Expected Console Output

When dashboard loads successfully, you should see:

```
📊 Loading dashboard statistics...
✅ Stats loaded successfully: {totalUsers: 3, totalConversations: 8, totalMessages: 24, activeUsers: 2}
✅ Activity loaded: 8 items
📊 Fetching all users from user_profiles...
✅ Found users: 3
✅ Users with stats processed: 3
✅ Users loaded: 3 users
```

---

## 🐛 Common Issues & Solutions

### Issue: "No users found in database"

**Solution:**
1. Create users in main app first
2. Verify `user_profiles` table has data in Supabase
3. Run RLS policies
4. Refresh admin panel

### Issue: Stats show 0 but users exist

**Solution:**
1. Run RLS policies (Step 1) - **Most common fix!**
2. Check browser console for permission errors
3. Verify table names are correct

### Issue: Data disappears on refresh

**Solution:**
1. This confirms data is NOT from database
2. Run RLS policies immediately
3. Check that policies were created successfully in Supabase

### Issue: "View All Users" button shows (0)

**Solution:**
1. Data fetch failed
2. Check browser console for errors
3. Run RLS policies
4. Verify Supabase connection

---

## 🎯 Final Verification

Run this complete test:

1. ✅ Create 3 test users in main app
2. ✅ Create 5-10 conversations total
3. ✅ Send 20+ messages across conversations
4. ✅ Login to admin panel
5. ✅ Verify all statistics are correct
6. ✅ View all users - see all 3 users
7. ✅ Refresh page - data stays
8. ✅ Logout and login - data stays
9. ✅ Close browser and reopen - data stays

**If all steps pass**: ✅ Your admin panel is fully functional!

**If any step fails**: Check the debugging section above.

---

## 📝 Notes

- Data is fetched **fresh from database** on every load
- Nothing is cached in localStorage
- Auto-refresh keeps data current
- All queries use real-time Supabase data
- RLS policies are required for data access

---

**Need Help?**
- Check browser console (F12) for detailed error messages
- Verify Supabase dashboard shows data exists
- Ensure RLS policies are active
- Check Network tab for failed requests
