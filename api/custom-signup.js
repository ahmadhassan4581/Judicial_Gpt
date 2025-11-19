import { createClient } from '@supabase/supabase-js';
import crypto from 'crypto';
import emailService from './utils/emailService.js';

/**
 * API Endpoint: Custom Signup with SMTP Verification
 * POST /api/custom-signup
 *
 * Request body:
 * {
 *   "name": "User Name",
 *   "email": "user@example.com",
 *   "password": "super-secure"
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
    const { name, email, password } = req.body || {};

    if (!name || !email || !password) {
      return res.status(400).json({ error: 'Missing required fields' });
    }

    if (password.length < 6) {
      return res.status(400).json({ error: 'Password must be at least 6 characters long' });
    }

    const supabase = createClient(
      process.env.SUPABASE_URL || process.env.VITE_SUPABASE_URL,
      process.env.SUPABASE_SERVICE_ROLE_KEY || process.env.SUPABASE_ANON_KEY
    );

    // 1. Create the auth user without triggering Supabase emails
    const { data, error } = await supabase.auth.admin.createUser({
      email: email.trim().toLowerCase(),
      password,
      email_confirm: false,
      user_metadata: {
        full_name: name.trim(),
        name: name.trim()
      }
    });

    if (error) {
      const message = error.message || 'Failed to create user';

      if (message.toLowerCase().includes('already registered') || message.toLowerCase().includes('duplicate')) {
        return res.status(409).json({ error: 'This email is already registered. Please sign in instead.' });
      }

      return res.status(error.status || 400).json({ error: message });
    }

    const userId = data.user.id;

    // 2. Ensure user profile exists (triggers might fail in dev environments)
    const { error: profileError } = await supabase
      .from('user_profiles')
      .upsert({
        id: userId,
        name: name.trim(),
        email: email.trim().toLowerCase(),
        email_verified: false,
        role: 'user',
        status: 'active',
        updated_at: new Date().toISOString()
      }, {
        onConflict: 'id'
      });

    if (profileError) {
      console.warn('⚠️ Failed to upsert user profile during signup:', profileError.message);
    }

    // 3. Create verification token record
    const verificationToken = crypto.randomBytes(32).toString('hex');
    const expiresAt = new Date();
    expiresAt.setHours(expiresAt.getHours() + (parseInt(process.env.EMAIL_VERIFICATION_EXPIRY_HOURS, 10) || 24));

    const { error: tokenError } = await supabase
      .from('email_verifications')
      .upsert({
        user_id: userId,
        email: email.trim().toLowerCase(),
        token: verificationToken,
        expires_at: expiresAt.toISOString(),
        verified: false,
        created_at: new Date().toISOString()
      }, {
        onConflict: 'user_id'
      });

    if (tokenError) {
      console.error('❌ Failed to create verification token:', tokenError);
      return res.status(500).json({ error: 'Failed to create verification token' });
    }

    // 4. Send verification email via SMTP
    const baseUrl = req.headers.origin || req.headers.referer || 'http://localhost:5173';
    const emailResult = await emailService.sendVerificationEmail(
      email.trim().toLowerCase(),
      name.trim(),
      verificationToken,
      baseUrl
    );

    if (!emailResult.success) {
      console.error('❌ Failed to send verification email:', emailResult.error);
      return res.status(500).json({
        error: 'Account created but failed to send verification email',
        details: emailResult.error
      });
    }

    console.log('✅ Custom signup completed for', email);

    return res.status(200).json({
      success: true,
      message: 'Account created. Verification email sent via secure SMTP.',
      userId,
      expiresAt: expiresAt.toISOString()
    });
  } catch (error) {
    console.error('❌ Error in custom-signup:', error);
    return res.status(500).json({ error: 'Internal server error', details: error.message });
  }
}
