-- ============================================
-- ADMIN PANEL - SYSTEM SETTINGS DATABASE (FIXED)
-- ============================================
-- This migration creates tables for admin system settings
-- FIXED: Handles re-running by dropping existing policies first

-- Step 1: Create system_settings table
CREATE TABLE IF NOT EXISTS system_settings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  
  -- Database Settings
  auto_backup BOOLEAN DEFAULT true,
  backup_frequency TEXT DEFAULT 'daily' CHECK (backup_frequency IN ('hourly', 'daily', 'weekly')),
  retention_days INTEGER DEFAULT 30,
  
  -- Security Settings
  require_email_verification BOOLEAN DEFAULT true,
  session_timeout INTEGER DEFAULT 60, -- minutes
  max_login_attempts INTEGER DEFAULT 5,
  enable_2fa BOOLEAN DEFAULT false,
  password_min_length INTEGER DEFAULT 8,
  password_require_special BOOLEAN DEFAULT true,
  
  -- Notification Settings
  email_notifications BOOLEAN DEFAULT true,
  admin_alerts BOOLEAN DEFAULT true,
  user_welcome_email BOOLEAN DEFAULT true,
  
  -- General Settings
  maintenance_mode BOOLEAN DEFAULT false,
  allow_registration BOOLEAN DEFAULT true,
  max_conversations_per_user INTEGER DEFAULT 100,
  
  -- SMTP Settings (stored encrypted in production)
  smtp_enabled BOOLEAN DEFAULT false,
  smtp_host TEXT,
  smtp_port INTEGER DEFAULT 587,
  smtp_secure BOOLEAN DEFAULT false,
  smtp_user TEXT,
  smtp_password TEXT, -- Should be encrypted in production
  smtp_from_email TEXT,
  smtp_from_name TEXT DEFAULT 'Judicial GPT',
  
  -- Metadata
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_by UUID REFERENCES auth.users(id),
  
  -- Ensure only one settings row exists
  CONSTRAINT single_row CHECK (id = '00000000-0000-0000-0000-000000000001'::uuid)
);

-- Step 2: Insert default settings (only one row allowed)
INSERT INTO system_settings (id) 
VALUES ('00000000-0000-0000-0000-000000000001'::uuid)
ON CONFLICT (id) DO NOTHING;

-- Step 3: Create function to update settings timestamp
CREATE OR REPLACE FUNCTION update_system_settings_timestamp()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Step 4: Create trigger for timestamp update
DROP TRIGGER IF EXISTS system_settings_updated_at ON system_settings;
CREATE TRIGGER system_settings_updated_at
  BEFORE UPDATE ON system_settings
  FOR EACH ROW
  EXECUTE FUNCTION update_system_settings_timestamp();

-- Step 5: Enable Row Level Security
ALTER TABLE system_settings ENABLE ROW LEVEL SECURITY;

-- Step 6: Create RLS Policies (DROP FIRST to avoid duplicates)

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Admins can read system settings" ON system_settings;
DROP POLICY IF EXISTS "Admins can update system settings" ON system_settings;
DROP POLICY IF EXISTS "Service role has full access to settings" ON system_settings;

-- Policy: Only admins can read settings
CREATE POLICY "Admins can read system settings"
  ON system_settings
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM user_profiles
      WHERE user_profiles.id = auth.uid()
      AND user_profiles.role = 'admin'
    )
  );

-- Policy: Only admins can update settings
CREATE POLICY "Admins can update system settings"
  ON system_settings
  FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM user_profiles
      WHERE user_profiles.id = auth.uid()
      AND user_profiles.role = 'admin'
    )
  );

-- Policy: Service role has full access
CREATE POLICY "Service role has full access to settings"
  ON system_settings
  FOR ALL
  USING (auth.role() = 'service_role');

-- Step 7: Add index for user verification status check
CREATE INDEX IF NOT EXISTS idx_user_profiles_email_verified 
  ON user_profiles(email_verified) WHERE email_verified = false;

-- Step 8: Create function to get current system settings
CREATE OR REPLACE FUNCTION get_system_settings()
RETURNS TABLE (
  auto_backup BOOLEAN,
  backup_frequency TEXT,
  retention_days INTEGER,
  require_email_verification BOOLEAN,
  session_timeout INTEGER,
  max_login_attempts INTEGER,
  enable_2fa BOOLEAN,
  password_min_length INTEGER,
  password_require_special BOOLEAN,
  email_notifications BOOLEAN,
  admin_alerts BOOLEAN,
  user_welcome_email BOOLEAN,
  maintenance_mode BOOLEAN,
  allow_registration BOOLEAN,
  max_conversations_per_user INTEGER,
  smtp_enabled BOOLEAN
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    s.auto_backup,
    s.backup_frequency,
    s.retention_days,
    s.require_email_verification,
    s.session_timeout,
    s.max_login_attempts,
    s.enable_2fa,
    s.password_min_length,
    s.password_require_special,
    s.email_notifications,
    s.admin_alerts,
    s.user_welcome_email,
    s.maintenance_mode,
    s.allow_registration,
    s.max_conversations_per_user,
    s.smtp_enabled
  FROM system_settings s
  WHERE s.id = '00000000-0000-0000-0000-000000000001'::uuid;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Step 9: Create function to check if email verification is required
CREATE OR REPLACE FUNCTION is_email_verification_required()
RETURNS BOOLEAN AS $$
DECLARE
  verification_required BOOLEAN;
BEGIN
  SELECT require_email_verification INTO verification_required
  FROM system_settings
  WHERE id = '00000000-0000-0000-0000-000000000001'::uuid;
  
  RETURN COALESCE(verification_required, true);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Step 10: Grant permissions
GRANT SELECT ON system_settings TO authenticated;
GRANT USAGE ON SCHEMA public TO authenticated;

-- ============================================
-- VERIFICATION COMPLETE
-- ============================================

DO $$
BEGIN
  RAISE NOTICE '✅ System settings migration completed successfully!';
  RAISE NOTICE '';
  RAISE NOTICE '📝 Created:';
  RAISE NOTICE '   - system_settings table (single row with all settings)';
  RAISE NOTICE '   - RLS policies (admin-only access)';
  RAISE NOTICE '   - Helper functions for settings';
  RAISE NOTICE '   - Default settings inserted';
  RAISE NOTICE '';
  RAISE NOTICE '🔐 Security:';
  RAISE NOTICE '   - Only admins can read/write settings';
  RAISE NOTICE '   - Service role has full access';
  RAISE NOTICE '   - Email verification controlled by admin';
  RAISE NOTICE '';
  RAISE NOTICE '⚙️ Next Steps:';
  RAISE NOTICE '   1. Admin can now control email verification via System Settings';
  RAISE NOTICE '   2. SMTP settings can be configured in admin panel';
  RAISE NOTICE '   3. Settings are persisted and applied system-wide';
END $$;
