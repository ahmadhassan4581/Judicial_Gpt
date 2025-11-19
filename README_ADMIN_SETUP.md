# Admin Panel Setup - Complete Guide

## 🎯 Overview

This project has a fully functional admin panel with complete CRUD operations that sync between `user_profiles` and `auth.users` tables.

---

## 📁 Important Files

### SQL Scripts
- ✅ **`FINAL_ADMIN_FIX_ALL_IN_ONE.sql`** - THE ONLY SCRIPT YOU NEED
  - Run this once in Supabase SQL Editor
  - Fixes all admin panel issues
  - Sets up bidirectional sync between tables

- 📚 **`final_database_setup.sql`** - Original database schema
  - Reference only, do not run again if already set up

### Application Files
- **`src/services/adminService.js`** - Admin panel backend service
- **`src/components/admin/AdminLogin.jsx`** - Admin login page
- **`src/components/admin/AdminDashboard.jsx`** - Main admin dashboard

---

## 🚀 Setup Instructions

### Step 1: Run the SQL Script (One Time Only)

1. Open **Supabase Dashboard** → **SQL Editor**
2. Click **New Query**
3. Open `FINAL_ADMIN_FIX_ALL_IN_ONE.sql` in your IDE
4. Copy **EVERYTHING** (Ctrl+A, Ctrl+C)
5. Paste into Supabase SQL Editor
6. Click **RUN** button
7. Wait for completion (~10 seconds)

**Expected Output:**
```
========================================
     FINAL ADMIN FIX COMPLETE!        
========================================

USER SYNC STATUS:
  Auth users: X
  Profile users: X
  ✅ All users synced!

RLS POLICIES:
  ✅ user_profiles: PERMISSIVE (allows all)
  ✅ conversations: PERMISSIVE (allows all)
  ✅ messages: PERMISSIVE (allows all)

TRIGGERS:
  ✅ New signups → auto-create user_profiles
  ✅ Profile updates → sync to auth.users
  ✅ Profile deletes → delete from auth.users

✅ READY TO USE!
```

---

## 🎮 Admin Panel Usage

### Access Admin Panel
1. Navigate to: `http://localhost:5173/admin.html`
2. **Username:** `admin`
3. **Password:** `admin123`

### Features Available

#### 1. Dashboard Statistics ✅
- Total Users
- Total Conversations
- Total Messages
- Active Users (last 24 hours)

#### 2. View All Users ✅
- Lists all registered users
- Shows conversation count
- Shows message count
- Shows last active time

#### 3. Edit User ✅
- Click pencil icon on any user
- Edit name and email
- Changes sync to **both** tables:
  - ✅ `user_profiles` table
  - ✅ `auth.users` table (display name)

#### 4. Create User ✅ NEW!
- Click **"Create User"** button
- Fill in user details:
  - Full Name
  - Email Address
  - Password (minimum 6 characters)
- Creates user in **both** tables:
  - ✅ `auth.users` table (authentication)
  - ✅ `user_profiles` table (profile data)
- User can immediately log in with the provided credentials

#### 5. Delete User ✅
- Click trash icon on any user
- Confirm deletion
- Removes user from **both** tables:
  - ✅ `user_profiles` table
  - ✅ `auth.users` table
- Also deletes:
  - All user conversations
  - All user messages

#### 6. View User Details ✅
- Click on any user row
- See full conversation history
- See message statistics
- See user profile information

---

## 🔄 What the Script Does

### 1. User Synchronization
- Syncs all existing `auth.users` to `user_profiles`
- Creates missing profiles for existing authenticated users
- Ensures both tables have matching user counts

### 2. RLS Policy Setup
- Creates PERMISSIVE policies on all tables
- Allows admin panel to perform CRUD operations
- No security blocking for admin operations

### 3. Auto-Sync Triggers

#### Trigger 1: New User Signup
- When user signs up via `auth.users`
- Automatically creates entry in `user_profiles`
- Keeps tables synchronized

