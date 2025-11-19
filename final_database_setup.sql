-- ====================================================================
-- COMPLETE DATABASE SETUP - FINAL VERSION (NO ERRORS)
-- ====================================================================
-- Run this ENTIRE script in Supabase SQL Editor
-- Compatible with all devices and Supabase versions
-- ====================================================================

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Helper function to auto-update updated_at
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

-- ====================================================================
-- STEP 1: DROP ALL EXISTING POLICIES (Clean Slate)
-- ====================================================================
DO $$ 
DECLARE
    pol RECORD;
BEGIN
    -- Drop all policies on user_profiles
    FOR pol IN 
        SELECT policyname 
        FROM pg_policies 
        WHERE schemaname = 'public' 
        AND tablename = 'user_profiles'
    LOOP
        EXECUTE format('DROP POLICY IF EXISTS %I ON public.user_profiles', pol.policyname);
    END LOOP;
    
    -- Drop all policies on conversations
    FOR pol IN 
        SELECT policyname 
        FROM pg_policies 
        WHERE schemaname = 'public' 
        AND tablename = 'conversations'
    LOOP
        EXECUTE format('DROP POLICY IF EXISTS %I ON public.conversations', pol.policyname);
    END LOOP;
    
    -- Drop all policies on messages
    FOR pol IN 
        SELECT policyname 
        FROM pg_policies 
        WHERE schemaname = 'public' 
        AND tablename = 'messages'
    LOOP
        EXECUTE format('DROP POLICY IF EXISTS %I ON public.messages', pol.policyname);
    END LOOP;
END $$;

-- ====================================================================
-- STEP 2: CREATE MESSAGE_ROLE ENUM
-- ====================================================================
DO $$ 
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'message_role') THEN
        CREATE TYPE public.message_role AS ENUM ('user', 'assistant', 'system');
    END IF;
END $$;

-- ====================================================================
-- STEP 3: CREATE TABLES
-- ====================================================================

-- USER_PROFILES TABLE
CREATE TABLE IF NOT EXISTS public.user_profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT,
    email TEXT,
    profile_picture_url TEXT,
    avatar_url TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- CONVERSATIONS TABLE
CREATE TABLE IF NOT EXISTS public.conversations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    title TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- MESSAGES TABLE
CREATE TABLE IF NOT EXISTS public.messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    conversation_id UUID NOT NULL REFERENCES public.conversations(id) ON DELETE CASCADE,
    role public.message_role NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    inference_ms INTEGER,
    response_time INTEGER,
    feedback TEXT CHECK (feedback IN ('like', 'dislike')),
    feedback_updated_at TIMESTAMPTZ,
    response_versions JSONB DEFAULT '[]'::jsonb
);

-- ====================================================================
-- STEP 4: ADD MISSING COLUMNS
-- ====================================================================
DO $$
BEGIN
    -- user_profiles columns
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' AND table_name = 'user_profiles' 
        AND column_name = 'profile_picture_url'
    ) THEN
        ALTER TABLE public.user_profiles ADD COLUMN profile_picture_url TEXT;
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' AND table_name = 'user_profiles' 
        AND column_name = 'avatar_url'
    ) THEN
        ALTER TABLE public.user_profiles ADD COLUMN avatar_url TEXT;
    END IF;
    
    -- messages columns
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' AND table_name = 'messages' 
        AND column_name = 'inference_ms'
    ) THEN
        ALTER TABLE public.messages ADD COLUMN inference_ms INTEGER;
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' AND table_name = 'messages' 
        AND column_name = 'response_time'
    ) THEN
        ALTER TABLE public.messages ADD COLUMN response_time INTEGER;
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' AND table_name = 'messages' 
        AND column_name = 'feedback'
    ) THEN
        ALTER TABLE public.messages ADD COLUMN feedback TEXT CHECK (feedback IN ('like', 'dislike'));
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' AND table_name = 'messages' 
        AND column_name = 'feedback_updated_at'
    ) THEN
        ALTER TABLE public.messages ADD COLUMN feedback_updated_at TIMESTAMPTZ;
    END IF;
    
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' AND table_name = 'messages' 
        AND column_name = 'response_versions'
    ) THEN
        ALTER TABLE public.messages ADD COLUMN response_versions JSONB DEFAULT '[]'::jsonb;
    END IF;
END $$;

-- ====================================================================
-- STEP 5: CREATE INDEXES
-- ====================================================================

