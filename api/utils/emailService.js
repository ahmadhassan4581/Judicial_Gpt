import nodemailer from 'nodemailer';

/**
 * Email Service for sending emails via SMTP
 * Supports email verification, password reset, and general notifications
 */
class EmailService {
  constructor() {
    this.transporter = null;
    this.isConfigured = false;
  }

  /**
   * Initialize the email transporter with SMTP configuration
   */
  initialize() {
    if (this.isConfigured) return;

    const config = {
      host: process.env.SMTP_HOST || 'smtp.gmail.com',
      port: parseInt(process.env.SMTP_PORT || '587'),
      secure: process.env.SMTP_SECURE === 'true', // true for 465, false for other ports
      auth: {
        user: process.env.SMTP_USER,
        pass: process.env.SMTP_PASSWORD,
      },
    };

    // Validate configuration
    if (!config.auth.user || !config.auth.pass) {
      console.warn('⚠️ SMTP credentials not configured. Email sending will be disabled.');
      return;
    }

    try {
      this.transporter = nodemailer.createTransport(config);
      this.isConfigured = true;
      console.log('✅ Email service initialized successfully');
    } catch (error) {
      console.error('❌ Failed to initialize email service:', error);
    }
  }

  /**
   * Send an email
   * @param {Object} options - Email options
   * @param {string} options.to - Recipient email address
   * @param {string} options.subject - Email subject
   * @param {string} options.html - Email HTML content
   * @param {string} options.text - Email plain text content (optional)
   * @returns {Promise<Object>} - Result with success status
   */
  async sendEmail({ to, subject, html, text }) {
    if (!this.isConfigured) {
      this.initialize();
    }

    if (!this.transporter) {
      console.error('❌ Email service not configured. Cannot send email.');
      return { success: false, error: 'Email service not configured' };
    }

    try {
      const mailOptions = {
        from: `${process.env.SMTP_FROM_NAME || 'Judicial GPT'} <${process.env.SMTP_FROM_EMAIL || process.env.SMTP_USER}>`,
        to,
        subject,
        html,
        text: text || html.replace(/<[^>]*>/g, ''), // Strip HTML for text version
      };

      const info = await this.transporter.sendMail(mailOptions);
      console.log('✅ Email sent successfully:', info.messageId);
      return { success: true, messageId: info.messageId };
    } catch (error) {
      console.error('❌ Error sending email:', error);
      return { success: false, error: error.message };
    }
  }

