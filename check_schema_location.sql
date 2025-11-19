-- Run this in Supabase SQL Editor to check where your tables actually are

-- Check in public schema
SELECT 'public' as schema_name, COUNT(*) as user_count 
FROM public.user_profiles
UNION ALL
-- Check in catsa_us schema  
SELECT 'catsa_us' as schema_name, COUNT(*) as user_count
FROM catsa_us.user_profiles;

-- List all schemas
SELECT schema_name 
FROM information_schema.schemata 
WHERE schema_name NOT IN ('information_schema', 'pg_catalog', 'pg_toast')
ORDER BY schema_name;

-- Check which schema has the tables
SELECT 
    table_schema,
    table_name,
    (SELECT COUNT(*) FROM information_schema.columns 
     WHERE table_schema = t.table_schema AND table_name = t.table_name) as column_count
FROM information_schema.tables t
WHERE table_name IN ('user_profiles', 'conversations', 'messages')
ORDER BY table_schema, table_name;
