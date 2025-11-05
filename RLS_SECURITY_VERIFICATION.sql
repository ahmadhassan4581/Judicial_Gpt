-- ============================================
-- Row-Level Security (RLS) Verification Script
-- ============================================
-- Run this script in your Supabase SQL Editor to verify
-- that all security policies are properly configured
-- ============================================

-- STEP 1: Check RLS is enabled on all tables
-- Expected: All tables should have rowsecurity = true
SELECT 
  schemaname,
  tablename,
  rowsecurity,
  CASE 
    WHEN rowsecurity = true THEN '✅ ENABLED'
    ELSE '❌ DISABLED - SECURITY RISK!'
  END as status
FROM pg_tables
WHERE schemaname = 'public'
  AND tablename IN (
    'user_profiles',
    'conversations', 
    'messages',
    'profiles'  -- Add any other user data tables here
  )
ORDER BY tablename;

-- ============================================
-- STEP 2: List all RLS policies
-- Expected: Each table should have policies for SELECT, INSERT, UPDATE, DELETE
-- ============================================
SELECT 
  schemaname,
  tablename,
  policyname,
  cmd AS operation,
  CASE 
    WHEN cmd = 'SELECT' THEN '🔍 Read Access'
    WHEN cmd = 'INSERT' THEN '➕ Write Access'
    WHEN cmd = 'UPDATE' THEN '✏️ Update Access'
    WHEN cmd = 'DELETE' THEN '🗑️ Delete Access'
    ELSE cmd
  END as operation_type,
  qual AS policy_condition,
  with_check AS insert_condition
FROM pg_policies
WHERE schemaname = 'public'
ORDER BY tablename, cmd;

-- ============================================
-- STEP 3: Verify user_profiles policies
-- ============================================
-- Check if users can only access their own profile

-- If this query returns rows, it means user_profiles has RLS enabled
SELECT 
  tablename,
  policyname,
  cmd,
  qual
FROM pg_policies
WHERE schemaname = 'public' 
  AND tablename = 'user_profiles'
  AND qual LIKE '%auth.uid()%';

-- ============================================
-- STEP 4: Verify conversations policies
-- ============================================
-- Check if users can only access their own conversations

SELECT 
  tablename,
  policyname,
  cmd,
  qual
FROM pg_policies
WHERE schemaname = 'public' 
  AND tablename = 'conversations'
  AND qual LIKE '%user_id%auth.uid()%';

-- ============================================
-- STEP 5: Verify messages policies
-- ============================================
-- Check if users can only access messages from their conversations

SELECT 
  tablename,
  policyname,
  cmd,
  qual
FROM pg_policies
WHERE schemaname = 'public' 
  AND tablename = 'messages';

-- ============================================
-- STEP 6: Check for weak or missing policies
-- ============================================
-- This checks for policies that allow all access (security risk)

SELECT 
  schemaname,
  tablename,
  policyname,
  '⚠️ WARNING: This policy may be too permissive' as warning
FROM pg_policies
WHERE schemaname = 'public'
  AND (
    qual LIKE '%true%' 
    OR qual IS NULL
  )
  AND policyname NOT LIKE '%anon%'
  AND policyname NOT LIKE '%public%';

-- ============================================
-- STEP 7: Tables without RLS (CRITICAL SECURITY ISSUE)
-- ============================================
-- Any table with user data MUST have RLS enabled

SELECT 
  schemaname,
  tablename,
  '🚨 CRITICAL: RLS is DISABLED on this table!' as security_status,
  'Enable RLS immediately: ALTER TABLE ' || tablename || ' ENABLE ROW LEVEL SECURITY;' as fix_command
FROM pg_tables
WHERE schemaname = 'public'
  AND rowsecurity = false
  AND tablename NOT IN (
    -- Exclude system/public tables that don't need RLS
    'migrations',
    'schema_migrations'
  )
ORDER BY tablename;

-- ============================================
-- RECOMMENDED POLICIES TO IMPLEMENT
-- ============================================
-- If the above queries show missing policies, use these templates:

/*
-- USER PROFILES: Users can only see/edit their own profile
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own profile"
ON user_profiles FOR SELECT
USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
ON user_profiles FOR UPDATE
USING (auth.uid() = id)
WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
ON user_profiles FOR INSERT
WITH CHECK (auth.uid() = id);

-- CONVERSATIONS: Users can only access their own conversations
ALTER TABLE conversations ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own conversations"
ON conversations FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users can create own conversations"
ON conversations FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own conversations"
ON conversations FOR UPDATE
USING (auth.uid() = user_id)
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own conversations"
ON conversations FOR DELETE
USING (auth.uid() = user_id);

-- MESSAGES: Users can only access messages from their conversations
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own messages"
ON messages FOR SELECT
USING (
  auth.uid() IN (
    SELECT user_id FROM conversations WHERE id = messages.conversation_id
  )
);

CREATE POLICY "Users can create messages in own conversations"
ON messages FOR INSERT
WITH CHECK (
  auth.uid() IN (
    SELECT user_id FROM conversations WHERE id = messages.conversation_id
  )
);

CREATE POLICY "Users can update own messages"
ON messages FOR UPDATE
USING (
  auth.uid() IN (
    SELECT user_id FROM conversations WHERE id = messages.conversation_id
  )
)
WITH CHECK (
  auth.uid() IN (
    SELECT user_id FROM conversations WHERE id = messages.conversation_id
  )
);

CREATE POLICY "Users can delete own messages"
ON messages FOR DELETE
USING (
  auth.uid() IN (
    SELECT user_id FROM conversations WHERE id = messages.conversation_id
  )
);
*/

-- ============================================
-- SECURITY CHECKLIST
-- ============================================
/*
✅ RLS is enabled on all user data tables
✅ Each table has policies for SELECT, INSERT, UPDATE, DELETE
✅ Policies use auth.uid() to restrict access to user's own data
✅ No policies with USING (true) or overly permissive conditions
✅ Service role key is NEVER exposed in frontend
✅ Anon key is used in frontend (safe with RLS)
✅ JWT tokens have short expiration (1 hour default)
✅ All tables are in public schema or private schema if needed
*/

-- ============================================
-- TEST YOUR RLS POLICIES
-- ============================================
-- After setting up policies, test them by:
-- 1. Creating two test users
-- 2. Try to access data from User A while logged in as User B
-- 3. Verify that User B cannot see User A's data
-- 4. Check that appropriate errors are returned for unauthorized access

-- Example test query (run as authenticated user):
-- SELECT * FROM conversations WHERE user_id != auth.uid();
-- Expected: This should return 0 rows (you can't see others' conversations)