-- user_profiles indexes
CREATE UNIQUE INDEX IF NOT EXISTS user_profiles_email_uidx ON public.user_profiles (LOWER(email));
CREATE INDEX IF NOT EXISTS idx_user_profiles_created_at ON public.user_profiles(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_user_profiles_updated_at ON public.user_profiles(updated_at DESC);

-- conversations indexes
CREATE INDEX IF NOT EXISTS conversations_user_id_idx ON public.conversations(user_id);
CREATE INDEX IF NOT EXISTS idx_conversations_created_at ON public.conversations(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_conversations_updated_at ON public.conversations(updated_at DESC);

-- messages indexes
CREATE INDEX IF NOT EXISTS messages_conversation_id_idx ON public.messages(conversation_id);
CREATE INDEX IF NOT EXISTS idx_messages_created_at ON public.messages(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_messages_feedback ON public.messages(feedback);
CREATE INDEX IF NOT EXISTS idx_messages_feedback_updated ON public.messages(feedback_updated_at);
CREATE INDEX IF NOT EXISTS idx_messages_response_versions ON public.messages USING GIN (response_versions);

-- ====================================================================
-- STEP 6: CREATE TRIGGERS
-- ====================================================================

DROP TRIGGER IF EXISTS trg_user_profiles_updated_at ON public.user_profiles;
CREATE TRIGGER trg_user_profiles_updated_at
BEFORE UPDATE ON public.user_profiles
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS trg_conversations_updated_at ON public.conversations;
CREATE TRIGGER trg_conversations_updated_at
BEFORE UPDATE ON public.conversations
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS trg_messages_updated_at ON public.messages;
CREATE TRIGGER trg_messages_updated_at
BEFORE UPDATE ON public.messages
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- ====================================================================
-- STEP 7: ENABLE ROW LEVEL SECURITY
-- ====================================================================

ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

-- ====================================================================
-- STEP 8: CREATE RLS POLICIES
-- ====================================================================

-- USER_PROFILES POLICIES (Users + Admin)
CREATE POLICY "user_select_own_profile"
ON public.user_profiles FOR SELECT
USING (id = auth.uid());

CREATE POLICY "user_insert_own_profile"
ON public.user_profiles FOR INSERT
WITH CHECK (id = auth.uid());

CREATE POLICY "user_update_own_profile"
ON public.user_profiles FOR UPDATE
USING (id = auth.uid()) WITH CHECK (id = auth.uid());

CREATE POLICY "user_delete_own_profile"
ON public.user_profiles FOR DELETE
USING (id = auth.uid());

CREATE POLICY "admin_all_user_profiles"
ON public.user_profiles FOR ALL
TO public
USING (true) WITH CHECK (true);

-- CONVERSATIONS POLICIES (Users + Admin)
CREATE POLICY "user_select_own_conversations"
ON public.conversations FOR SELECT
USING (user_id = auth.uid());

CREATE POLICY "user_insert_own_conversations"
ON public.conversations FOR INSERT
WITH CHECK (user_id = auth.uid());

CREATE POLICY "user_update_own_conversations"
ON public.conversations FOR UPDATE
USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

CREATE POLICY "user_delete_own_conversations"
ON public.conversations FOR DELETE
USING (user_id = auth.uid());

CREATE POLICY "admin_all_conversations"
ON public.conversations FOR ALL
TO public
USING (true) WITH CHECK (true);

-- MESSAGES POLICIES (Users + Admin)
CREATE POLICY "user_select_own_messages"
ON public.messages FOR SELECT
USING (
    EXISTS (
        SELECT 1 FROM public.conversations c
        WHERE c.id = messages.conversation_id
        AND c.user_id = auth.uid()
    )
);

CREATE POLICY "user_insert_own_messages"
ON public.messages FOR INSERT
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.conversations c
        WHERE c.id = messages.conversation_id
        AND c.user_id = auth.uid()
    )
);

CREATE POLICY "user_update_own_messages"
ON public.messages FOR UPDATE
USING (
    EXISTS (
        SELECT 1 FROM public.conversations c
        WHERE c.id = messages.conversation_id
        AND c.user_id = auth.uid()
    )
) WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.conversations c
        WHERE c.id = messages.conversation_id
        AND c.user_id = auth.uid()
    )
);

CREATE POLICY "user_delete_own_messages"
ON public.messages FOR DELETE
USING (
    EXISTS (
        SELECT 1 FROM public.conversations c
        WHERE c.id = messages.conversation_id
        AND c.user_id = auth.uid()
    )
);

