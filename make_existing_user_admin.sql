-- ============================================
-- MAKE AN EXISTING USER ADMIN
-- ============================================
-- Use this AFTER creating a user account

-- ============================================
-- STEP 1: LIST ALL USERS
-- ============================================
-- See what users exist in your database
SELECT id, email, created_at, email_confirmed_at
FROM auth.users
ORDER BY created_at DESC;

-- If you see users, proceed to STEP 2
-- If no users found, create a user first via:
--   - Your app's signup page
--   - Supabase Dashboard → Authentication → Users → Add User


-- ============================================
-- STEP 2: CREATE/UPDATE ADMIN PROFILE
-- ============================================
-- Replace the email below with the actual email from STEP 1

-- Method A: Using email (easier)
INSERT INTO user_profiles (id, email, name, role, email_verified, created_at, updated_at)
SELECT 
  au.id,
  au.email,
  'Ahmad Hassan',  -- Change this name as needed
  'admin',
  true,
  NOW(),
  NOW()
FROM auth.users au
WHERE au.email = 'ahmadhassand581947@gmail.com'  -- Change this email
ON CONFLICT (id) DO UPDATE SET
  role = 'admin',
  email_verified = true,
  updated_at = NOW();


-- ============================================
-- STEP 3: VERIFY IT WORKED
-- ============================================
SELECT 
  up.id,
  up.email,
  up.name,
  up.role,
  up.email_verified,
  au.created_at,
  up.updated_at
FROM user_profiles up
JOIN auth.users au ON au.id = up.id
WHERE up.role = 'admin';

-- You should see at least one row with role='admin'


-- ============================================
-- TROUBLESHOOTING
-- ============================================

-- Problem: "no rows returned" in STEP 1
-- Solution: Create a user first!
--   1. Go to Supabase Dashboard → Authentication → Users
--   2. Click "Add User"
--   3. Enter email and password
--   4. Check "Auto Confirm User"
--   5. Then run this script again

-- Problem: "table user_profiles does not exist"
-- Solution: Run create_user_profiles_table.sql first

-- Problem: STEP 2 creates 0 rows
-- Solution: The email doesn't match any user
--   Check the email spelling
--   Make sure the user exists in auth.users