  /**
   * Send verification email
   * @param {string} email - User's email address
   * @param {string} name - User's name
   * @param {string} verificationToken - Verification token
   * @param {string} baseUrl - Base URL of the application
   * @returns {Promise<Object>} - Result with success status
   */
  async sendVerificationEmail(email, name, verificationToken, baseUrl) {
    const sanitizedBaseUrl = (baseUrl || process.env.APP_BASE_URL || 'http://localhost:5173').replace(/\/$/, '');
    let verificationEndpoint = process.env.EMAIL_VERIFICATION_ENDPOINT?.trim();

    if (!verificationEndpoint) {
      if (sanitizedBaseUrl.includes('localhost:5173')) {
        verificationEndpoint = 'http://localhost:3001/api/verify-email';
      } else {
        verificationEndpoint = `${sanitizedBaseUrl}/verify-email`;
      }
    }

    const hasQuery = verificationEndpoint.includes('?');
    const verificationUrl = `${verificationEndpoint}${hasQuery ? '&' : '?'}token=${verificationToken}`;
    
    const html = `
      <!DOCTYPE html>
      <html>
      <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Verify Your Email</title>
      </head>
      <body style="margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif; background-color: #f5f5f5;">
        <table width="100%" cellpadding="0" cellspacing="0" style="background-color: #f5f5f5; padding: 40px 20px;">
          <tr>
            <td align="center">
              <table width="600" cellpadding="0" cellspacing="0" style="background-color: #ffffff; border-radius: 12px; box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1); overflow: hidden;">
                <!-- Header -->
                <tr>
                  <td style="background: linear-gradient(135deg, #2563eb 0%, #7c3aed 100%); padding: 40px 40px 30px; text-align: center;">
                    <h1 style="margin: 0; color: #ffffff; font-size: 28px; font-weight: 700;">
                      ⚖️ Judicial GPT
                    </h1>
                  </td>
                </tr>
                
                <!-- Content -->
                <tr>
                  <td style="padding: 40px;">
                    <h2 style="margin: 0 0 20px; color: #1f2937; font-size: 24px; font-weight: 600;">
                      Welcome, ${name || 'User'}! 👋
                    </h2>
                    
                    <p style="margin: 0 0 20px; color: #4b5563; font-size: 16px; line-height: 1.6;">
                      Thank you for signing up for Judicial GPT. We're excited to have you on board!
                    </p>
                    
                    <p style="margin: 0 0 30px; color: #4b5563; font-size: 16px; line-height: 1.6;">
                      To complete your registration and access all features, please verify your email address by clicking the button below:
                    </p>
                    
                    <!-- Button -->
                    <table width="100%" cellpadding="0" cellspacing="0">
                      <tr>
                        <td align="center" style="padding: 10px 0 30px;">
                          <a href="${verificationUrl}" style="display: inline-block; padding: 16px 40px; background: linear-gradient(135deg, #2563eb 0%, #7c3aed 100%); color: #ffffff; text-decoration: none; border-radius: 8px; font-size: 16px; font-weight: 600; box-shadow: 0 4px 6px rgba(37, 99, 235, 0.3);">
                            Verify Email Address
                          </a>
                        </td>
                      </tr>
                    </table>
                    
                    <p style="margin: 0 0 20px; color: #6b7280; font-size: 14px; line-height: 1.6;">
                      Or copy and paste this link into your browser:
                    </p>
                    
                    <p style="margin: 0 0 30px; padding: 15px; background-color: #f9fafb; border: 1px solid #e5e7eb; border-radius: 6px; color: #2563eb; font-size: 13px; word-break: break-all;">
                      ${verificationUrl}
                    </p>
                    
                    <div style="border-top: 1px solid #e5e7eb; padding-top: 20px;">
                      <p style="margin: 0 0 10px; color: #6b7280; font-size: 14px; line-height: 1.6;">
                        <strong>⏰ This link will expire in 24 hours.</strong>
                      </p>
                      
                      <p style="margin: 0; color: #9ca3af; font-size: 13px; line-height: 1.6;">
                        If you didn't create an account with Judicial GPT, please ignore this email.
                      </p>
                    </div>
                  </td>
                </tr>
                
                <!-- Footer -->
                <tr>
                  <td style="background-color: #f9fafb; padding: 30px 40px; text-align: center; border-top: 1px solid #e5e7eb;">
                    <p style="margin: 0 0 10px; color: #6b7280; font-size: 14px;">
                      Need help? Contact us at <a href="mailto:support@judicialgpt.com" style="color: #2563eb; text-decoration: none;">support@judicialgpt.com</a>
                    </p>
                    <p style="margin: 0; color: #9ca3af; font-size: 12px;">
                      © ${new Date().getFullYear()} Judicial GPT. All rights reserved.
                    </p>
                  </td>
                </tr>
              </table>
            </td>
          </tr>
        </table>
      </body>
      </html>
    `;

    const text = `
      Welcome to Judicial GPT, ${name || 'User'}!
      
      Thank you for signing up. To complete your registration, please verify your email address by visiting this link:
      
      ${verificationUrl}
      
      This link will expire in 24 hours.
      
      If you didn't create an account with Judicial GPT, please ignore this email.
      
      Need help? Contact us at support@judicialgpt.com
    `;

    return await this.sendEmail({
      to: email,
      subject: '🔐 Verify Your Email Address - Judicial GPT',
      html,
      text,
    });
  }

