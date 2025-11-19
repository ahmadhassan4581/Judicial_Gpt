# ⚡ Quick Start - Email Verification (5 Minutes)

Get email verification working in just 5 minutes!

---

## Step 1: Install Dependencies (30 seconds)

```bash
npm install
```

This installs `nodemailer` which is already added to package.json.

---

## Step 2: Setup Database (1 minute)

1. Open [Supabase Dashboard](https://app.supabase.com)
2. Go to **SQL Editor**
3. Copy content from `email_verification_migration.sql`
4. Click **Run**
5. ✅ Done! Tables created with RLS policies

---

## Step 3: Get Gmail App Password (2 minutes)

Using Gmail for quick testing:

1. Go to [Google Account](https://myaccount.google.com)
2. Security → **2-Step Verification** → Turn ON
3. Security → **App Passwords**
4. Select **Mail** → Generate
5. Copy the 16-character password

---

## Step 4: Configure Environment (1 minute)

Create `.env.local` file:

```env
# Enable email verification
EMAIL_VERIFICATION_ENABLED=true
EMAIL_VERIFICATION_EXPIRY_HOURS=24

# Gmail SMTP (replace with your details)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_SECURE=false
SMTP_USER=your-email@gmail.com
SMTP_PASSWORD=your-16-char-app-password
SMTP_FROM_EMAIL=your-email@gmail.com
SMTP_FROM_NAME=Judicial GPT
```

**⚠️ Important:** Replace `your-email@gmail.com` and `your-16-char-app-password` with your actual credentials!

---

## Step 5: Test It! (30 seconds)

```bash
npm run dev
```

1. Go to signup page
2. Register with your email
3. Check your inbox 📧
4. Click verification link
5. ✅ Success!

---

## 🎯 That's It!

Email verification is now working!

### What You Just Did:
- ✅ Installed nodemailer
- ✅ Created database tables
- ✅ Configured SMTP
- ✅ Tested verification flow

### What Happens Now:
1. Users sign up → Get beautiful verification email
2. Click link → Email verified
3. Redirect to login → Can access app

---

## 🚀 For Production

Replace Gmail with a professional service:

**SendGrid** (Recommended)
```env
SMTP_HOST=smtp.sendgrid.net
SMTP_PORT=587
SMTP_USER=apikey
SMTP_PASSWORD=your-sendgrid-api-key
```

**AWS SES** (Most Scalable)
```env
SMTP_HOST=email-smtp.us-east-1.amazonaws.com
SMTP_PORT=587
SMTP_USER=your-ses-username
SMTP_PASSWORD=your-ses-password
```

---

## 📖 More Details

- **Full Guide:** `EMAIL_VERIFICATION_SETUP.md`
- **Implementation Details:** `EMAIL_VERIFICATION_IMPLEMENTATION_SUMMARY.md`
- **Database Schema:** `email_verification_migration.sql`

---

## 💡 Quick Tips

**Emails going to spam?**
- Use your real domain email as sender
- Configure SPF/DKIM records
- Warm up your sending reputation

**Want to customize?**
- Edit email templates in `api/utils/emailService.js`
- Change colors, text, or add your logo
- All templates are HTML/CSS

**Testing without email?**
- Set `EMAIL_VERIFICATION_ENABLED=false`
- Users can login immediately
- Great for development

---

## 🐛 Quick Troubleshooting

**"Email service not configured"**
- Check `.env.local` exists and has all SMTP variables
- Restart dev server: `npm run dev`

**"Authentication failed"**
- Gmail: Use App Password, not regular password
- Check for typos in credentials
- Ensure no extra spaces

**"Connection timeout"**
- Check firewall/antivirus blocking port 587
- Try port 465 with `SMTP_SECURE=true`

---

## ✅ Success Checklist

- [ ] `npm install` completed
- [ ] Database migration ran successfully
- [ ] `.env.local` created with SMTP credentials
- [ ] Dev server running
- [ ] Signup creates user
- [ ] Verification email received
- [ ] Email link works
- [ ] Redirects to login

---

**🎉 Enjoy your new email verification system!**

Need help? Check `EMAIL_VERIFICATION_SETUP.md` for detailed troubleshooting.
