# Security Guidelines

## Overview
This document outlines the security measures implemented in the Judicial GPT application to protect sensitive data and API keys.

## Environment Variables Protection

### ✅ What We've Implemented

1. **Git Ignore Protection**
   - All `.env*` files are excluded from version control
   - API keys and secrets never get committed to the repository

2. **Secure Configuration**
   - Environment variables are validated at startup
   - Missing variables throw generic errors in production
   - Actual values are never logged or exposed

3. **Production Safety**
   - Console logs with sensitive data only appear in development
   - Production builds show user-friendly error messages
   - No API keys or URLs are exposed in browser console

4. **Security Headers**
   - Content Security Policy (CSP) restricts resource loading
   - Strict Transport Security (HSTS) enforces HTTPS
   - X-Frame-Options prevents clickjacking
   - X-Content-Type-Options prevents MIME sniffing

## Vercel Deployment

### Setting Environment Variables in Vercel

1. Go to your Vercel project dashboard
2. Navigate to **Settings** → **Environment Variables**
3. Add each variable individually:
   - `VITE_SUPABASE_URL`
   - `VITE_SUPABASE_ANON_KEY`
   - `VITE_GROQ_API_KEY`
   - `VITE_IMAGE_OCR_API_URL`
   - `VITE_VOICE_API_URL`
   - `VITE_WEB_SEARCH_API_URL`

4. Select the appropriate environment (Production, Preview, Development)
5. Click **Save**
6. Redeploy your application

### ⚠️ Important Notes

- **Never** hardcode API keys in your source code
- **Never** commit `.env.local` to Git
- **Always** use Vercel's environment variable settings for deployment
- **Rotate** API keys immediately if they are accidentally exposed

## API Key Security

### Supabase
- The anon key is safe to expose in frontend (it has Row Level Security)
- However, we still protect it from unnecessary exposure
- Never expose the service_role key in frontend code

### Groq API
- This key must remain secret
- It's only used in API calls, never exposed to users
- Rotate immediately if compromised

### Backend Services (OCR, Voice, Web Search)
- These URLs point to your backend services
- Ensure your backend has proper authentication
- Use ngrok authentication or API keys for additional security

## Error Handling

### Production Errors
- Generic error messages: "Service unavailable" or "Configuration error"
- No stack traces or sensitive details exposed
- Errors are logged server-side only

### Development Errors
- Detailed error messages for debugging
- Console logs show what's missing
- Stack traces available for troubleshooting

## Best Practices

1. **Regular Key Rotation**
   - Rotate API keys every 90 days
   - Update in Vercel environment variables
   - Redeploy after rotation

2. **Access Control**
   - Limit who has access to Vercel project settings
   - Use Vercel team permissions appropriately
   - Enable 2FA on all accounts

3. **Monitoring**
   - Monitor API usage for unusual patterns
   - Set up alerts for failed authentication attempts
   - Review Vercel logs regularly

4. **Incident Response**
   - If a key is exposed, rotate it immediately
   - Check logs for unauthorized usage
   - Update all deployment environments

## Testing Security

### Check for Exposed Secrets
```bash
# Search for potential secrets in code
git grep -i "api.*key"
git grep -i "secret"
git grep -i "password"
```

### Verify .gitignore
```bash
# Ensure .env.local is ignored
git check-ignore .env.local
# Should output: .env.local
```

### Test Production Build
```bash
# Build and check for exposed secrets
npm run build
# Check dist folder - should not contain any .env files
```

## Contact

If you discover a security vulnerability, please contact the development team immediately.

**Do not** create public GitHub issues for security vulnerabilities.
