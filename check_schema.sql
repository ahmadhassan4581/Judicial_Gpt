-- Check which schema contains the user_profiles table
SELECT 
    schemaname,
    tablename,
    COUNT(*) as row_count
FROM pg_tables 
WHERE tablename IN ('user_profiles', 'conversations', 'messages')
GROUP BY schemaname, tablename
ORDER BY schemaname, tablename;

-- Check user_profiles in catsa_us schema
SELECT COUNT(*) as user_count FROM catsa_us.user_profiles;

-- Check user_profiles in public schema
SELECT COUNT(*) as user_count FROM public.user_profiles;
