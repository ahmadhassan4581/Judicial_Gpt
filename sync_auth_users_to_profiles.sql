-- Sync Auth Users to user_profiles table
-- This will create user_profiles entries for all auth.users that don't have one

-- First, check what's currently in user_profiles
SELECT COUNT(*) as current_profile_count FROM public.user_profiles;

-- Check how many auth users exist
SELECT COUNT(*) as auth_user_count FROM auth.users;

-- Find auth users without profiles
SELECT 
    au.id,
    au.email,
    au.raw_user_meta_data->>'name' as name,
    au.created_at
FROM auth.users au
LEFT JOIN public.user_profiles up ON au.id = up.id
WHERE up.id IS NULL;

-- Insert missing user profiles
INSERT INTO public.user_profiles (id, email, name, created_at, updated_at)
SELECT 
    au.id,
    au.email,
    COALESCE(au.raw_user_meta_data->>'name', au.raw_user_meta_data->>'full_name', split_part(au.email, '@', 1)) as name,
    au.created_at,
    au.updated_at
FROM auth.users au
LEFT JOIN public.user_profiles up ON au.id = up.id
WHERE up.id IS NULL
ON CONFLICT (id) DO NOTHING;

-- Verify the sync
SELECT 
    (SELECT COUNT(*) FROM auth.users) as auth_users,
    (SELECT COUNT(*) FROM public.user_profiles) as profile_users,
    (SELECT COUNT(*) FROM auth.users au LEFT JOIN public.user_profiles up ON au.id = up.id WHERE up.id IS NULL) as missing_profiles;