  /**
   * Send password reset email
   * @param {string} email - User's email address
   * @param {string} name - User's name
   * @param {string} resetToken - Password reset token
   * @param {string} baseUrl - Base URL of the application
   * @returns {Promise<Object>} - Result with success status
   */
  async sendPasswordResetEmail(email, name, resetToken, baseUrl) {
    const resetUrl = `${baseUrl}/reset-password?token=${resetToken}`;
    
    const html = `
      <!DOCTYPE html>
      <html>
      <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Reset Your Password</title>
      </head>
      <body style="margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif; background-color: #f5f5f5;">
        <table width="100%" cellpadding="0" cellspacing="0" style="background-color: #f5f5f5; padding: 40px 20px;">
          <tr>
            <td align="center">
              <table width="600" cellpadding="0" cellspacing="0" style="background-color: #ffffff; border-radius: 12px; box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1); overflow: hidden;">
                <!-- Header -->
                <tr>
                  <td style="background: linear-gradient(135deg, #dc2626 0%, #ea580c 100%); padding: 40px 40px 30px; text-align: center;">
                    <h1 style="margin: 0; color: #ffffff; font-size: 28px; font-weight: 700;">
                      🔒 Password Reset
                    </h1>
                  </td>
                </tr>
                
                <!-- Content -->
                <tr>
                  <td style="padding: 40px;">
                    <h2 style="margin: 0 0 20px; color: #1f2937; font-size: 24px; font-weight: 600;">
                      Reset Your Password
                    </h2>
                    
                    <p style="margin: 0 0 20px; color: #4b5563; font-size: 16px; line-height: 1.6;">
                      Hello ${name || 'User'},
                    </p>
                    
                    <p style="margin: 0 0 30px; color: #4b5563; font-size: 16px; line-height: 1.6;">
                      We received a request to reset your password. Click the button below to create a new password:
                    </p>
                    
                    <!-- Button -->
                    <table width="100%" cellpadding="0" cellspacing="0">
                      <tr>
                        <td align="center" style="padding: 10px 0 30px;">
                          <a href="${resetUrl}" style="display: inline-block; padding: 16px 40px; background: linear-gradient(135deg, #dc2626 0%, #ea580c 100%); color: #ffffff; text-decoration: none; border-radius: 8px; font-size: 16px; font-weight: 600; box-shadow: 0 4px 6px rgba(220, 38, 38, 0.3);">
                            Reset Password
                          </a>
                        </td>
                      </tr>
                    </table>
                    
                    <p style="margin: 0 0 20px; color: #6b7280; font-size: 14px; line-height: 1.6;">
                      Or copy and paste this link into your browser:
                    </p>
                    
                    <p style="margin: 0 0 30px; padding: 15px; background-color: #f9fafb; border: 1px solid #e5e7eb; border-radius: 6px; color: #dc2626; font-size: 13px; word-break: break-all;">
                      ${resetUrl}
                    </p>
                    
                    <div style="border-top: 1px solid #e5e7eb; padding-top: 20px;">
                      <p style="margin: 0 0 10px; color: #6b7280; font-size: 14px; line-height: 1.6;">
                        <strong>⏰ This link will expire in 1 hour.</strong>
                      </p>
                      
                      <p style="margin: 0; color: #9ca3af; font-size: 13px; line-height: 1.6;">
                        If you didn't request a password reset, please ignore this email or contact support if you have concerns.
                      </p>
                    </div>
                  </td>
                </tr>
                
                <!-- Footer -->
                <tr>
                  <td style="background-color: #f9fafb; padding: 30px 40px; text-align: center; border-top: 1px solid #e5e7eb;">
                    <p style="margin: 0 0 10px; color: #6b7280; font-size: 14px;">
                      Need help? Contact us at <a href="mailto:support@judicialgpt.com" style="color: #dc2626; text-decoration: none;">support@judicialgpt.com</a>
                    </p>
                    <p style="margin: 0; color: #9ca3af; font-size: 12px;">
                      © ${new Date().getFullYear()} Judicial GPT. All rights reserved.
                    </p>
                  </td>
                </tr>
              </table>
            </td>
          </tr>
        </table>
      </body>
      </html>
    `;

    const text = `
      Reset Your Password - Judicial GPT
      
      Hello ${name || 'User'},
      
      We received a request to reset your password. Visit this link to create a new password:
      
      ${resetUrl}
      
      This link will expire in 1 hour.
      
      If you didn't request a password reset, please ignore this email or contact support if you have concerns.
      
      Need help? Contact us at support@judicialgpt.com
    `;

    return await this.sendEmail({
      to: email,
      subject: '🔒 Reset Your Password - Judicial GPT',
      html,
      text,
    });
  }

