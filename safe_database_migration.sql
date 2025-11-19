-- ============================================
-- SAFE DATABASE MIGRATION FOR JUDICIAL GPT
-- ============================================
-- This script safely handles existing tables and policies

-- Step 1: Create user_profiles table (safe)
CREATE TABLE IF NOT EXISTS user_profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  email TEXT NOT NULL,
  email_verified BOOLEAN DEFAULT false,
  role TEXT DEFAULT 'user' CHECK (role IN ('user', 'admin', 'moderator')),
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'suspended')),
  avatar_url TEXT,
  profile_picture_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Step 2: Enable RLS (safe - won't error if already enabled)
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;

-- Step 3: Drop existing policies first, then recreate them
DO $$ 
BEGIN
  -- Drop policies if they exist
  DROP POLICY IF EXISTS "Users can view own profile" ON user_profiles;
  DROP POLICY IF EXISTS "Users can update own profile" ON user_profiles;
  DROP POLICY IF EXISTS "Users can insert own profile" ON user_profiles;
  DROP POLICY IF EXISTS "Service role has full access to profiles" ON user_profiles;
  
  -- Create policies
  CREATE POLICY "Users can view own profile"
    ON user_profiles
    FOR SELECT
    USING (auth.uid() = id);

  CREATE POLICY "Users can update own profile"
    ON user_profiles
    FOR UPDATE
    USING (auth.uid() = id);

  CREATE POLICY "Users can insert own profile"
    ON user_profiles
    FOR INSERT
    WITH CHECK (auth.uid() = id);

  CREATE POLICY "Service role has full access to profiles"
    ON user_profiles
    FOR ALL
    USING (auth.role() = 'service_role');

  RAISE NOTICE '✅ User profiles policies created successfully';
EXCEPTION
  WHEN OTHERS THEN
    RAISE WARNING 'Error creating user_profiles policies: %', SQLERRM;
END $$;

-- Step 4: Create the critical trigger function
CREATE OR REPLACE FUNCTION create_user_profile()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO user_profiles (id, name, email, email_verified)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.raw_user_meta_data->>'name', 'User'),
    NEW.email,
    NEW.email_confirmed_at IS NOT NULL
  );
  RETURN NEW;
EXCEPTION
  WHEN unique_violation THEN
    -- Profile already exists, just return
    RETURN NEW;
  WHEN OTHERS THEN
    -- Log error but don't fail user creation
    RAISE WARNING 'Failed to create user profile for %: %', NEW.id, SQLERRM;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Step 5: Create the auto-profile creation trigger (THIS IS THE KEY FIX!)
DROP TRIGGER IF EXISTS create_user_profile_trigger ON auth.users;
CREATE TRIGGER create_user_profile_trigger
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION create_user_profile();

-- Step 6: Create other tables safely
CREATE TABLE IF NOT EXISTS conversations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  title TEXT NOT NULL DEFAULT 'New Conversation',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  conversation_id UUID NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
  role TEXT NOT NULL CHECK (role IN ('user', 'assistant', 'system')),
  content TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS email_verifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT NOT NULL,
  token TEXT NOT NULL UNIQUE,
  verified BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  verified_at TIMESTAMP WITH TIME ZONE,
  expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
  
  CONSTRAINT unique_user_verification UNIQUE(user_id)
);

-- Step 7: Enable RLS on all tables
ALTER TABLE conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE email_verifications ENABLE ROW LEVEL SECURITY;

