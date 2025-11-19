// Create Admin User Profile Script
// Run this if you can't access auth.users in SQL Editor

import { createClient } from '@supabase/supabase-js'
import dotenv from 'dotenv'
import { fileURLToPath } from 'url'
import { dirname, join } from 'path'

const __filename = fileURLToPath(import.meta.url)
const __dirname = dirname(__filename)

// Load environment variables
dotenv.config({ path: join(__dirname, '../.env.local') })

const supabaseUrl = process.env.VITE_SUPABASE_URL || process.env.SUPABASE_URL
const supabaseServiceKey = process.env.SUPABASE_SERVICE_ROLE_KEY

console.log('\n🔐 Admin User Creation Tool\n')
console.log('=' .repeat(50))

// Check credentials
if (!supabaseUrl) {
  console.error('❌ Missing SUPABASE_URL in .env.local')
  process.exit(1)
}

if (!supabaseServiceKey) {
  console.error('❌ Missing SUPABASE_SERVICE_ROLE_KEY in .env.local')
  console.log('\n💡 To create admin users, you need the service role key:')
  console.log('   1. Go to Supabase Dashboard → Settings → API')
  console.log('   2. Copy the "service_role" key')
  console.log('   3. Add to .env.local as SUPABASE_SERVICE_ROLE_KEY')
  process.exit(1)
}

// Initialize Supabase with service role (bypasses RLS)
const supabase = createClient(supabaseUrl, supabaseServiceKey, {
  auth: {
    persistSession: false,
    autoRefreshToken: false
  }
})

async function createAdminUser(email, name) {
  try {
    console.log(`\n📧 Looking for user: ${email}`)
    
    // Find user by email
    const { data: users, error: userError } = await supabase.auth.admin.listUsers()
    
    if (userError) {
      throw new Error('Failed to list users: ' + userError.message)
    }
    
    const user = users.users.find(u => u.email === email)
    
    if (!user) {
      console.error(`❌ User not found with email: ${email}`)
      console.log('\n💡 User must sign up first before becoming admin')
      console.log('   1. Have the user sign up through your app')
      console.log('   2. Then run this script again')
      return
    }
    
    console.log(`✅ Found user: ${user.id}`)
    console.log(`   Email: ${user.email}`)
    console.log(`   Created: ${user.created_at}`)
    
    // Check if user_profiles table exists
    const { error: tableCheck } = await supabase
      .from('user_profiles')
      .select('id')
      .limit(1)
    
    if (tableCheck && tableCheck.code === '42P01') {
      console.error('\n❌ Table "user_profiles" does not exist')
      console.log('   Run create_user_profiles_table.sql first')
      return
    }
    
    // Create or update admin profile
    console.log('\n🔄 Creating/updating admin profile...')
    
    const { data, error } = await supabase
      .from('user_profiles')
      .upsert({
        id: user.id,
        email: user.email,
        name: name,
        role: 'admin',
        email_verified: true,
        created_at: new Date().toISOString(),
        updated_at: new Date().toISOString()
      }, {
        onConflict: 'id'
      })
      .select()
    
    if (error) {
      throw new Error('Failed to create profile: ' + error.message)
    }
    
    console.log('\n✅ Admin profile created successfully!')
    console.log('\n📋 Profile Details:')
    console.log(`   ID: ${user.id}`)
    console.log(`   Email: ${email}`)
    console.log(`   Name: ${name}`)
    console.log(`   Role: admin`)
    console.log(`   Email Verified: true`)
    
    // Verify
    const { data: profile } = await supabase
      .from('user_profiles')
      .select('*')
      .eq('id', user.id)
      .single()
    
    if (profile && profile.role === 'admin') {
      console.log('\n🎉 Verification successful! User is now an admin.')
      console.log('\n⚙️ Next Steps:')
      console.log('   1. Have the user refresh their browser')
      console.log('   2. They should now see admin features')
      console.log('   3. System Settings should load correctly')
    } else {
      console.log('\n⚠️ Profile created but verification failed')
      console.log('   Please check the database manually')
    }
    
  } catch (error) {
    console.error('\n❌ Error:', error.message)
    process.exit(1)
  }
}

// Configuration - CHANGE THESE VALUES
const ADMIN_EMAIL = 'ahmadhassand581947@gmail.com'
const ADMIN_NAME = 'Ahmad Hassan'

// Run the script
console.log('\n📝 Configuration:')
console.log(`   Email: ${ADMIN_EMAIL}`)
console.log(`   Name: ${ADMIN_NAME}`)
console.log('\n' + '='.repeat(50))

createAdminUser(ADMIN_EMAIL, ADMIN_NAME)
