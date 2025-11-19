-- ============================================
-- EMAIL VERIFICATION SYSTEM - DATABASE MIGRATION
-- ============================================
-- This migration adds email verification functionality
-- Run this SQL in your Supabase SQL Editor

-- Step 1: Add email_verified column to user_profiles (if it doesn't exist)
DO $$ 
BEGIN
  IF NOT EXISTS (
    SELECT 1 
    FROM information_schema.columns 
    WHERE table_name = 'user_profiles' 
    AND column_name = 'email_verified'
  ) THEN
    ALTER TABLE user_profiles 
    ADD COLUMN email_verified BOOLEAN DEFAULT false;
    
    RAISE NOTICE 'Added email_verified column to user_profiles';
  ELSE
    RAISE NOTICE 'email_verified column already exists in user_profiles';
  END IF;
END $$;

-- Step 2: Create email_verifications table
CREATE TABLE IF NOT EXISTS email_verifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT NOT NULL,
  token TEXT NOT NULL UNIQUE,
  verified BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  verified_at TIMESTAMP WITH TIME ZONE,
  expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
  
  -- Indexes for performance
  CONSTRAINT unique_user_verification UNIQUE(user_id)
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_email_verifications_user_id ON email_verifications(user_id);
CREATE INDEX IF NOT EXISTS idx_email_verifications_token ON email_verifications(token);
CREATE INDEX IF NOT EXISTS idx_email_verifications_email ON email_verifications(email);
CREATE INDEX IF NOT EXISTS idx_email_verifications_verified ON email_verifications(verified);

-- Step 3: Enable Row Level Security
ALTER TABLE email_verifications ENABLE ROW LEVEL SECURITY;

-- Step 4: Create RLS Policies

-- Policy: Users can view their own verification records
CREATE POLICY "Users can view own verification records"
  ON email_verifications
  FOR SELECT
  USING (auth.uid() = user_id);

-- Policy: Service role can do everything (for API endpoints)
CREATE POLICY "Service role has full access"
  ON email_verifications
  FOR ALL
  USING (auth.role() = 'service_role');

-- Policy: Authenticated users can insert their own verification records
CREATE POLICY "Users can insert own verification records"
  ON email_verifications
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Policy: Users can update their own verification records
CREATE POLICY "Users can update own verification records"
  ON email_verifications
  FOR UPDATE
  USING (auth.uid() = user_id);

-- Step 5: Create function to clean up expired verifications
CREATE OR REPLACE FUNCTION cleanup_expired_verifications()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  DELETE FROM email_verifications
  WHERE expires_at < NOW()
    AND verified = false;
  
  RAISE NOTICE 'Cleaned up expired verification tokens';
END;
$$;

-- Step 6: Create automatic trigger to clean up old tokens (optional)
-- This function runs daily via pg_cron (requires pg_cron extension)
-- If you don't have pg_cron, you can manually run cleanup_expired_verifications() periodically

COMMENT ON TABLE email_verifications IS 'Stores email verification tokens and status';
COMMENT ON COLUMN email_verifications.user_id IS 'Reference to auth.users';
COMMENT ON COLUMN email_verifications.token IS 'Unique verification token';
COMMENT ON COLUMN email_verifications.verified IS 'Whether the email has been verified';
COMMENT ON COLUMN email_verifications.expires_at IS 'When the verification token expires';

-- Step 7: Grant permissions (if needed)
-- Adjust based on your Supabase configuration

-- Grant access to authenticated users
GRANT SELECT, INSERT, UPDATE ON email_verifications TO authenticated;
-- No sequence needed - using UUID with gen_random_uuid()

-- Grant full access to service role
GRANT ALL ON email_verifications TO service_role;

-- ============================================
-- VERIFICATION COMPLETE
-- ============================================

DO $$
BEGIN
  RAISE NOTICE '✅ Email verification system migration completed successfully!';
  RAISE NOTICE '';
  RAISE NOTICE '📝 Next Steps:';
  RAISE NOTICE '1. Add SMTP credentials to your .env.local file';
  RAISE NOTICE '2. Install nodemailer: npm install nodemailer';
  RAISE NOTICE '3. Update your signup flow to send verification emails';
  RAISE NOTICE '4. Test the verification flow';
  RAISE NOTICE '';
  RAISE NOTICE '🗑️  To clean up expired tokens, run: SELECT cleanup_expired_verifications();';
END $$;
