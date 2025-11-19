import { createClient } from '@supabase/supabase-js';

/**
 * API Endpoint: Get System Settings
 * GET /api/admin/get-system-settings
 * 
 * Returns current system settings (admin only)
 */
export default async function handler(req, res) {
  // CORS headers
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');

  if (req.method === 'OPTIONS') {
    return res.status(200).end();
  }

  if (req.method !== 'GET') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  try {
    // Get authorization header
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({ error: 'Unauthorized - No token provided' });
    }

    const token = authHeader.replace('Bearer ', '');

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

    // Get system settings
    const { data: settings, error: settingsError } = await supabase
      .from('system_settings')
      .select('*')
      .eq('id', '00000000-0000-0000-0000-000000000001')
      .single();

    if (settingsError) {
      console.error('Error fetching system settings:', settingsError);
      return res.status(500).json({ error: 'Failed to fetch system settings' });
    }

    // Don't send sensitive SMTP password to frontend
    const sanitizedSettings = {
      ...settings,
      smtp_password: settings.smtp_password ? '••••••••' : null
    };

    console.log('✅ System settings retrieved by admin:', user.email);

    return res.status(200).json({
      success: true,
      settings: sanitizedSettings
    });

  } catch (error) {
    console.error('Error in get-system-settings:', error);
    return res.status(500).json({ error: 'Internal server error', details: error.message });
  }
}
