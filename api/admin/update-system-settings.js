import { createClient } from '@supabase/supabase-js';

/**
 * API Endpoint: Update System Settings
 * POST /api/admin/update-system-settings
 * 
 * Updates system settings (admin only)
 * 
 * Request Body:
 * {
 *   "settings": { ... settings object ... }
 * }
 */
export default async function handler(req, res) {
  // CORS headers
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');

  if (req.method === 'OPTIONS') {
    return res.status(200).end();
  }

  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  try {
    // Get authorization header
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({ error: 'Unauthorized - No token provided' });
    }

    const token = authHeader.replace('Bearer ', '');
    const { settings } = req.body;

    if (!settings || typeof settings !== 'object') {
      return res.status(400).json({ error: 'Invalid settings data' });
    }

    // Initialize Supabase client with user token
    const supabase = createClient(
      process.env.SUPABASE_URL || process.env.VITE_SUPABASE_URL,
      process.env.SUPABASE_ANON_KEY || process.env.VITE_SUPABASE_ANON_KEY,
      {
        global: {
          headers: {
            Authorization: `Bearer ${token}`
          }
        }
      }
    );

    // Verify user is admin
    const { data: { user }, error: userError } = await supabase.auth.getUser();
    if (userError || !user) {
      return res.status(401).json({ error: 'Unauthorized - Invalid token' });
    }

    // Check if user is admin
    const { data: profile, error: profileError } = await supabase
      .from('user_profiles')
      .select('role')
      .eq('id', user.id)
      .single();

    if (profileError || !profile || profile.role !== 'admin') {
      return res.status(403).json({ error: 'Forbidden - Admin access required' });
    }

    // Prepare update data (only include allowed fields)
    const allowedFields = [
      'auto_backup',
      'backup_frequency',
      'retention_days',
      'require_email_verification',
      'session_timeout',
      'max_login_attempts',
      'enable_2fa',
      'password_min_length',
      'password_require_special',
      'email_notifications',
      'admin_alerts',
      'user_welcome_email',
      'maintenance_mode',
      'allow_registration',
      'max_conversations_per_user',
      'smtp_enabled',
      'smtp_host',
      'smtp_port',
      'smtp_secure',
      'smtp_user',
      'smtp_password',
      'smtp_from_email',
      'smtp_from_name'
    ];

    const updateData = {};
    for (const field of allowedFields) {
      if (settings[field] !== undefined) {
        // Don't update password if it's the masked value
        if (field === 'smtp_password' && settings[field] === '••••••••') {
          continue;
        }
        updateData[field] = settings[field];
      }
    }

    // Add updated_by
    updateData.updated_by = user.id;

    // Update system settings
    const { data, error: updateError } = await supabase
      .from('system_settings')
      .update(updateData)
      .eq('id', '00000000-0000-0000-0000-000000000001')
      .select()
      .single();

    if (updateError) {
      console.error('Error updating system settings:', updateError);
      return res.status(500).json({ error: 'Failed to update system settings' });
    }

    // If email verification setting changed, log it
    if ('require_email_verification' in updateData) {
      console.log(
        `🔐 Email verification ${updateData.require_email_verification ? 'ENABLED' : 'DISABLED'} by ${user.email}`
      );
    }

    // If SMTP settings changed, validate them
    if (settings.smtp_enabled && (settings.smtp_host || settings.smtp_user)) {
      console.log('📧 SMTP settings updated by admin:', user.email);
    }

    // Sanitize response
    const sanitizedData = {
      ...data,
      smtp_password: data.smtp_password ? '••••••••' : null
    };

    console.log('✅ System settings updated by admin:', user.email);

    return res.status(200).json({
      success: true,
      message: 'Settings updated successfully',
      settings: sanitizedData
    });

  } catch (error) {
    console.error('Error in update-system-settings:', error);
    return res.status(500).json({ error: 'Internal server error', details: error.message });
  }
}