  /**
   * Send welcome email after verification
   * @param {string} email - User's email address
   * @param {string} name - User's name
   * @returns {Promise<Object>} - Result with success status
   */
  async sendWelcomeEmail(email, name) {
    const html = `
      <!DOCTYPE html>
      <html>
      <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Welcome to Judicial GPT</title>
      </head>
      <body style="margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif; background-color: #f5f5f5;">
        <table width="100%" cellpadding="0" cellspacing="0" style="background-color: #f5f5f5; padding: 40px 20px;">
          <tr>
            <td align="center">
              <table width="600" cellpadding="0" cellspacing="0" style="background-color: #ffffff; border-radius: 12px; box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1); overflow: hidden;">
                <!-- Header -->
                <tr>
                  <td style="background: linear-gradient(135deg, #10b981 0%, #059669 100%); padding: 40px 40px 30px; text-align: center;">
                    <h1 style="margin: 0; color: #ffffff; font-size: 28px; font-weight: 700;">
                      🎉 Welcome to Judicial GPT!
                    </h1>
                  </td>
                </tr>
                
                <!-- Content -->
                <tr>
                  <td style="padding: 40px;">
                    <h2 style="margin: 0 0 20px; color: #1f2937; font-size: 24px; font-weight: 600;">
                      Your Account is Ready!
                    </h2>
                    
                    <p style="margin: 0 0 20px; color: #4b5563; font-size: 16px; line-height: 1.6;">
                      Hello ${name || 'User'},
                    </p>
                    
                    <p style="margin: 0 0 30px; color: #4b5563; font-size: 16px; line-height: 1.6;">
                      Your email has been successfully verified! You now have full access to all Judicial GPT features.
                    </p>
                    
                    <div style="background-color: #f0fdf4; border-left: 4px solid #10b981; padding: 20px; margin-bottom: 30px; border-radius: 4px;">
                      <h3 style="margin: 0 0 15px; color: #065f46; font-size: 18px; font-weight: 600;">
                        🚀 Get Started:
                      </h3>
                      <ul style="margin: 0; padding-left: 20px; color: #047857; font-size: 15px; line-height: 1.8;">
                        <li>Access AI-powered legal assistance</li>
                        <li>Get case analysis and insights</li>
                        <li>Review legal documents</li>
                        <li>Explore court filing assistance</li>
                      </ul>
                    </div>
                    
                    <p style="margin: 0 0 20px; color: #6b7280; font-size: 14px; line-height: 1.6;">
                      If you have any questions or need assistance, our support team is here to help.
                    </p>
                  </td>
                </tr>
                
                <!-- Footer -->
                <tr>
                  <td style="background-color: #f9fafb; padding: 30px 40px; text-align: center; border-top: 1px solid #e5e7eb;">
                    <p style="margin: 0 0 10px; color: #6b7280; font-size: 14px;">
                      Need help? Contact us at <a href="mailto:support@judicialgpt.com" style="color: #10b981; text-decoration: none;">support@judicialgpt.com</a>
                    </p>
                    <p style="margin: 0; color: #9ca3af; font-size: 12px;">
                      © ${new Date().getFullYear()} Judicial GPT. All rights reserved.
                    </p>
                  </td>
                </tr>
              </table>
            </td>
          </tr>
        </table>
      </body>
      </html>
    `;

    const text = `
      Welcome to Judicial GPT!
      
      Hello ${name || 'User'},
      
      Your email has been successfully verified! You now have full access to all Judicial GPT features.
      
      Get Started:
      • Access AI-powered legal assistance
      • Get case analysis and insights
      • Review legal documents
      • Explore court filing assistance
      
      If you have any questions or need assistance, our support team is here to help.
      
      Need help? Contact us at support@judicialgpt.com
    `;

    return await this.sendEmail({
      to: email,
      subject: '🎉 Welcome to Judicial GPT!',
      html,
      text,
    });
  }
}

// Export singleton instance
const emailService = new EmailService();
export default emailService;
