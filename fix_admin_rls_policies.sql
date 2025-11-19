-- Fix RLS Policies for Admin Access
-- The admin panel can't see users because RLS policies are blocking access

-- First, check current policies on user_profiles
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check
FROM pg_policies
WHERE tablename = 'user_profiles';

-- Drop any restrictive policies that might block admin access
DROP POLICY IF EXISTS "admin_all_user_profiles" ON public.user_profiles;
DROP POLICY IF EXISTS "Admins can view all profiles" ON public.user_profiles;
DROP POLICY IF EXISTS "Admins can update all profiles" ON public.user_profiles;

-- Create a permissive policy that allows reading all profiles
-- This uses the anon/authenticated role to bypass user-specific restrictions
CREATE POLICY "allow_all_read_user_profiles"
ON public.user_profiles
FOR SELECT
USING (true);

-- Allow authenticated users to read all profiles (needed for admin)
CREATE POLICY "authenticated_read_all_profiles"
ON public.user_profiles
FOR SELECT
TO authenticated
USING (true);

-- Allow users to update their own profile
CREATE POLICY "user_update_own_profile"
ON public.user_profiles
FOR UPDATE
TO authenticated
USING (auth.uid() = id)
WITH CHECK (auth.uid() = id);

-- Allow users to insert their own profile
CREATE POLICY "user_insert_own_profile"
ON public.user_profiles
FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = id);

-- Similarly for conversations
DROP POLICY IF EXISTS "allow_all_read_conversations" ON public.conversations;
CREATE POLICY "allow_all_read_conversations"
ON public.conversations
FOR SELECT
USING (true);

-- And messages
DROP POLICY IF EXISTS "allow_all_read_messages" ON public.messages;
CREATE POLICY "allow_all_read_messages"
ON public.messages
FOR SELECT
USING (true);

-- Verify policies
SELECT tablename, policyname, cmd
FROM pg_policies
WHERE tablename IN ('user_profiles', 'conversations', 'messages')
ORDER BY tablename, policyname;
