# Email Confirmation Setup Guide

To enable email confirmation for user signup, you need to configure either:
1. **Custom SMTP Service** (recommended for production)
2. **Supabase Built-in Email Service** (easiest for development)

## Option 1: Configure Custom SMTP Service

### Step 1: Update Environment Variables

Create or update your `.env.local` file with SMTP settings:

```env
# SMTP Configuration
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_SECURE=false
SMTP_USER=your-email@gmail.com
SMTP_PASSWORD=your-app-password
SMTP_FROM_EMAIL=noreply@yourdomain.com
SMTP_FROM_NAME=Judicial GPT

# Email Verification Settings
EMAIL_VERIFICATION_ENABLED=true
EMAIL_VERIFICATION_EXPIRY_HOURS=24
```

### Step 2: Gmail Setup (if using Gmail)

1. **Enable 2-Factor Authentication** on your Gmail account
2. **Generate App Password**:
   - Go to Google Account settings
   - Security → 2-Step Verification → App passwords
   - Generate password for "Mail"
   - Use this password in `SMTP_PASSWORD`

### Step 3: Other Email Providers

**SendGrid:**
```env
SMTP_HOST=smtp.sendgrid.net
SMTP_PORT=587
SMTP_USER=apikey
SMTP_PASSWORD=your-sendgrid-api-key
```

**Mailgun:**
```env
SMTP_HOST=smtp.mailgun.org
SMTP_PORT=587
SMTP_USER=postmaster@your-domain.mailgun.org
SMTP_PASSWORD=your-mailgun-password
```

## Option 2: Supabase Built-in Email Service

### Step 1: Configure in Supabase Dashboard

1. Go to **Supabase Dashboard** → **Authentication** → **Settings**
2. Scroll to **SMTP Settings**
3. Enable **Enable custom SMTP**
4. Configure your SMTP settings directly in Supabase

### Step 2: Email Templates

1. Go to **Authentication** → **Email Templates**
2. Customize the **Confirm signup** template
3. Set your sender details

## Option 3: Development Mode (Temporary)

For development/testing, you can use Supabase's default email service:

1. Go to **Supabase Dashboard** → **Authentication** → **Providers**
2. Click **Email**
3. Ensure **Enable email confirmations** is checked
4. Use a real email address for testing

## Testing Email Confirmation

### Step 1: Test Signup Flow

1. Create a new account with a real email address
2. Check your email for confirmation link
3. Click the confirmation link
4. Verify you can sign in

### Step 2: Verify Database

Check that user profiles are created properly:

```sql
-- Check auth users
SELECT id, email, email_confirmed_at, created_at FROM auth.users;

-- Check user profiles
SELECT id, email, name, email_verified, created_at FROM public.user_profiles;
```

## Troubleshooting

### Common Issues:

1. **"Error sending confirmation email"**
   - Check SMTP credentials in `.env.local`
   - Verify email service is running
   - Check Supabase logs

2. **Rate limit exceeded**
   - Wait 60 seconds between signup attempts
   - Use different email addresses for testing

3. **Email not received**
   - Check spam folder
   - Verify SMTP configuration
   - Test with different email provider

### Debug Steps:

1. **Check Environment Variables:**
   ```bash
   echo $SMTP_USER
   echo $SMTP_HOST
   ```

2. **Check API Endpoint:**
   - Verify `/api/send-verification-email` is accessible
   - Check server logs for errors

3. **Test SMTP Connection:**
   ```javascript
   // Test in Node.js
   const nodemailer = require('nodemailer');
   const transporter = nodemailer.createTransporter({...});
   transporter.verify((error, success) => {
     console.log(error || 'SMTP Ready');
   });
   ```

## Production Recommendations

1. **Use Professional Email Service** (SendGrid, Mailgun, AWS SES)
2. **Set up SPF/DKIM records** for your domain
3. **Monitor email delivery rates**
4. **Implement email bounce handling**
5. **Use custom domain** for sender address

## Security Notes

- Never commit SMTP credentials to version control
- Use environment variables for all sensitive data
- Rotate SMTP passwords regularly
- Monitor for suspicious email activity
- Implement rate limiting for email sending