#### Trigger 2: Update Sync
- When admin edits user in `user_profiles`
- Automatically updates `auth.users` display name
- Bidirectional sync maintained

#### Trigger 3: Delete Sync
- When admin deletes user from `user_profiles`
- Automatically deletes from `auth.users`
- No orphaned users in either table

---

## ✅ Verification Checklist

After running the script, verify everything works:

### Test 1: View Users
- [ ] Admin panel shows all registered users
- [ ] User count matches `auth.users` count
- [ ] All users have profile data

### Test 2: Edit User
- [ ] Edit a user's name in admin panel
- [ ] Refresh admin panel → name persists ✅
- [ ] Check Supabase Table Editor → `user_profiles` updated ✅
- [ ] Check Supabase Authentication → display name updated ✅

### Test 3: Create User (NEW!)
- [ ] Click "Create User" button in admin panel
- [ ] Fill in name, email, and password (min 6 chars)
- [ ] User created successfully message appears ✅
- [ ] New user appears in admin panel user list ✅
- [ ] Check Supabase Authentication → new user exists ✅
- [ ] Check Supabase Table Editor → profile created ✅
- [ ] Try logging in with new credentials → works ✅

### Test 4: Delete User
- [ ] Delete a user from admin panel
- [ ] Check Supabase Table Editor → user removed ✅
- [ ] Check Supabase Authentication → user removed ✅
- [ ] User conversations and messages also deleted ✅

### Test 5: New Signup
- [ ] User signs up via regular signup page
- [ ] User appears in `auth.users` ✅
- [ ] User automatically appears in `user_profiles` ✅
- [ ] Admin panel shows new user ✅

---

## 🔐 Admin Credentials

**Important:** The current admin login is a "mock" authentication for development.

**Current Credentials:**
- Username: `admin`
- Password: `admin123`

These are hardcoded in `src/components/admin/AdminLogin.jsx`.

### For Production
You should implement proper admin authentication:
1. Create an `admin_users` table
2. Use bcrypt for password hashing
3. Implement real session management
4. Use Supabase service role key for admin operations

---

## 📊 Database Tables

### Primary Tables

#### `public.user_profiles`
- User profile information
- Name, email, profile picture
- Synced with `auth.users`

#### `auth.users`
- Supabase authentication table
- Stores login credentials
- Contains display name in `raw_user_meta_data`

#### `public.conversations`
- User conversation history
- Linked to `user_profiles` via `user_id`

#### `public.messages`
- Individual messages
- Linked to `conversations` via `conversation_id`

---

## 🛠️ Troubleshooting

### Issue: Users not showing in admin panel
**Solution:** Run `FINAL_ADMIN_FIX_ALL_IN_ONE.sql` script

### Issue: Edit not persisting to database
**Solution:** RLS policies blocking - Run the script again

### Issue: Delete shows error message
**Solution:** Run `FINAL_ADMIN_FIX_ALL_IN_ONE.sql` (includes AFTER DELETE trigger fix)

### Issue: Auth table not updating
**Solution:** Sync triggers not installed - Run the script

### Issue: Need to reset everything
**Solution:** 
1. Run `final_database_setup.sql` to reset schema
2. Then run `FINAL_ADMIN_FIX_ALL_IN_ONE.sql`

---

## 📝 Summary

**ONE Script Does Everything:**
- ✅ `FINAL_ADMIN_FIX_ALL_IN_ONE.sql`

**What You Get:**
- ✅ Complete admin CRUD operations
- ✅ Bidirectional sync (profiles ↔ auth)
- ✅ Auto-sync for new signups
- ✅ No RLS blocking issues
- ✅ Clean, working admin panel

**Access Admin Panel:**
- URL: `http://localhost:5173/admin.html`
- Username: `admin`
- Password: `admin123`

---

## 🎉 You're All Set!

Your admin panel is now fully functional with complete CRUD operations that sync across all database tables!

---

**Need Help?**
- Check Supabase SQL Editor for query errors
- Check Browser Console (F12) for frontend errors
- Verify RLS policies in Supabase Dashboard
- Ensure all triggers are active
