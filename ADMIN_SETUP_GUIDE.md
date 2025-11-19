# 🚀 Admin Panel Setup Guide

## Quick Start

Your admin panel has been created and integrated with your Supabase database to show **real-time data**!

### 1. Access the Admin Panel

**Option A: From Login Page**
- Go to your app login page
- Look for the **"Admin Portal"** button (blue gradient button)
- Click it to go to admin login

**Option B: Direct URL**
```
Development: http://localhost:5173/admin.html
Production: https://yourdomain.com/admin.html
```

### 2. Login Credentials

```
Username: admin
Password: admin123
```

### 3. Run the Application

```bash
npm run dev
```

Then navigate to `http://localhost:5173/admin.html`

---

## ✅ What Data is Displayed

The admin dashboard fetches **real data** from your Supabase database:

### Statistics Cards
- **Total Users** - Count from `user_profiles` table
- **Total Conversations** - Count from `conversations` table
- **Total Messages** - Count from `messages` table
- **Active Users (24h)** - Users with recent activity

### Recent Activity
- Latest 10 conversations
- Shows user name/email
- Conversation title
- Time ago

### System Status
- ✅ Database connection status
- ✅ Auth system status
- ✅ Storage system status
- ✅ API service (always online)

---

## 🔄 Features

- **Auto-refresh**: Dashboard updates every 30 seconds
- **Manual Refresh**: Click the "Refresh" button in header
- **Real-time**: All data comes from your database
- **Error Handling**: Shows clear errors if something fails

---

## ⚠️ Troubleshooting: Data Not Showing?

If your dashboard shows 0 for all stats or no recent activity, it's likely an **RLS (Row Level Security)** policy issue.

### Solution: Enable Admin Read Access

1. **Open Supabase Dashboard**
2. **Go to SQL Editor**
3. **Run this SQL** (we've provided the file):

```bash
# Open the file: admin_rls_policies.sql
```

Or manually run:

```sql
-- Allow read access for admin panel
CREATE POLICY "Admin read access for user_profiles"
ON user_profiles FOR SELECT
USING (true);

CREATE POLICY "Admin read access for conversations"
ON conversations FOR SELECT
USING (true);

CREATE POLICY "Admin read access for messages"
ON messages FOR SELECT
USING (true);
```

4. **Refresh the admin dashboard**

### Check Browser Console

Open Developer Tools (F12) and check the Console tab for errors:
- ❌ Red errors = database connection issue
- ✅ Green logs = data loading successfully

---

## 📁 Files Created

```
src/
├── components/
│   └── admin/
│       ├── AdminLogin.jsx        ✅ Login page
│       └── AdminDashboard.jsx    ✅ Dashboard with real data
├── services/
│   └── adminService.js           ✅ Database queries
├── AdminApp.jsx                  ✅ Admin routing
└── admin.jsx                     ✅ Admin entry point

admin.html                        ✅ Admin HTML page
admin_rls_policies.sql            ✅ Database policies
ADMIN_PANEL.md                    ✅ Full documentation
```

---

## 🔐 Security Notes

### Development
The current setup uses:
- localStorage for admin session
- Test credentials (admin/admin123)
- Anon key for database access

**This is fine for development!**

### Production
Before deploying:

1. **Change admin credentials** in `AdminLogin.jsx`:
   ```javascript
   const ADMIN_CREDENTIALS = {
     username: "your-secure-username",
     password: "your-secure-password"
   };
   ```

2. **Use service role key** (not anon key) for admin queries
3. **Add backend authentication** instead of localStorage
4. **Enable IP whitelisting** for admin routes
5. **Add audit logging** for admin actions

See `ADMIN_PANEL.md` for detailed security recommendations.

---

## 📊 Testing the Dashboard

### 1. Create Test Data

Login to your main app and:
- Create a user account
- Start some conversations
- Send messages

### 2. Check Admin Dashboard

Go to admin panel and verify:
- User count increases
- Conversation count shows
- Message count displays
- Recent activity shows your conversations

### 3. Verify Real-time Updates

- Make changes in the main app
- Click "Refresh" in admin panel
- See updated statistics

---

## 🎯 Next Steps

### Immediate
- [ ] Login to admin panel with test credentials
- [ ] Verify database connection
- [ ] Check if statistics show real data
- [ ] If no data, run the RLS policies SQL

### Optional Enhancements
- [ ] Change admin credentials
- [ ] Customize dashboard colors/branding
- [ ] Add more statistics
- [ ] Export data functionality
- [ ] User management features

---

## 📞 Need Help?

### Common Issues

**Q: Dashboard shows all zeros**
A: Run `admin_rls_policies.sql` in Supabase SQL editor

**Q: Can't login to admin panel**
A: Check credentials: `admin` / `admin123`

**Q: Admin button not showing on login page**
A: Clear browser cache and refresh

**Q: Red errors in console**
A: Check `.env.local` has correct Supabase credentials

### Debug Checklist

1. ✅ Dev server running: `npm run dev`
2. ✅ Supabase credentials in `.env.local`
3. ✅ Database tables exist: `user_profiles`, `conversations`, `messages`
4. ✅ RLS policies allow read access
5. ✅ Browser console shows no errors
6. ✅ Network tab shows successful API calls

---

## 🎉 Success!

Once everything is working, you should see:
- ✅ Real user counts
- ✅ Actual conversations listed
- ✅ Accurate message totals
- ✅ Green status indicators
- ✅ Recent activity with real data

**Your admin panel is now connected to your database and showing live data!**

---

**Documentation**: See `ADMIN_PANEL.md` for complete reference  
**Database Policies**: See `admin_rls_policies.sql` for RLS setup  
**Support**: Check browser console for debugging info
