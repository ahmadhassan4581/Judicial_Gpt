# 📧 Email Verification Setup Guide

Complete guide to set up email verification with SMTP for your Judicial GPT application.

## 📋 Table of Contents
1. [Prerequisites](#prerequisites)
2. [Database Setup](#database-setup)
3. [SMTP Configuration](#smtp-configuration)
4. [Install Dependencies](#install-dependencies)
5. [Configure Environment Variables](#configure-environment-variables)
6. [Setup Routes](#setup-routes)
7. [Testing](#testing)
8. [Troubleshooting](#troubleshooting)

---

## 📌 Prerequisites

- Supabase project set up and running
- Node.js and npm installed
- Access to an SMTP email service (Gmail, SendGrid, Mailgun, etc.)

---

## 🗄️ Database Setup

### Step 1: Run the Migration SQL

1. Go to your Supabase Dashboard
2. Navigate to **SQL Editor**
3. Open the file `email_verification_migration.sql`
4. Copy and paste the entire SQL content
5. Click **Run** to execute

This will:
- Add `email_verified` column to `user_profiles` table
- Create `email_verifications` table
- Set up Row Level Security (RLS) policies
- Create helper functions for cleanup

### Step 2: Verify Database Tables

Run this query to verify the tables were created:

```sql
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
AND table_name IN ('email_verifications', 'user_profiles');
```

---

## 📧 SMTP Configuration

You need to choose and configure an SMTP provider. Here are the most popular options:

### Option 1: Gmail (Easiest for Testing)

**Steps:**
1. Go to [Google Account Settings](https://myaccount.google.com/)
2. Enable **2-Factor Authentication** (required)
3. Go to Security → **App Passwords**
4. Generate a new app password for "Mail"
5. Save this 16-character password

**Configuration:**
```env
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_SECURE=false
SMTP_USER=your-email@gmail.com
SMTP_PASSWORD=your-16-char-app-password
SMTP_FROM_EMAIL=your-email@gmail.com
SMTP_FROM_NAME=Judicial GPT
```

**Limits:**
- Free: 500 emails/day
- Best for: Development and testing

---

### Option 2: SendGrid (Recommended for Production)

**Steps:**
1. Sign up at [SendGrid](https://sendgrid.com/)
2. Verify your domain or single sender email
3. Create an API Key in Settings → API Keys
4. Save the API key

**Configuration:**
```env
SMTP_HOST=smtp.sendgrid.net
SMTP_PORT=587
SMTP_SECURE=false
SMTP_USER=apikey
SMTP_PASSWORD=your-sendgrid-api-key
SMTP_FROM_EMAIL=noreply@yourdomain.com
SMTP_FROM_NAME=Judicial GPT
```

**Limits:**
- Free: 100 emails/day
- Paid: Starting at 40k emails/month
- Best for: Production applications

---

### Option 3: AWS SES (Most Scalable)

**Steps:**
1. Go to [AWS SES Console](https://console.aws.amazon.com/ses/)
2. Verify your domain or email address
3. Create SMTP credentials
4. Note the SMTP endpoint for your region

**Configuration:**
```env
SMTP_HOST=email-smtp.us-east-1.amazonaws.com
SMTP_PORT=587
SMTP_SECURE=false
SMTP_USER=your-ses-smtp-username
SMTP_PASSWORD=your-ses-smtp-password
SMTP_FROM_EMAIL=noreply@yourdomain.com
SMTP_FROM_NAME=Judicial GPT
```

**Limits:**
- Sandbox: 200 emails/day (to verified addresses only)
- Production: 50,000 emails/day (can be increased)
- Best for: Large-scale production applications

---

### Option 4: Mailgun

**Steps:**
1. Sign up at [Mailgun](https://mailgun.com/)
2. Add and verify your domain
3. Get SMTP credentials from Domain Settings

**Configuration:**
```env
SMTP_HOST=smtp.mailgun.org
SMTP_PORT=587
SMTP_SECURE=false
SMTP_USER=your-mailgun-smtp-username
SMTP_PASSWORD=your-mailgun-smtp-password
SMTP_FROM_EMAIL=noreply@yourdomain.com
SMTP_FROM_NAME=Judicial GPT
```

**Limits:**
- Free: 5,000 emails/month (first 3 months)
- Paid: Starting at $35/month for 50k emails
- Best for: Mid-size production applications

---

## 📦 Install Dependencies

Install the required npm packages:

```bash
npm install nodemailer
```

The `nodemailer` package is already added to `package.json`, so this should install it.

---

## ⚙️ Configure Environment Variables

### Local Development

1. Copy `.env.example` to `.env.local`:
   ```bash
   cp .env.example .env.local
   ```

2. Edit `.env.local` and add your SMTP credentials:
   ```env
   # Email Verification
   EMAIL_VERIFICATION_ENABLED=true
   EMAIL_VERIFICATION_EXPIRY_HOURS=24
   
   # SMTP Configuration (Example: Gmail)
   SMTP_HOST=smtp.gmail.com
   SMTP_PORT=587
   SMTP_SECURE=false
   SMTP_USER=your-email@gmail.com
   SMTP_PASSWORD=your-app-password
   SMTP_FROM_EMAIL=your-email@gmail.com
   SMTP_FROM_NAME=Judicial GPT
   ```

### Production (Vercel)

1. Go to your Vercel project dashboard
2. Navigate to **Settings → Environment Variables**
3. Add the following variables:
   - `EMAIL_VERIFICATION_ENABLED` = `true`
   - `EMAIL_VERIFICATION_EXPIRY_HOURS` = `24`
   - `SMTP_HOST` = (your SMTP host)
   - `SMTP_PORT` = `587`
   - `SMTP_SECURE` = `false`
   - `SMTP_USER` = (your SMTP username)
   - `SMTP_PASSWORD` = (your SMTP password) - Mark as **Sensitive**
   - `SMTP_FROM_EMAIL` = (your sender email)
   - `SMTP_FROM_NAME` = `Judicial GPT`

4. Redeploy your application

---

## 🛣️ Setup Routes

### Add Verification Page Route

If you're using React Router, add the verification route to your app:

**In `src/App.jsx` or your router configuration:**

```jsx
import EmailVerificationPage from './components/EmailVerificationPage';

// Add this route
<Route path="/verify-email" element={<EmailVerificationPage />} />
```

### Verify API Endpoints

Make sure these API endpoints are accessible:
- `/api/send-verification-email` - Sends verification email
- `/api/verify-email` - Verifies the email token
- `/api/resend-verification` - Resends verification email

Test endpoint availability:
```bash
curl -X POST http://localhost:5173/api/send-verification-email \
  -H "Content-Type: application/json" \
  -d '{"userId":"test-id","email":"test@example.com","name":"Test User"}'
```

---

## 🧪 Testing

### 1. Test Email Sending (Local)

Run this test to verify SMTP configuration:

```javascript
// test-email.js
import emailService from './api/utils/emailService.js';

async function testEmail() {
  await emailService.initialize();
  
  const result = await emailService.sendVerificationEmail(
    'your-test-email@example.com',
    'Test User',
    'test-token-123',
    'http://localhost:5173'
  );
  
  console.log('Result:', result);
}

testEmail();
```

Run with:
```bash
node test-email.js
```

### 2. Test Full Signup Flow

1. Start your development server:
   ```bash
   npm run dev
   ```

2. Navigate to signup page

3. Create a new account with a valid email

4. Check your email inbox for verification email

5. Click the verification link

6. Verify you're redirected to login page

### 3. Test Email Templates

The email templates include:
- ✅ **Verification Email** - Sent after signup
- 🔒 **Password Reset Email** - For password recovery (ready for implementation)
- 🎉 **Welcome Email** - Sent after email verification

---

## 🔧 Troubleshooting

### Issue: "Email service not configured"

**Solution:**
- Check that SMTP environment variables are set
- Verify variable names match exactly (case-sensitive)
- Restart your development server after changing `.env.local`

### Issue: "Authentication failed"

**Solution:**
- For Gmail: Make sure you're using an App Password, not your regular password
- For SendGrid: Use `apikey` as the username (literally the word "apikey")
- Verify credentials are correct with no extra spaces

### Issue: "Connection timeout"

**Solution:**
- Check SMTP_HOST and SMTP_PORT are correct
- Verify your firewall/antivirus isn't blocking port 587
- Try different ports: 25, 465, or 2525

### Issue: Emails going to spam

**Solution:**
- **SPF Records**: Add SPF record to your domain DNS
- **DKIM**: Configure DKIM authentication (provided by SMTP service)
- **Custom Domain**: Use a custom domain instead of Gmail
- **Reputation**: Warm up your sending domain gradually

### Issue: "Rate limit exceeded"

**Solution:**
- Wait 60 seconds between verification emails
- This is controlled by the `/api/resend-verification` endpoint
- For production, consider using a queue system

### Issue: Database permissions error

**Solution:**
- Re-run the migration SQL to ensure RLS policies are correct
- Check that service role key is being used in API endpoints
- Verify user has necessary permissions

---

## 🎨 Customization

### Customize Email Templates

Edit `api/utils/emailService.js` and modify the HTML templates:

```javascript
// Example: Change colors
const html = `
  <td style="background: linear-gradient(135deg, #YOUR_COLOR1 0%, #YOUR_COLOR2 100%);">
    <!-- Your content -->
  </td>
`;
```

### Add Custom Email Types

Add new methods to `EmailService` class:

```javascript
async sendCustomEmail(email, name, data) {
  const html = `<!-- Your custom template -->`;
  return await this.sendEmail({
    to: email,
    subject: 'Your Subject',
    html,
  });
}
```

---

## 📊 Monitoring

### Track Email Metrics

Check these in your SMTP provider dashboard:
- Delivery rate
- Open rate
- Bounce rate
- Spam complaints

### Database Cleanup

Run periodically to clean expired tokens:

```sql
SELECT cleanup_expired_verifications();
```

Or set up a cron job:
```sql
-- Create a cron job (requires pg_cron extension)
SELECT cron.schedule('cleanup-verifications', '0 0 * * *', 'SELECT cleanup_expired_verifications()');
```

---

## ✅ Checklist

Before going to production:

- [ ] Database migration completed
- [ ] SMTP credentials configured
- [ ] Environment variables set in Vercel
- [ ] Email templates tested and customized
- [ ] Verification flow tested end-to-end
- [ ] SPF/DKIM records configured (for custom domain)
- [ ] Email monitoring set up
- [ ] Rate limiting tested
- [ ] Error handling verified
- [ ] User documentation created

---

## 🚀 Next Steps

After email verification is working:

1. **Password Reset** - Implement password reset using similar flow
2. **2FA** - Add two-factor authentication
3. **Email Notifications** - Send notification emails for key events
4. **Email Preferences** - Let users manage email preferences

---

## 📚 Resources

- [Nodemailer Documentation](https://nodemailer.com/)
- [Gmail App Passwords](https://support.google.com/accounts/answer/185833)
- [SendGrid Documentation](https://docs.sendgrid.com/)
- [AWS SES Documentation](https://docs.aws.amazon.com/ses/)
- [Supabase Auth Documentation](https://supabase.com/docs/guides/auth)

---

## 💡 Tips

1. **Use transactions**: When updating multiple tables, use database transactions
2. **Log everything**: Add comprehensive logging for debugging
3. **Test spam filters**: Send test emails to multiple providers (Gmail, Outlook, Yahoo)
4. **Monitor deliverability**: Set up alerts for high bounce rates
5. **Warm up gradually**: Don't send thousands of emails immediately

---

## 📞 Support

Need help? 
- Check the logs: `console.log` statements in email service
- Test SMTP connection: Use online SMTP testing tools
- Verify database: Check Supabase logs
- Contact: support@judicialgpt.com

---

**🎉 Congratulations! Your email verification system is now ready!**
