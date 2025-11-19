# 🚀 Custom SMTP Setup Guide - Fix Email Rate Limit Issues

## Problem Solved
This guide fixes the **"Email Rate Limit Exceeded"** error you're seeing when users sign up. Instead of relying on Supabase's limited email service, we'll use your own SMTP server for sending verification emails.

## 📋 Quick Setup Checklist

### ✅ Step 1: Configure Environment Variables

Copy your `.env.example` to `.env.local` and configure these SMTP settings:

```bash
# Copy the example file
cp .env.example .env.local
```

Edit `.env.local` with your SMTP provider details:

```env
# ============================================
# EMAIL CONFIGURATION (SMTP)
# ============================================

# SMTP Server Configuration
SMTP_HOST=smtp.gmail.com                    # Your SMTP host
SMTP_PORT=587                               # Usually 587 for TLS
SMTP_SECURE=false                           # false for port 587, true for 465
SMTP_USER=your-email@gmail.com              # Your email address
SMTP_PASSWORD=your-app-password             # App password (not regular password)
SMTP_FROM_EMAIL=noreply@yourdomain.com      # Sender email
SMTP_FROM_NAME=Judicial GPT                 # Sender name

# Email Verification Settings
EMAIL_VERIFICATION_ENABLED=true             # Enable custom email verification
EMAIL_VERIFICATION_EXPIRY_HOURS=24          # Link expires in 24 hours
```

### 📧 SMTP Provider Setup

#### Option A: Gmail (Recommended for Testing)

1. **Enable 2-Factor Authentication** on your Google account
2. **Generate App Password**:
   - Go to: https://myaccount.google.com/apppasswords
   - Select "Mail" as the app
   - Copy the generated 16-character password
3. **Configure**:
   ```env
   SMTP_HOST=smtp.gmail.com
   SMTP_PORT=587
   SMTP_SECURE=false
   SMTP_USER=your-email@gmail.com
   SMTP_PASSWORD=your-16-char-app-password
   ```

#### Option B: SendGrid (Recommended for Production)

1. **Sign up** at https://sendgrid.com (100 emails/day free)
2. **Create API Key** in Settings → API Keys
3. **Configure**:
   ```env
   SMTP_HOST=smtp.sendgrid.net
   SMTP_PORT=587
   SMTP_SECURE=false
   SMTP_USER=apikey
   SMTP_PASSWORD=your-sendgrid-api-key
   ```

#### Option C: Mailgun

1. **Sign up** at https://mailgun.com (5,000 emails/month free)
2. **Get SMTP credentials** from Domains → Your Domain → SMTP
3. **Configure**:
   ```env
   SMTP_HOST=smtp.mailgun.org
   SMTP_PORT=587
   SMTP_SECURE=false
   SMTP_USER=your-mailgun-username
   SMTP_PASSWORD=your-mailgun-password
   ```

### ✅ Step 2: Disable Supabase Email Confirmation

**Important**: This prevents the rate limit error by stopping Supabase from sending emails.

1. **Go to Supabase Dashboard**: https://app.supabase.com/project/YOUR_PROJECT_ID
2. **Navigate to**: Authentication → Settings
3. **Find**: "Enable email confirmations" 
4. **Toggle OFF**: Email confirmations
5. **Click**: Save

**Alternative method**:
1. Go to: Authentication → Providers → Email
2. Toggle OFF: "Confirm email"
3. Save changes

### ✅ Step 3: Test Your SMTP Configuration

Run the email test script to verify your SMTP setup:

```bash
# Test SMTP configuration
node test-email-config.js your-test-email@example.com
```

Expected output:
```
🔧 Testing Email Configuration...
📋 SMTP Configuration:
   Host: smtp.gmail.com
   Port: 587
   User: your-email@gmail.com
   Secure: false

🔗 Testing SMTP connection...
✅ SMTP connection successful!

📧 Sending test email to your-test-email@example.com...
✅ Test email sent successfully!
   Message ID: <some-id>

🎉 Email configuration is ready!
```

### ✅ Step 4: Test User Signup

1. **Start your development server**:
   ```bash
   npm run dev
   ```

2. **Try signing up** with a new email address
3. **Expected behavior**:
   - ✅ User account created successfully
   - ✅ Custom verification email sent via your SMTP
   - ✅ No "Email Rate Limit Exceeded" error
   - ✅ Professional-looking email in user's inbox

