# Supabase Security - Understanding Exposed Headers

## ⚠️ Important: This is NOT a Vulnerability

If you see `apikey` and `authorization` headers in your browser's Network tab when making requests to Supabase, **this is expected and secure behavior**.

---

## 🔍 Why Headers are Visible

### 1. **Supabase ANON Key (`apikey` header)**

**What it is:**
- The Supabase anonymous key that identifies your project
- Visible in all client-side requests to Supabase

**Is it safe?**
✅ **YES** - This is designed to be public and is safe to expose because:
- It's protected by **Row Level Security (RLS)** policies in your database
- It only allows operations that your RLS policies permit
- Without proper RLS policies, users can only access data you've explicitly allowed
- This is how Supabase is designed to work

**What protects your data:**
- Row Level Security (RLS) policies on your tables
- Proper authentication checks
- Database-level permissions

### 2. **JWT Token (`authorization` header)**

**What it is:**
- A JSON Web Token that proves the user is authenticated
- Contains user ID and metadata
- Signed by Supabase (cannot be forged)

**Is it safe?**
✅ **YES** - This is standard authentication because:
- JWT tokens are meant to be in headers (this is how auth works)
- They are signed and cannot be tampered with
- They expire automatically (short-lived)
- They only work for the authenticated user

---

## 🛡️ How Your Data is Protected

### 1. **Row Level Security (RLS)**

Your Supabase tables should have RLS policies like:

```sql
-- Example: Users can only see their own conversations
CREATE POLICY "Users can view own conversations"
ON conversations
FOR SELECT
USING (auth.uid() = user_id);

-- Example: Users can only insert their own messages
CREATE POLICY "Users can insert own messages"
ON messages
FOR INSERT
WITH CHECK (auth.uid() = (
  SELECT user_id FROM conversations WHERE id = conversation_id
));
```

### 2. **Authentication Checks**

Every request is validated:
1. JWT token is verified by Supabase
2. User identity is extracted from token
3. RLS policies are applied
4. Only authorized data is returned

---

## ✅ Verify Your Security

### Check RLS is Enabled

Run this in your Supabase SQL Editor:

```sql
-- Check if RLS is enabled on your tables
SELECT schemaname, tablename, rowsecurity
FROM pg_tables
WHERE schemaname = 'public'
AND tablename IN ('conversations', 'messages', 'user_profiles');
```

**Expected result:** `rowsecurity` should be `true` for all tables

### Check RLS Policies Exist

```sql
-- List all RLS policies
SELECT schemaname, tablename, policyname, cmd, qual
FROM pg_policies
WHERE schemaname = 'public';
```

**Expected result:** You should see policies for SELECT, INSERT, UPDATE, DELETE

---

## 🚨 Real Security Concerns (What to Actually Worry About)

### ❌ **DO Worry About:**

1. **Service Role Key Exposure**
   - If you see `service_role` key in frontend → **CRITICAL ISSUE**
   - This key bypasses all RLS policies
   - Should ONLY be used in backend/server code

2. **Missing RLS Policies**
   - Tables without RLS are accessible to everyone
   - Always enable RLS on all tables

3. **Weak RLS Policies**
   - Policies that allow too much access
   - Example: `USING (true)` allows everyone

4. **Hardcoded Secrets in Code**
   - API keys in source code
   - Committed to Git repository

### ✅ **DON'T Worry About:**

1. **Supabase Anon Key in Headers**
   - This is public by design
   - Protected by RLS

2. **JWT Token in Headers**
   - This is how authentication works
   - Standard and secure

3. **Supabase URL Visible**
   - Your project URL is meant to be public
   - Protected by authentication and RLS

---

## 🔒 Additional Security Measures

### 1. **Enable RLS on All Tables**

```sql
-- Enable RLS on a table
ALTER TABLE conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;
```

### 2. **Create Strict RLS Policies**

```sql
-- Example: Strict conversation access
CREATE POLICY "Users access own conversations only"
ON conversations
FOR ALL
USING (auth.uid() = user_id)
WITH CHECK (auth.uid() = user_id);
```

### 3. **Use Supabase Auth Helpers**

Already implemented in your code:
```javascript
// This automatically handles secure token management
const { data: { user } } = await supabase.auth.getUser();
```

### 4. **Short Token Expiration**

Configure in Supabase Dashboard:
- Go to Authentication → Settings
- Set JWT expiry to 1 hour (3600 seconds)
- Enable automatic token refresh

---

## 📊 Security Checklist

- [x] Supabase anon key is public (this is correct)
- [x] JWT tokens in headers (this is correct)
- [ ] **Verify RLS is enabled on all tables**
- [ ] **Verify RLS policies are restrictive**
- [ ] **Service role key is NOT in frontend**
- [ ] **Environment variables are in Vercel, not Git**
- [ ] **Token expiration is set to 1 hour**
- [ ] **HTTPS is enforced (Vercel does this automatically)**

---

## 🎯 Conclusion

**The headers you see in the Network tab are NOT a security vulnerability.**

This is how Supabase (and most modern web applications) work:
- Frontend sends anon key + JWT token
- Backend verifies token and applies RLS
- Only authorized data is returned

**Your real security comes from:**
1. ✅ Row Level Security (RLS) policies
2. ✅ Proper authentication
3. ✅ Not exposing service_role key
4. ✅ Environment variables in Vercel

---

## 📚 Learn More

- [Supabase RLS Documentation](https://supabase.com/docs/guides/auth/row-level-security)
- [Understanding JWT Tokens](https://jwt.io/introduction)
- [Supabase Security Best Practices](https://supabase.com/docs/guides/platform/security)
