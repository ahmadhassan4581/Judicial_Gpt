-- ====================================================================
-- ADD USER STATUS AND ROLES
-- ====================================================================
-- This adds status and role management to user_profiles
-- ====================================================================

-- Add status and role columns to user_profiles
ALTER TABLE public.user_profiles
ADD COLUMN IF NOT EXISTS status TEXT DEFAULT 'active' CHECK (status IN ('active', 'suspended', 'banned')),
ADD COLUMN IF NOT EXISTS role TEXT DEFAULT 'user' CHECK (role IN ('admin', 'moderator', 'user'));

-- Update existing users to have 'active' status and 'user' role
UPDATE public.user_profiles
SET 
    status = COALESCE(status, 'active'),
    role = COALESCE(role, 'user')
WHERE status IS NULL OR role IS NULL;

-- Create index for faster queries
CREATE INDEX IF NOT EXISTS idx_user_profiles_status ON public.user_profiles(status);
CREATE INDEX IF NOT EXISTS idx_user_profiles_role ON public.user_profiles(role);

-- ====================================================================
-- VERIFICATION
-- ====================================================================

DO $$
BEGIN
    RAISE NOTICE '';
    RAISE NOTICE '========================================';
    RAISE NOTICE '   USER STATUS & ROLES ADDED!         ';
    RAISE NOTICE '========================================';
    RAISE NOTICE '';
    RAISE NOTICE 'NEW COLUMNS:';
    RAISE NOTICE '  ✅ status (active, suspended, banned)';
    RAISE NOTICE '  ✅ role (admin, moderator, user)';
    RAISE NOTICE '';
    RAISE NOTICE 'DEFAULT VALUES:';
    RAISE NOTICE '  • All existing users: active';
    RAISE NOTICE '  • All existing users: user role';
    RAISE NOTICE '';
END $$;

-- Show users with new columns
SELECT 
    name,
    email,
    status,
    role,
    created_at
FROM public.user_profiles
ORDER BY created_at DESC
LIMIT 10;
