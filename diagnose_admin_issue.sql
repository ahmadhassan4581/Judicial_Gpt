-- ============================================
-- DIAGNOSE ADMIN PERMISSION ISSUE
-- ============================================
-- Run this to understand why you're getting "Permission denied"

-- ============================================
-- CHECK 1: Do you have any users?
-- ============================================
SELECT 
  'CHECK 1: Users in Database' as check_name,
  COUNT(*) as user_count
FROM auth.users;

-- Show user details
SELECT 
  id,
  email,
  created_at,
  email_confirmed_at,
  last_sign_in_at
FROM auth.users
ORDER BY created_at DESC;

-- ============================================
-- CHECK 2: Do users have profiles?
-- ============================================
SELECT 
  'CHECK 2: User Profiles' as check_name,
  COUNT(*) as profile_count
FROM user_profiles;

-- Show profile details
SELECT 
  id,
  email,
  name,
  role,
  email_verified,
  created_at
FROM user_profiles
ORDER BY created_at DESC;

-- ============================================
-- CHECK 3: Are there any admins?
-- ============================================
SELECT 
  'CHECK 3: Admin Users' as check_name,
  COUNT(*) as admin_count
FROM user_profiles
WHERE role = 'admin';

-- Show admin details
SELECT 
  up.id,
  up.email,
  up.name,
  up.role,
  up.email_verified,
  au.last_sign_in_at
FROM user_profiles up
JOIN auth.users au ON au.id = up.id
WHERE up.role = 'admin';

-- ============================================
-- CHECK 4: Does system_settings exist and have data?
-- ============================================
SELECT 
  'CHECK 4: System Settings Table' as check_name,
  COUNT(*) as settings_count
FROM system_settings;

-- ============================================
-- CHECK 5: What RLS policies exist?
-- ============================================
SELECT 
  schemaname,
  tablename,
  policyname,
  permissive,
  roles,
  cmd
FROM pg_policies
WHERE tablename IN ('system_settings', 'user_profiles')
ORDER BY tablename, policyname;

-- ============================================
-- DIAGNOSIS COMPLETE
-- ============================================
-- Based on the results above:

-- If CHECK 1 shows 0 users:
--   → Create a user account first via Supabase Dashboard → Authentication → Users

-- If CHECK 2 shows 0 profiles:
--   → User exists but has no profile
--   → Run the INSERT query below to create admin profile

-- If CHECK 3 shows 0 admins:
--   → User has profile but not admin role
--   → Run the UPDATE query below to set admin role

-- If all checks pass but still getting error:
--   → You're not logged in as the admin user
--   → Log out and log back in with admin credentials

-- ============================================
-- FIX: CREATE ADMIN PROFILE
-- ============================================
-- Run this if you have users but no admin profiles
-- Replace email with your actual email from CHECK 1

INSERT INTO user_profiles (id, email, name, role, email_verified, created_at, updated_at)
SELECT 
  au.id,
  au.email,
  'Admin User',  -- Change this name
  'admin',
  true,
  NOW(),
  NOW()
FROM auth.users au
WHERE au.email = 'ahmadhassand581947@gmail.com'  -- Change to your email
ON CONFLICT (id) DO UPDATE SET
  role = 'admin',
  email_verified = true,
  updated_at = NOW();

-- Verify it worked
SELECT 
  up.id,
  up.email,
  up.name,
  up.role,
  up.email_verified
FROM user_profiles up
WHERE up.role = 'admin';
