-- ============================================
-- CREATE ADMIN USER MANUALLY
-- ============================================
-- Use this when auth.uid() doesn't work in SQL Editor

-- INSTRUCTIONS:
-- 1. First, get your user ID by running the query in STEP 1
-- 2. Copy the UUID from the result
-- 3. Replace 'PASTE-YOUR-UUID-HERE' in STEP 2 with your actual UUID
-- 4. Run STEP 2

-- ============================================
-- STEP 1: GET YOUR USER ID
-- ============================================
-- Run this first to find your UUID
SELECT id, email, created_at, email_confirmed_at
FROM auth.users 
WHERE email = 'ahmadhassand581947@gmail.com';

-- Copy the 'id' value from the result above
-- It will look like: a1b2c3d4-e5f6-7890-abcd-ef1234567890


-- ============================================
-- STEP 2: CREATE ADMIN PROFILE
-- ============================================
-- Replace 'PASTE-YOUR-UUID-HERE' with the UUID from STEP 1

-- IMPORTANT: Make sure to replace the UUID below!
INSERT INTO user_profiles (id, email, name, role, email_verified, created_at, updated_at)
VALUES (
  'PASTE-YOUR-UUID-HERE',  -- ⚠️ REPLACE THIS LINE with your UUID!
  'ahmadhassand581947@gmail.com',
  'Ahmad Hassan',
  'admin',
  true,
  NOW(),
  NOW()
)
ON CONFLICT (id) DO UPDATE SET
  role = 'admin',
  email_verified = true,
  updated_at = NOW();


-- ============================================
-- STEP 3: VERIFY ADMIN PROFILE
-- ============================================
-- Run this to confirm it worked
SELECT id, email, name, role, email_verified, created_at, updated_at
FROM user_profiles
WHERE email = 'ahmadhassand581947@gmail.com';

-- Expected result:
-- role should be 'admin'
-- email_verified should be true


-- ============================================
-- TROUBLESHOOTING
-- ============================================

-- If STEP 1 gives permission error, you're not logged into SQL Editor
-- Try this alternative:

-- List all auth users (requires admin/service role access)
SELECT id, email, created_at FROM auth.users ORDER BY created_at DESC LIMIT 10;

-- If you still can't access auth.users, you have 3 options:
-- Option A: Log into Supabase dashboard with the account that needs admin
-- Option B: Run the Node.js script: npm run create-admin
-- Option C: Use a database client like DBeaver with direct connection

-- ============================================
-- If user_profiles table doesn't exist:
-- Run create_user_profiles_table.sql first
-- ============================================
