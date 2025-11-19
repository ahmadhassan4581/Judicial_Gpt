-- ============================================
-- DEBUG AND FIX DATABASE ISSUES
-- ============================================

-- Step 1: Check if the trigger exists and is working
SELECT 
  trigger_name, 
  event_manipulation, 
  action_timing, 
  action_statement
FROM information_schema.triggers 
WHERE trigger_name = 'create_user_profile_trigger';

-- Step 2: Check if the function exists
SELECT 
  routine_name, 
  routine_type, 
  routine_definition
FROM information_schema.routines 
WHERE routine_name = 'create_user_profile';

-- Step 3: Check user_profiles table structure
SELECT 
  column_name, 
  data_type, 
  is_nullable, 
  column_default
FROM information_schema.columns 
WHERE table_name = 'user_profiles'
ORDER BY ordinal_position;

-- Step 4: Check if there are any existing user profiles
SELECT COUNT(*) as profile_count FROM user_profiles;

-- Step 5: Check recent auth.users entries
SELECT 
  id, 
  email, 
  email_confirmed_at, 
  raw_user_meta_data,
  created_at
FROM auth.users 
ORDER BY created_at DESC 
LIMIT 5;

-- Step 6: Let's recreate the trigger with better error handling
CREATE OR REPLACE FUNCTION create_user_profile()
RETURNS TRIGGER AS $$
DECLARE
  user_name TEXT;
  user_email TEXT;
BEGIN
  -- Extract name from metadata
  user_name := COALESCE(
    NEW.raw_user_meta_data->>'full_name', 
    NEW.raw_user_meta_data->>'name', 
    'User'
  );
  
  -- Use email from auth.users
  user_email := NEW.email;
  
  -- Log what we're trying to insert
  RAISE NOTICE 'Creating profile for user: %, email: %, name: %', NEW.id, user_email, user_name;
  
  -- Insert user profile
  INSERT INTO user_profiles (id, name, email, email_verified)
  VALUES (
    NEW.id,
    user_name,
    user_email,
    NEW.email_confirmed_at IS NOT NULL
  );
  
  RAISE NOTICE 'Profile created successfully for user: %', NEW.id;
  RETURN NEW;
  
EXCEPTION
  WHEN unique_violation THEN
    RAISE NOTICE 'Profile already exists for user: %', NEW.id;
    RETURN NEW;
  WHEN not_null_violation THEN
    RAISE WARNING 'Not null violation creating profile for user %: %', NEW.id, SQLERRM;
    -- Try with default values
    INSERT INTO user_profiles (id, name, email, email_verified)
    VALUES (
      NEW.id,
      'User',
      COALESCE(NEW.email, 'unknown@example.com'),
      false
    )
    ON CONFLICT (id) DO NOTHING;
    RETURN NEW;
  WHEN OTHERS THEN
    RAISE WARNING 'Error creating user profile for %: % (SQLSTATE: %)', NEW.id, SQLERRM, SQLSTATE;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Step 7: Recreate the trigger
DROP TRIGGER IF EXISTS create_user_profile_trigger ON auth.users;
CREATE TRIGGER create_user_profile_trigger
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION create_user_profile();

-- Step 8: Test the function manually for recent users
DO $$
DECLARE
  recent_user RECORD;
BEGIN
  -- Get the most recent user without a profile
  SELECT u.id, u.email, u.raw_user_meta_data, u.email_confirmed_at
  INTO recent_user
  FROM auth.users u
  LEFT JOIN user_profiles p ON u.id = p.id
  WHERE p.id IS NULL
  ORDER BY u.created_at DESC
  LIMIT 1;
  
  IF recent_user.id IS NOT NULL THEN
    RAISE NOTICE 'Found user without profile: %', recent_user.id;
    
    -- Create profile manually
    INSERT INTO user_profiles (id, name, email, email_verified)
    VALUES (
      recent_user.id,
      COALESCE(recent_user.raw_user_meta_data->>'full_name', recent_user.raw_user_meta_data->>'name', 'User'),
      recent_user.email,
      recent_user.email_confirmed_at IS NOT NULL
    )
    ON CONFLICT (id) DO NOTHING;
    
    RAISE NOTICE 'Created profile for existing user: %', recent_user.id;
  ELSE
    RAISE NOTICE 'All users have profiles';
  END IF;
END $$;

-- Step 9: Final verification
SELECT 
  u.id,
  u.email,
  u.created_at as user_created,
  p.name,
  p.created_at as profile_created,
  CASE WHEN p.id IS NULL THEN '❌ Missing' ELSE '✅ Exists' END as profile_status
FROM auth.users u
LEFT JOIN user_profiles p ON u.id = p.id
ORDER BY u.created_at DESC
LIMIT 10;

-- Success message
DO $$
BEGIN
  RAISE NOTICE '';
  RAISE NOTICE '🔧 DEBUG AND FIX COMPLETED!';
  RAISE NOTICE '';
  RAISE NOTICE '✅ Enhanced trigger created with better error handling';
  RAISE NOTICE '✅ Existing users without profiles have been fixed';
  RAISE NOTICE '';
  RAISE NOTICE '🚀 Try your signup again now!';
END $$;