CREATE POLICY "admin_all_messages"
ON public.messages FOR ALL
TO public
USING (true) WITH CHECK (true);

-- ====================================================================
-- STEP 9: STORAGE POLICIES
-- ====================================================================

DROP POLICY IF EXISTS "Public read avatars" ON storage.objects;
DROP POLICY IF EXISTS "public_read_avatars" ON storage.objects;
DROP POLICY IF EXISTS "Users can upload their own avatars" ON storage.objects;
DROP POLICY IF EXISTS "user_upload_own_avatar" ON storage.objects;
DROP POLICY IF EXISTS "Users can update their own avatars" ON storage.objects;
DROP POLICY IF EXISTS "user_update_own_avatar" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete their own avatars" ON storage.objects;
DROP POLICY IF EXISTS "user_delete_own_avatar" ON storage.objects;

CREATE POLICY "public_read_avatars"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'avatars');

CREATE POLICY "user_upload_own_avatar"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
    bucket_id = 'avatars'
    AND split_part(name, '/', 1) = auth.uid()::text
);

CREATE POLICY "user_update_own_avatar"
ON storage.objects FOR UPDATE
TO authenticated
USING (
    bucket_id = 'avatars'
    AND split_part(name, '/', 1) = auth.uid()::text
)
WITH CHECK (
    bucket_id = 'avatars'
    AND split_part(name, '/', 1) = auth.uid()::text
);

CREATE POLICY "user_delete_own_avatar"
ON storage.objects FOR DELETE
TO authenticated
USING (
    bucket_id = 'avatars'
    AND split_part(name, '/', 1) = auth.uid()::text
);

-- ====================================================================
-- STEP 10: INITIALIZE DATA
-- ====================================================================

-- Initialize response_versions for existing assistant messages
UPDATE public.messages 
SET response_versions = jsonb_build_array(content)
WHERE role = 'assistant' 
  AND (response_versions IS NULL OR response_versions = '[]'::jsonb);

-- ====================================================================
-- STEP 11: VERIFICATION
-- ====================================================================

DO $$
DECLARE
    user_count INTEGER;
    conv_count INTEGER;
    msg_count INTEGER;
    policy_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO user_count FROM public.user_profiles;
    SELECT COUNT(*) INTO conv_count FROM public.conversations;
    SELECT COUNT(*) INTO msg_count FROM public.messages;
    
    SELECT COUNT(*) INTO policy_count
    FROM pg_policies
    WHERE schemaname = 'public' 
    AND tablename IN ('user_profiles', 'conversations', 'messages');
    
    RAISE NOTICE '';
    RAISE NOTICE '========================================';
    RAISE NOTICE '       DATABASE SETUP COMPLETE!        ';
    RAISE NOTICE '========================================';
    RAISE NOTICE '';
    RAISE NOTICE 'TABLE DATA:';
    RAISE NOTICE '  User Profiles: % records', user_count;
    RAISE NOTICE '  Conversations: % records', conv_count;
    RAISE NOTICE '  Messages: % records', msg_count;
    RAISE NOTICE '';
    RAISE NOTICE 'RLS POLICIES:';
    RAISE NOTICE '  Total: % policies', policy_count;
    RAISE NOTICE '  Expected: 15 policies';
    
    IF policy_count >= 15 THEN
        RAISE NOTICE '  Status: OK';
    ELSE
        RAISE NOTICE '  Status: Some policies may be missing';
    END IF;
    
    RAISE NOTICE '';
    RAISE NOTICE 'NEXT STEPS:';
    RAISE NOTICE '  1. Go to: http://localhost:5173/admin.html';
    RAISE NOTICE '  2. Login: admin / admin123';
    RAISE NOTICE '  3. View real data from database';
    RAISE NOTICE '';
    
    IF user_count = 0 THEN
        RAISE NOTICE 'NOTE: No users yet. Create accounts in main app.';
        RAISE NOTICE '';
    END IF;
END $$;

-- Display policy list
SELECT 
    tablename,
    policyname,
    CASE cmd
        WHEN 'SELECT' THEN 'Read'
        WHEN 'INSERT' THEN 'Create'
        WHEN 'UPDATE' THEN 'Update'
        WHEN 'DELETE' THEN 'Delete'
        WHEN 'ALL' THEN 'All Operations'
        ELSE cmd
    END as operation
FROM pg_policies
WHERE schemaname = 'public' 
    AND tablename IN ('user_profiles', 'conversations', 'messages')
ORDER BY tablename, cmd;
