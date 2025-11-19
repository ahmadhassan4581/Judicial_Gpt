-- ====================================================================
-- ADD SAMPLE CONVERSATIONS FOR TESTING
-- ====================================================================
-- Creates sample conversations and messages for testing the admin panel
-- ====================================================================

-- Get existing user IDs
DO $$
DECLARE
    user1_id UUID;
    user2_id UUID;
    conv1_id UUID;
    conv2_id UUID;
    conv3_id UUID;
BEGIN
    -- Get first user
    SELECT id INTO user1_id FROM public.user_profiles LIMIT 1;
    
    -- Get second user (if exists)
    SELECT id INTO user2_id FROM public.user_profiles OFFSET 1 LIMIT 1;
    
    -- If no second user, use first user for all conversations
    IF user2_id IS NULL THEN
        user2_id := user1_id;
    END IF;

    -- Check if user exists
    IF user1_id IS NOT NULL THEN
        -- Create sample conversations
        INSERT INTO public.conversations (user_id, title, created_at, updated_at)
        VALUES 
            (user1_id, 'Legal Case Discussion', NOW() - INTERVAL '5 days', NOW() - INTERVAL '2 days'),
            (user1_id, 'Contract Review Help', NOW() - INTERVAL '3 days', NOW() - INTERVAL '1 day'),
            (user2_id, 'Property Law Question', NOW() - INTERVAL '2 days', NOW() - INTERVAL '1 hour'),
            (user2_id, 'Court Procedure Inquiry', NOW() - INTERVAL '1 day', NOW() - INTERVAL '30 minutes'),
            (user1_id, 'Employment Law Advice', NOW() - INTERVAL '6 hours', NOW() - INTERVAL '10 minutes')
        RETURNING id INTO conv1_id;

        -- Get the IDs of the conversations we just created
        SELECT id INTO conv1_id FROM public.conversations WHERE title = 'Legal Case Discussion' LIMIT 1;
        SELECT id INTO conv2_id FROM public.conversations WHERE title = 'Contract Review Help' LIMIT 1;
        SELECT id INTO conv3_id FROM public.conversations WHERE title = 'Property Law Question' LIMIT 1;

        -- Add messages to first conversation
        IF conv1_id IS NOT NULL THEN
            INSERT INTO public.messages (conversation_id, role, content, created_at)
            VALUES 
                (conv1_id, 'user', 'Can you help me understand property rights?', NOW() - INTERVAL '5 days'),
                (conv1_id, 'assistant', 'Of course! Property rights include ownership, possession, and use rights. What specific aspect would you like to know about?', NOW() - INTERVAL '5 days'),
                (conv1_id, 'user', 'How does inheritance affect property rights?', NOW() - INTERVAL '4 days'),
                (conv1_id, 'assistant', 'Inheritance transfers property rights to legal heirs according to succession laws. The process varies by jurisdiction.', NOW() - INTERVAL '4 days');
        END IF;

        -- Add messages to second conversation
        IF conv2_id IS NOT NULL THEN
            INSERT INTO public.messages (conversation_id, role, content, created_at)
            VALUES 
                (conv2_id, 'user', 'I need help reviewing a contract', NOW() - INTERVAL '3 days'),
                (conv2_id, 'assistant', 'I can help with that. Please share the key terms you need clarification on.', NOW() - INTERVAL '3 days'),
                (conv2_id, 'user', 'The termination clause seems unclear', NOW() - INTERVAL '2 days'),
                (conv2_id, 'assistant', 'Termination clauses should clearly specify notice periods and conditions. Let me explain...', NOW() - INTERVAL '2 days');
        END IF;

        -- Add messages to third conversation
        IF conv3_id IS NOT NULL THEN
            INSERT INTO public.messages (conversation_id, role, content, created_at)
            VALUES 
                (conv3_id, 'user', 'What are the requirements for property transfer?', NOW() - INTERVAL '2 days'),
                (conv3_id, 'assistant', 'Property transfer requires: 1) Sale deed, 2) Payment of stamp duty, 3) Registration, 4) Transfer of possession.', NOW() - INTERVAL '2 days');
        END IF;

        RAISE NOTICE '';
        RAISE NOTICE '========================================';
        RAISE NOTICE '   SAMPLE DATA CREATED!               ';
        RAISE NOTICE '========================================';
        RAISE NOTICE '';
        RAISE NOTICE 'Created:';
        RAISE NOTICE '  ✅ 5 sample conversations';
        RAISE NOTICE '  ✅ 10+ sample messages';
        RAISE NOTICE '';
        RAISE NOTICE 'You can now test:';
        RAISE NOTICE '  • View conversations in admin panel';
        RAISE NOTICE '  • Search conversations';
        RAISE NOTICE '  • View conversation messages';
        RAISE NOTICE '  • Delete conversations';
        RAISE NOTICE '';
    ELSE
        RAISE NOTICE '❌ No users found! Please create users first.';
    END IF;
END $$;

-- Show the created conversations
SELECT 
    c.id,
    c.title,
    u.name as user_name,
    u.email as user_email,
    c.created_at,
    (SELECT COUNT(*) FROM public.messages m WHERE m.conversation_id = c.id) as message_count
FROM public.conversations c
LEFT JOIN public.user_profiles u ON c.user_id = u.id
ORDER BY c.created_at DESC;
