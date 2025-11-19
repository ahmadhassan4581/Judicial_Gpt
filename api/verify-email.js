import { createClient } from '@supabase/supabase-js';
import emailService from './utils/emailService.js';

/**
 * API Endpoint: Verify Email
 * POST /api/verify-email
 * 
 * Request Body:
 * {
 *   "token": "verification-token"
 * }
 */
export default async function handler(req, res) {
  // CORS headers
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'POST, GET, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');

  if (req.method === 'OPTIONS') {
    return res.status(200).end();
  }

  if (!['POST', 'GET'].includes(req.method)) {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  try {
    const token = req.method === 'POST'
      ? req.body?.token
      : req.query?.token;

    if (!token) {
      const errorResponse = { error: 'Missing verification token' };
      if (req.method === 'GET') {
        return res.status(400).send(renderSimpleHtml(errorResponse.error));
      }
      return res.status(400).json(errorResponse);
    }

    // Initialize Supabase client
    const supabase = createClient(
      process.env.SUPABASE_URL || process.env.VITE_SUPABASE_URL,
      process.env.SUPABASE_SERVICE_ROLE_KEY || process.env.SUPABASE_ANON_KEY
    );

    // Find verification record
    const { data: verification, error: findError } = await supabase
      .from('email_verifications')
      .select('*')
      .eq('token', token)
      .single();

    if (findError || !verification) {
      console.error('Verification not found:', findError);
      const errorResponse = { error: 'Invalid or expired verification token' };
      if (req.method === 'GET') {
        return res.status(400).send(renderSimpleHtml(errorResponse.error));
      }
      return res.status(400).json(errorResponse);
    }

    // Check if already verified
    if (verification.verified) {
      const successResponse = {
        success: true,
        message: 'Email already verified',
        alreadyVerified: true
      };
      if (req.method === 'GET') {
        return res.status(200).send(renderSimpleHtml(successResponse.message, true));
      }
      return res.status(200).json(successResponse);
    }

    // Check if token is expired
    const now = new Date();
    const expiresAt = new Date(verification.expires_at);
    if (now > expiresAt) {
      const errorResponse = {
        error: 'Verification token has expired',
        expired: true
      };
      if (req.method === 'GET') {
        return res.status(400).send(renderSimpleHtml(errorResponse.error));
      }
      return res.status(400).json(errorResponse);
    }

    // Mark token as verified in tracking table
    const { error: updateError } = await supabase
      .from('email_verifications')
      .update({
        verified: true,
        verified_at: new Date().toISOString()
      })
      .eq('token', token);

    if (updateError) {
      console.error('Error updating verification:', updateError);
      const errorResponse = { error: 'Failed to verify email' };
      if (req.method === 'GET') {
        return res.status(500).send(renderSimpleHtml(errorResponse.error));
      }
      return res.status(500).json(errorResponse);
    }

    // Mark auth user as email confirmed so Supabase login works when confirmation is enforced
    const { error: adminError } = await supabase.auth.admin.updateUserById(verification.user_id, {
      email_confirm: true
    });

    if (adminError) {
      console.error('Failed to update auth user confirmation state:', adminError);
      const errorResponse = { error: 'Verified token but failed to update user confirmation status' };
      if (req.method === 'GET') {
        return res.status(500).send(renderSimpleHtml(errorResponse.error));
      }
      return res.status(500).json(errorResponse);
    }

    // Update user profile to mark email as verified
    const { error: profileError } = await supabase
      .from('user_profiles')
      .update({
        email_verified: true,
        updated_at: new Date().toISOString()
      })
      .eq('id', verification.user_id);

    if (profileError) {
      console.warn('Warning: Failed to update user profile:', profileError);
      // Don't fail the verification if profile update fails
    }

    // Get user details for welcome email
    const { data: userProfile } = await supabase
      .from('user_profiles')
      .select('name, email')
      .eq('id', verification.user_id)
      .single();

    // Send welcome email
    if (userProfile) {
      await emailService.sendWelcomeEmail(
        userProfile.email || verification.email,
        userProfile.name || 'User'
      );
    }

    console.log('✅ Email verified successfully for user:', verification.user_id);

    const successResponse = {
      success: true,
      message: 'Email verified successfully',
      userId: verification.user_id
    };

    if (req.method === 'GET') {
      return res.status(200).send(renderSimpleHtml('Email verified successfully! You can now return to the app and sign in.', true));
    }

    return res.status(200).json(successResponse);

  } catch (error) {
    console.error('Error in verify-email:', error);
    if (req.method === 'GET') {
      return res.status(500).send(renderSimpleHtml('Internal server error. Please try again later.'));
    }
    return res.status(500).json({ error: 'Internal server error', details: error.message });
  }
}

function renderSimpleHtml(message, success = false) {
  const bgColor = success ? '#def7ec' : '#fde8e8';
  const textColor = success ? '#03543f' : '#9b1c1c';
  return `<!DOCTYPE html>
  <html>
    <head>
      <meta charset="utf-8" />
      <title>Email Verification</title>
      <style>
        body { font-family: -apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,'Helvetica Neue',Arial,sans-serif; background: #f3f4f6; margin: 0; padding: 40px; display: flex; justify-content: center; }
        .card { max-width: 480px; width: 100%; background: ${bgColor}; border-radius: 12px; padding: 32px; box-shadow: 0 10px 25px rgba(0,0,0,0.08); color: ${textColor}; }
        h1 { margin-top: 0; font-size: 24px; }
        p { font-size: 16px; line-height: 1.5; }
        a { color: #2563eb; text-decoration: none; font-weight: 600; }
      </style>
    </head>
    <body>
      <div class="card">
        <h1>${success ? '✅ Email Verified' : '⚠️ Verification Issue'}</h1>
        <p>${message}</p>
        <p><a href="${process.env.APP_BASE_URL || 'http://localhost:5173'}">Return to Judicial GPT</a></p>
      </div>
    </body>
  </html>`;
}
