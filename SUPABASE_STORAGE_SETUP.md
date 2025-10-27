# Supabase Storage Setup for Profile Images

This guide will help you configure Supabase Storage with proper Row Level Security (RLS) policies to fix the "new row violates row-level security policy" error.

## Step 1: Create Storage Bucket

1. Go to your Supabase Dashboard
2. Navigate to **Storage** in the left sidebar
3. Click **New Bucket**
4. Set the following:
   - **Name**: `profile-images`
   - **Public**: ✅ (checked)
   - **File size limit**: 5MB
   - **Allowed MIME types**: `image/jpeg,image/png,image/webp`

## Step 2: Configure RLS Policies

### Policy 1: Allow authenticated users to upload their own images

```sql
CREATE POLICY "Users can upload their own profile images" ON storage.objects
FOR INSERT WITH CHECK (
  bucket_id = 'profile-images' AND 
  auth.uid()::text = (storage.foldername(name))[1]
);
```

### Policy 2: Allow authenticated users to update their own images

```sql
CREATE POLICY "Users can update their own profile images" ON storage.objects
FOR UPDATE USING (
  bucket_id = 'profile-images' AND 
  auth.uid()::text = (storage.foldername(name))[1]
) WITH CHECK (
  bucket_id = 'profile-images' AND 
  auth.uid()::text = (storage.foldername(name))[1]
);
```

### Policy 3: Allow authenticated users to delete their own images

```sql
CREATE POLICY "Users can delete their own profile images" ON storage.objects
FOR DELETE USING (
  bucket_id = 'profile-images' AND 
  auth.uid()::text = (storage.foldername(name))[1]
);
```

### Policy 4: Allow public read access to all profile images

```sql
CREATE POLICY "Public read access for profile images" ON storage.objects
FOR SELECT USING (bucket_id = 'profile-images');
```

## Step 3: Apply Policies via Supabase Dashboard

1. Go to **Storage** → **Policies** in your Supabase Dashboard
2. Click **New Policy** for each policy above
3. Select the appropriate operation (INSERT, UPDATE, DELETE, SELECT)
4. Copy and paste the SQL policy code
5. Click **Save**

## Step 4: Verify Setup

1. Ensure RLS is enabled on the `storage.objects` table
2. Test the profile image upload functionality
3. Check that files are stored in user-specific folders (e.g., `user-id/filename.jpg`)

## File Structure

With these policies, profile images will be stored as:
```
profile-images/
├── user-uuid-1/
│   ├── user-uuid-1-timestamp1.jpg
│   └── user-uuid-1-timestamp2.png
└── user-uuid-2/
    └── user-uuid-2-timestamp1.webp
```

## Troubleshooting

- **Error: "new row violates row-level security policy"**
  - Ensure all 4 policies are created and active
  - Verify the user is authenticated before upload
  - Check that the file path starts with the user's UUID

- **Error: "Bucket not found"**
  - Create the `profile-images` bucket as described in Step 1
  - Ensure the bucket name matches exactly

- **Error: "File too large"**
  - Check the bucket's file size limit (should be 5MB)
  - Verify image compression is working properly

After completing these steps, the profile image upload functionality should work without RLS policy violations.