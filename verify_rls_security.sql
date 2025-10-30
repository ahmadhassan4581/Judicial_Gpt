-- ============================================
-- SUPABASE SECURITY VERIFICATION SCRIPT
-- ============================================
-- Run this in your Supabase SQL Editor to verify security

-- ============================================
-- 1. CHECK IF RLS IS ENABLED
-- ============================================
SELECT 
    schemaname,
    tablename,
    CASE 
        WHEN rowsecurity = true THEN '✅ ENABLED'
        ELSE '❌ DISABLED - SECURITY RISK!'
    END as rls_status
FROM pg_tables
WHERE schemaname = 'public'
AND tablename IN ('conversations', 'messages', 'user_profiles')
ORDER BY tablename;

-- ============================================
-- 2. LIST ALL RLS POLICIES
-- ============================================
SELECT 
    tablename,
    policyname,
    cmd as operation,
    CASE 
        WHEN qual IS NOT NULL THEN 'Has USING clause ✅'
        ELSE 'No USING clause ⚠️'
    END as using_check,
    CASE 
        WHEN with_check IS NOT NULL THEN 'Has WITH CHECK ✅'
        ELSE 'No WITH CHECK ⚠️'
    END as with_check_status
FROM pg_policies
WHERE schemaname = 'public'
ORDER BY tablename, policyname;

-- ============================================
-- 3. CHECK FOR TABLES WITHOUT RLS
-- ============================================
SELECT 
    tablename,
    '❌ RLS NOT ENABLED - CRITICAL SECURITY RISK!' as warning
FROM pg_tables
WHERE schemaname = 'public'
AND rowsecurity = false
AND tablename NOT LIKE 'pg_%'
AND tablename NOT LIKE 'sql_%';

-- ============================================
-- 4. RECOMMENDED RLS POLICIES (IF MISSING)
-- ============================================

-- Enable RLS on all tables (if not already enabled)
-- ALTER TABLE conversations ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;

-- Conversations: Users can only access their own conversations
-- CREATE POLICY "Users can view own conversations"
-- ON conversations FOR SELECT
-- USING (auth.uid() = user_id);

-- CREATE POLICY "Users can insert own conversations"
-- ON conversations FOR INSERT
-- WITH CHECK (auth.uid() = user_id);

-- CREATE POLICY "Users can update own conversations"
-- ON conversations FOR UPDATE
-- USING (auth.uid() = user_id)
-- WITH CHECK (auth.uid() = user_id);

-- CREATE POLICY "Users can delete own conversations"
-- ON conversations FOR DELETE
-- USING (auth.uid() = user_id);

-- Messages: Users can only access messages in their conversations
-- CREATE POLICY "Users can view own messages"
-- ON messages FOR SELECT
-- USING (
--   EXISTS (
--     SELECT 1 FROM conversations
--     WHERE conversations.id = messages.conversation_id
--     AND conversations.user_id = auth.uid()
--   )
-- );

-- CREATE POLICY "Users can insert own messages"
-- ON messages FOR INSERT
-- WITH CHECK (
--   EXISTS (
--     SELECT 1 FROM conversations
--     WHERE conversations.id = messages.conversation_id
--     AND conversations.user_id = auth.uid()
--   )
-- );

-- CREATE POLICY "Users can update own messages"
-- ON messages FOR UPDATE
-- USING (
--   EXISTS (
--     SELECT 1 FROM conversations
--     WHERE conversations.id = messages.conversation_id
--     AND conversations.user_id = auth.uid()
--   )
-- );

-- CREATE POLICY "Users can delete own messages"
-- ON messages FOR DELETE
-- USING (
--   EXISTS (
--     SELECT 1 FROM conversations
--     WHERE conversations.id = messages.conversation_id
--     AND conversations.user_id = auth.uid()
--   )
-- );

-- User Profiles: Users can only access their own profile
-- CREATE POLICY "Users can view own profile"
-- ON user_profiles FOR SELECT
-- USING (auth.uid() = id);

-- CREATE POLICY "Users can update own profile"
-- ON user_profiles FOR UPDATE
-- USING (auth.uid() = id)
-- WITH CHECK (auth.uid() = id);

-- ============================================
-- 5. TEST RLS POLICIES (AS AUTHENTICATED USER)
-- ============================================
-- This will test if policies work correctly
-- Run this after setting up policies

-- Test 1: Try to access another user's conversation (should fail)
-- SELECT * FROM conversations WHERE user_id != auth.uid() LIMIT 1;
-- Expected: No rows returned

-- Test 2: Access your own conversations (should succeed)
-- SELECT * FROM conversations WHERE user_id = auth.uid() LIMIT 5;
-- Expected: Your conversations returned

-- ============================================
-- 6. SECURITY SUMMARY
-- ============================================
SELECT 
    'Security Check Complete' as status,
    COUNT(*) FILTER (WHERE rowsecurity = true) as tables_with_rls,
    COUNT(*) FILTER (WHERE rowsecurity = false) as tables_without_rls,
    CASE 
        WHEN COUNT(*) FILTER (WHERE rowsecurity = false) = 0 
        THEN '✅ All tables protected'
        ELSE '❌ Some tables are unprotected - SECURITY RISK!'
    END as overall_status
FROM pg_tables
WHERE schemaname = 'public'
AND tablename IN ('conversations', 'messages', 'user_profiles');
