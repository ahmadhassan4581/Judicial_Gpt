import { createClient } from '@supabase/supabase-js';
import crypto from 'crypto';
import emailService from './utils/emailService.js';

/**
 * API Endpoint: Send Email Verification
 * POST /api/send-verification-email
 * 
 * Request Body:
 * {
 *   "userId": "user-id",
 *   "email": "user@example.com",
 *   "name": "User Name"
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
    const { userId, email, name } = req.body;

    if (!userId || !email) {
      return res.status(400).json({ error: 'Missing required fields: userId and email' });
    }

    // Check if email verification is enabled
    if (process.env.EMAIL_VERIFICATION_ENABLED !== 'true') {
      console.log('Email verification is disabled');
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

    // Generate verification token
    const verificationToken = crypto.randomBytes(32).toString('hex');
    const expiresAt = new Date();
    expiresAt.setHours(expiresAt.getHours() + (parseInt(process.env.EMAIL_VERIFICATION_EXPIRY_HOURS) || 24));

    // Store verification token in database
    const { error: dbError } = await supabase
      .from('email_verifications')
      .upsert({
        user_id: userId,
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
      name || 'User',
      verificationToken,
      baseUrl
    );

    if (!result.success) {
      return res.status(500).json({ error: 'Failed to send verification email', details: result.error });
    }

    console.log('✅ Verification email sent successfully to:', email);

    return res.status(200).json({
      success: true,
      message: 'Verification email sent successfully',
      expiresAt: expiresAt.toISOString()
    });

  } catch (error) {
    console.error('Error in send-verification-email:', error);
    return res.status(500).json({ error: 'Internal server error', details: error.message });
  }
}