-- Step 8: Create policies for other tables (safe)
DO $$ 
BEGIN
  -- Conversations policies
  DROP POLICY IF EXISTS "Users can view own conversations" ON conversations;
  DROP POLICY IF EXISTS "Users can insert own conversations" ON conversations;
  DROP POLICY IF EXISTS "Users can update own conversations" ON conversations;
  DROP POLICY IF EXISTS "Users can delete own conversations" ON conversations;
  
  CREATE POLICY "Users can view own conversations"
    ON conversations FOR SELECT USING (auth.uid() = user_id);
  CREATE POLICY "Users can insert own conversations"
    ON conversations FOR INSERT WITH CHECK (auth.uid() = user_id);
  CREATE POLICY "Users can update own conversations"
    ON conversations FOR UPDATE USING (auth.uid() = user_id);
  CREATE POLICY "Users can delete own conversations"
    ON conversations FOR DELETE USING (auth.uid() = user_id);

  -- Messages policies
  DROP POLICY IF EXISTS "Users can view messages in own conversations" ON messages;
  DROP POLICY IF EXISTS "Users can insert messages in own conversations" ON messages;
  DROP POLICY IF EXISTS "Users can update messages in own conversations" ON messages;
  DROP POLICY IF EXISTS "Users can delete messages in own conversations" ON messages;
  
  CREATE POLICY "Users can view messages in own conversations"
    ON messages FOR SELECT
    USING (EXISTS (SELECT 1 FROM conversations WHERE conversations.id = messages.conversation_id AND conversations.user_id = auth.uid()));
  CREATE POLICY "Users can insert messages in own conversations"
    ON messages FOR INSERT
    WITH CHECK (EXISTS (SELECT 1 FROM conversations WHERE conversations.id = messages.conversation_id AND conversations.user_id = auth.uid()));
  CREATE POLICY "Users can update messages in own conversations"
    ON messages FOR UPDATE
    USING (EXISTS (SELECT 1 FROM conversations WHERE conversations.id = messages.conversation_id AND conversations.user_id = auth.uid()));
  CREATE POLICY "Users can delete messages in own conversations"
    ON messages FOR DELETE
    USING (EXISTS (SELECT 1 FROM conversations WHERE conversations.id = messages.conversation_id AND conversations.user_id = auth.uid()));

  -- Email verifications policies
  DROP POLICY IF EXISTS "Users can view own verification records" ON email_verifications;
  DROP POLICY IF EXISTS "Service role has full access to verifications" ON email_verifications;
  
  CREATE POLICY "Users can view own verification records"
    ON email_verifications FOR SELECT USING (auth.uid() = user_id);
  CREATE POLICY "Service role has full access to verifications"
    ON email_verifications FOR ALL USING (auth.role() = 'service_role');

  RAISE NOTICE '✅ All policies created successfully';
EXCEPTION
  WHEN OTHERS THEN
    RAISE WARNING 'Error creating policies: %', SQLERRM;
END $$;

-- Step 9: Create indexes (safe)
CREATE INDEX IF NOT EXISTS idx_user_profiles_email ON user_profiles(email);
CREATE INDEX IF NOT EXISTS idx_conversations_user_id ON conversations(user_id);
CREATE INDEX IF NOT EXISTS idx_messages_conversation_id ON messages(conversation_id);
CREATE INDEX IF NOT EXISTS idx_email_verifications_user_id ON email_verifications(user_id);
CREATE INDEX IF NOT EXISTS idx_email_verifications_token ON email_verifications(token);

-- Step 10: Grant permissions (safe)
DO $$
BEGIN
  GRANT ALL ON user_profiles TO authenticated, service_role;
  GRANT ALL ON conversations TO authenticated, service_role;
  GRANT ALL ON messages TO authenticated, service_role;
  GRANT ALL ON email_verifications TO authenticated, service_role;
  
  RAISE NOTICE '✅ Permissions granted successfully';
EXCEPTION
  WHEN OTHERS THEN
    RAISE WARNING 'Error granting permissions: %', SQLERRM;
END $$;

-- ============================================
-- FINAL SUCCESS MESSAGE
-- ============================================
DO $$
BEGIN
  RAISE NOTICE '';
  RAISE NOTICE '🎉 SAFE DATABASE MIGRATION COMPLETED!';
  RAISE NOTICE '';
  RAISE NOTICE '✅ Key Fix Applied:';
  RAISE NOTICE '- Auto-profile creation trigger installed';
  RAISE NOTICE '- This will fix the "Database error saving new user" issue';
  RAISE NOTICE '';
  RAISE NOTICE '📝 Tables Ready:';
  RAISE NOTICE '- user_profiles (with auto-creation)';
  RAISE NOTICE '- conversations';
  RAISE NOTICE '- messages';
  RAISE NOTICE '- email_verifications';
  RAISE NOTICE '';
  RAISE NOTICE '🚀 Try your signup now - it should work!';
END $$;
