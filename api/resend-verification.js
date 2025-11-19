import { createClient } from '@supabase/supabase-js';
import crypto from 'crypto';
import emailService from './utils/emailService.js';

/**
 * API Endpoint: Resend Email Verification
 * POST /api/resend-verification
 * 
 * Request Body:
 * {
 *   "email": "user@example.com"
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
    const { email } = req.body;

    if (!email) {
      return res.status(400).json({ error: 'Missing required field: email' });
    }

    // Check if email verification is enabled
    if (process.env.EMAIL_VERIFICATION_ENABLED !== 'true') {
      return res.status(200).json({ 
        success: true, 
        message: 'Email verification is disabled',
        skipVerification: true
      });
    }

    // Initialize Supabase client
    const supabase = createClient(
      process.env.SUPABASE_URL || process.env.VITE_SUPABASE_URL,
      process.env.SUPABASE_SERVICE_ROLE_KEY || process.env.SUPABASE_ANON_KEY
    );

    // Find user by email
    const { data: userProfile, error: userError } = await supabase
      .from('user_profiles')
      .select('id, name, email, email_verified')
      .eq('email', email)
      .single();

    if (userError || !userProfile) {
      // Don't reveal if email exists for security
      return res.status(200).json({
        success: true,
        message: 'If an account with that email exists, a verification email has been sent'
      });
    }

    // Check if already verified
    if (userProfile.email_verified) {
      return res.status(200).json({
        success: true,
        message: 'Email is already verified',
        alreadyVerified: true
      });
    }

    // Check existing verification record
    const { data: existingVerification } = await supabase
      .from('email_verifications')
      .select('created_at')
      .eq('user_id', userProfile.id)
      .eq('verified', false)
      .order('created_at', { ascending: false })
      .limit(1)
      .single();

    // Rate limiting: Don't allow resending within 1 minute
    if (existingVerification) {
      const lastSent = new Date(existingVerification.created_at);
      const now = new Date();
      const diffMinutes = (now - lastSent) / 1000 / 60;
      
      if (diffMinutes < 1) {
        return res.status(429).json({
          error: 'Please wait before requesting another verification email',
          retryAfter: Math.ceil(60 - (diffMinutes * 60))
        });
      }
    }

    // Generate new verification token
    const verificationToken = crypto.randomBytes(32).toString('hex');
    const expiresAt = new Date();
    expiresAt.setHours(expiresAt.getHours() + (parseInt(process.env.EMAIL_VERIFICATION_EXPIRY_HOURS) || 24));

    // Store or update verification token
    const { error: dbError } = await supabase
      .from('email_verifications')
      .upsert({
        user_id: userProfile.id,
        email: email,
        token: verificationToken,
        expires_at: expiresAt.toISOString(),
        verified: false,
        created_at: new Date().toISOString()
      }, {
        onConflict: 'user_id'
      });

    if (dbError) {
      console.error('Database error:', dbError);
      return res.status(500).json({ error: 'Failed to create verification record' });
    }

    // Send verification email
    const baseUrl = req.headers.origin || req.headers.referer || 'http://localhost:5173';
    const result = await emailService.sendVerificationEmail(
      email,
      userProfile.name || 'User',
      verificationToken,
      baseUrl
    );

    if (!result.success) {
      return res.status(500).json({ error: 'Failed to send verification email', details: result.error });
    }

    console.log('✅ Verification email resent successfully to:', email);

    return res.status(200).json({
      success: true,
      message: 'Verification email sent successfully',
      expiresAt: expiresAt.toISOString()
    });

  } catch (error) {
    console.error('Error in resend-verification:', error);
    return res.status(500).json({ error: 'Internal server error', details: error.message });
  }
}
