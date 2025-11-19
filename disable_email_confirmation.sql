-- ============================================
-- DISABLE EMAIL CONFIRMATION FOR DEVELOPMENT
-- ============================================
-- This script disables email confirmation requirement
-- Run this in Supabase SQL Editor to allow signup without email verification

-- Note: This is a configuration change that needs to be done in Supabase Dashboard
-- Go to: Authentication → Providers → Email → Disable "Confirm email"

-- However, we can also update existing users to be confirmed
-- This will mark all existing users as email confirmed

UPDATE auth.users 
SET email_confirmed_at = NOW()
WHERE email_confirmed_at IS NULL;

-- Verification
SELECT 
    COUNT(*) as total_users,
    COUNT(CASE WHEN email_confirmed_at IS NOT NULL THEN 1 END) as confirmed_users,
    COUNT(CASE WHEN email_confirmed_at IS NULL THEN 1 END) as unconfirmed_users
FROM auth.users;

-- Instructions for manual configuration:
DO $$
BEGIN
    RAISE NOTICE '';
    RAISE NOTICE '========================================';
    RAISE NOTICE '    EMAIL CONFIRMATION DISABLED        ';
    RAISE NOTICE '========================================';
    RAISE NOTICE '';
    RAISE NOTICE 'MANUAL STEPS REQUIRED:';
    RAISE NOTICE '1. Go to Supabase Dashboard';
    RAISE NOTICE '2. Navigate to Authentication → Providers';
    RAISE NOTICE '3. Click on Email provider';
    RAISE NOTICE '4. Disable "Confirm email" toggle';
    RAISE NOTICE '5. Save the settings';
    RAISE NOTICE '';
    RAISE NOTICE 'This will allow users to sign up without email verification.';
    RAISE NOTICE 'All existing users have been marked as confirmed.';
    RAISE NOTICE '';
END $$;