## 🔧 Troubleshooting

### Problem: "SMTP connection failed"

**Solution**: Check your SMTP credentials
```bash
# Verify your .env.local file has correct values
cat .env.local | grep SMTP
```

**Common issues**:
- Wrong password (use App Password for Gmail, not regular password)
- 2FA not enabled (required for Gmail App Passwords)
- Wrong host/port combination

### Problem: "Authentication failed"

**For Gmail**:
- Ensure 2-Factor Authentication is enabled
- Use App Password, not regular password
- Check if "Less secure app access" is disabled (good!)

**For SendGrid/Mailgun**:
- Verify API key is correct
- Check if domain is verified

### Problem: "Emails going to spam"

**Solutions**:
1. **Use a verified domain** for `SMTP_FROM_EMAIL`
2. **Set up SPF/DKIM records** (ask your email provider)
3. **Use professional sender name**: `SMTP_FROM_NAME=Judicial GPT`

### Problem: "User created but no email sent"

Check the browser console and server logs:
```bash
# Check if EMAIL_VERIFICATION_ENABLED is true
echo $EMAIL_VERIFICATION_ENABLED

# Test the API endpoint directly
curl -X POST http://localhost:5173/api/send-verification-email \
  -H "Content-Type: application/json" \
  -d '{"userId":"test","email":"test@example.com","name":"Test User"}'
```

## 📊 How It Works

### Before (Supabase Email - Rate Limited)
```
User Signup → Supabase Auth → Supabase Email Service → ❌ Rate Limit Error
```

### After (Custom SMTP - No Limits)
```
User Signup → Supabase Auth (no email) → Custom SMTP Service → ✅ Email Sent
```

### The Flow:

1. **User fills signup form** and clicks "Create Account"
2. **Supabase creates user account** without sending email (no rate limits)
3. **Custom API endpoint** (`/api/send-verification-email`) is called
4. **Your SMTP service** sends professional verification email
5. **User receives email** and clicks verification link
6. **Custom verification handler** confirms the email

## 🎯 Benefits

- ✅ **No more rate limit errors**
- ✅ **Professional branded emails**
- ✅ **Higher delivery rates**
- ✅ **Custom email templates**
- ✅ **Better user experience**
- ✅ **Production ready**

## 🔒 Security Notes

- **Never commit `.env.local`** to version control (it's in .gitignore)
- **Use App Passwords** for Gmail, not regular passwords
- **Rotate API keys** every 90 days
- **Monitor email sending** for unusual patterns
- **Use HTTPS** for all verification links

## 📚 Email Templates

Your custom emails include:

### ✉️ Verification Email
- **Professional design** with your branding
- **Clear call-to-action** button
- **24-hour expiry** for security
- **Mobile-responsive** layout
- **Fallback text** version

### 🔄 Password Reset Email
- **Secure reset links** with 1-hour expiry
- **Professional styling**
- **Clear instructions**

### 🎉 Welcome Email
- **Sent after successful verification**
- **Feature highlights**
- **Getting started guide**

## 🚀 Production Deployment

For production, add these environment variables to your hosting platform (Vercel, Netlify, etc.):

```env
SMTP_HOST=your-production-smtp-host
SMTP_PORT=587
SMTP_USER=your-production-email
SMTP_PASSWORD=your-production-password
SMTP_FROM_EMAIL=noreply@yourdomain.com
SMTP_FROM_NAME=Judicial GPT
EMAIL_VERIFICATION_ENABLED=true
EMAIL_VERIFICATION_EXPIRY_HOURS=24
```

## ✅ Success Checklist

- [ ] SMTP credentials configured in `.env.local`
- [ ] Email test script passes
- [ ] Supabase email confirmation disabled
- [ ] User signup works without rate limit errors
- [ ] Verification emails arrive in inbox
- [ ] Email verification flow completes successfully
- [ ] Production environment variables configured

## 🆘 Need Help?

If you encounter issues:

1. **Check the console logs** for detailed error messages
2. **Run the email test script** to verify SMTP setup
3. **Verify Supabase settings** are correctly disabled
4. **Test with different email providers** if needed

Your signup flow should now work smoothly without any rate limit errors! 🎉
