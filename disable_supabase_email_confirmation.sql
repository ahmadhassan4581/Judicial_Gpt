-- ============================================
-- Disable Supabase Email Confirmation
-- ============================================
-- This script helps disable email confirmation in Supabase
-- to prevent "Email Rate Limit Exceeded" errors during signup.
-- 
-- IMPORTANT: This should be run in your Supabase SQL Editor
-- Go to: https://app.supabase.com/project/YOUR_PROJECT_ID/sql
-- 
-- After running this, users will be created without email confirmation
-- and we'll handle email verification through our custom SMTP service.

-- Check current auth configuration
SELECT 
  name,
  value
FROM auth.config 
WHERE name IN (
  'DISABLE_SIGNUP',
  'ENABLE_SIGNUP',
  'ENABLE_CONFIRMATIONS',
  'CONFIRM_EMAIL_CHANGE_ENABLED'
);

-- Note: You cannot directly modify auth.config table via SQL
-- Instead, you need to update these settings in the Supabase Dashboard:
-- 
-- 1. Go to: https://app.supabase.com/project/YOUR_PROJECT_ID
-- 2. Navigate to: Authentication → Settings
-- 3. Scroll down to "User Signups" section
-- 4. Set "Enable email confirmations" to OFF
-- 5. Click "Save"
-- 
-- OR via Authentication → Providers → Email:
-- 1. Find the "Email" provider
-- 2. Toggle OFF "Confirm email"
-- 3. Click "Save"

-- Alternatively, if you have access to environment variables:
-- Set GOTRUE_MAILER_AUTOCONFIRM=true in your Supabase project settings

-- Check if email confirmation is currently disabled
-- This query will help you verify the current state
SELECT 
  CASE 
    WHEN EXISTS (
      SELECT 1 FROM auth.config 
      WHERE name = 'ENABLE_CONFIRMATIONS' 
      AND value = 'false'
    ) THEN 'Email confirmation is DISABLED ✅'
    ELSE 'Email confirmation is ENABLED ⚠️ (may cause rate limits)'
  END as confirmation_status;

-- ============================================
-- Manual Steps Required:
-- ============================================
-- 
-- Since auth.config cannot be modified directly via SQL,
-- you must use the Supabase Dashboard:
-- 
-- METHOD 1: Authentication Settings
-- 1. Go to: Authentication → Settings
-- 2. Find "Enable email confirmations"
-- 3. Toggle it OFF
-- 4. Save changes
-- 
-- METHOD 2: Email Provider Settings  
-- 1. Go to: Authentication → Providers
-- 2. Click on "Email" provider
-- 3. Find "Confirm email" setting
-- 4. Toggle it OFF
-- 5. Save changes
-- 
-- METHOD 3: Environment Variables (Advanced)
-- Add this to your Supabase project environment:
-- GOTRUE_MAILER_AUTOCONFIRM=true
-- 
-- ============================================
-- Verification
-- ============================================
-- 
-- After making the changes:
-- 1. Try signing up a new user
-- 2. The user should be created immediately without email confirmation
-- 3. Our custom email verification will handle the email sending
-- 4. No more "Email Rate Limit Exceeded" errors!

-- Create a test to verify email confirmation is disabled
-- (Run this after making the dashboard changes)
DO $$
BEGIN
  RAISE NOTICE 'To test if email confirmation is disabled:';
  RAISE NOTICE '1. Try creating a new user account';
  RAISE NOTICE '2. Check if user.email_confirmed_at is automatically set';
  RAISE NOTICE '3. Verify no Supabase confirmation email is sent';
  RAISE NOTICE '4. Confirm our custom email verification works';
END $$;
