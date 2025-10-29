-- ===========================
-- DATABASE UPDATE FOR RESPONSE VERSIONS FEATURE
-- ===========================
-- This update adds support for storing multiple response versions
-- when users edit or regenerate assistant responses.
--
-- INSTRUCTIONS:
-- 1. Run this SQL in your Supabase SQL Editor
-- 2. This will add the response_versions column to messages table
-- 3. Existing messages will be migrated automatically
-- ===========================

-- Add response_versions column to messages table
-- This column stores all versions of responses (for edit and regenerate history)
ALTER TABLE public.messages 
ADD COLUMN IF NOT EXISTS response_versions JSONB DEFAULT '[]'::jsonb;

-- Create GIN index for better performance on JSONB queries
CREATE INDEX IF NOT EXISTS idx_messages_response_versions 
ON public.messages USING GIN (response_versions);

-- Migrate existing messages: set their current content as the first version
-- This ensures backward compatibility with existing data
UPDATE public.messages 
SET response_versions = jsonb_build_array(content)
WHERE role = 'assistant' 
  AND (response_versions IS NULL OR response_versions = '[]'::jsonb);

-- Verify the update
-- Uncomment the line below to check the migration
-- SELECT id, content, response_versions FROM public.messages WHERE role = 'assistant' LIMIT 5;
