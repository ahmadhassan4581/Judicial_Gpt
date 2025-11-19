-- ====================================================================
-- FIX CONVERSATION PERMISSIONS FOR ADMIN
-- ====================================================================
-- Allow admin panel to read conversations and messages
-- ====================================================================

-- Enable RLS if not already enabled
ALTER TABLE public.conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "allow_all_for_dev" ON public.conversations;
DROP POLICY IF EXISTS "allow_all_messages_for_dev" ON public.messages;

-- Create permissive policies for development (admin can see everything)
CREATE POLICY "allow_all_for_dev"
ON public.conversations
FOR ALL
TO public
USING (true)
WITH CHECK (true);

CREATE POLICY "allow_all_messages_for_dev"
ON public.messages
FOR ALL
TO public
USING (true)
WITH CHECK (true);

-- ====================================================================
-- VERIFICATION
-- ====================================================================

-- Check if conversations exist
SELECT COUNT(*) as total_conversations FROM public.conversations;

-- Check if messages exist
SELECT COUNT(*) as total_messages FROM public.messages;

-- Show sample conversations with user info
SELECT 
    c.id,
    c.title,
    u.name as user_name,
    u.email as user_email,
    c.created_at,
    c.updated_at,
    (SELECT COUNT(*) FROM public.messages m WHERE m.conversation_id = c.id) as message_count
FROM public.conversations c
LEFT JOIN public.user_profiles u ON c.user_id = u.id
ORDER BY c.updated_at DESC
LIMIT 10;

-- ====================================================================
-- SUCCESS MESSAGE
-- ====================================================================

DO $$
BEGIN
    RAISE NOTICE '';
    RAISE NOTICE '========================================';
    RAISE NOTICE '   CONVERSATION PERMISSIONS FIXED!    ';
    RAISE NOTICE '========================================';
    RAISE NOTICE '';
    RAISE NOTICE 'Admin panel can now:';
    RAISE NOTICE '  ✅ View all conversations';
    RAISE NOTICE '  ✅ Search conversations';
    RAISE NOTICE '  ✅ View all messages';
    RAISE NOTICE '  ✅ Delete conversations';
    RAISE NOTICE '';
END $$;
