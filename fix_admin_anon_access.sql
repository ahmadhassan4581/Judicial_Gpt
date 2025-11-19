-- Allow ANON role to access data (for admin dashboard)
-- The admin panel uses the anon key, so we need to grant anon role access

-- Grant SELECT permissions to anon role
GRANT SELECT ON public.user_profiles TO anon;
GRANT SELECT ON public.conversations TO anon;
GRANT SELECT ON public.messages TO anon;

-- Also grant to authenticated just in case
GRANT SELECT ON public.user_profiles TO authenticated;
GRANT SELECT ON public.conversations TO authenticated;
GRANT SELECT ON public.messages TO authenticated;

-- Create explicit anon policies
DROP POLICY IF EXISTS "anon_read_user_profiles" ON public.user_profiles;
CREATE POLICY "anon_read_user_profiles"
ON public.user_profiles
FOR SELECT
TO anon
USING (true);

DROP POLICY IF EXISTS "anon_read_conversations" ON public.conversations;
CREATE POLICY "anon_read_conversations"
ON public.conversations
FOR SELECT
TO anon
USING (true);

DROP POLICY IF EXISTS "anon_read_messages" ON public.messages;
CREATE POLICY "anon_read_messages"
ON public.messages
FOR SELECT
TO anon
USING (true);

-- Test the query that admin dashboard uses
SELECT COUNT(*) as total_users FROM public.user_profiles;
SELECT * FROM public.user_profiles LIMIT 5;

-- Verify all policies
SELECT 
    schemaname,
    tablename, 
    policyname, 
    roles,
    cmd,
    CASE 
        WHEN qual IS NOT NULL THEN 'Has USING clause'
        ELSE 'No USING clause'
    END as using_clause
FROM pg_policies
WHERE tablename IN ('user_profiles', 'conversations', 'messages')
ORDER BY tablename, policyname;
