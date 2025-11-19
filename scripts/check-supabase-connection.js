// Check Supabase Connection Script
// This script helps diagnose connectivity issues with Supabase

import { createClient } from '@supabase/supabase-js'
import dotenv from 'dotenv'
import { fileURLToPath } from 'url'
import { dirname, join } from 'path'

const __filename = fileURLToPath(import.meta.url)
const __dirname = dirname(__filename)

// Load environment variables
dotenv.config({ path: join(__dirname, '../.env.local') })

const supabaseUrl = process.env.VITE_SUPABASE_URL
const supabaseAnonKey = process.env.VITE_SUPABASE_ANON_KEY

console.log('\n🔍 Supabase Connection Diagnostics\n')
console.log('='  .repeat(50))

// Check 1: Environment variables
console.log('\n📋 Step 1: Checking environment variables...')
if (!supabaseUrl || !supabaseAnonKey) {
  console.error('❌ Missing Supabase credentials in .env.local')
  console.log('   VITE_SUPABASE_URL:', supabaseUrl ? '✓ Found' : '✗ Missing')
  console.log('   VITE_SUPABASE_ANON_KEY:', supabaseAnonKey ? '✓ Found' : '✗ Missing')
  process.exit(1)
}
console.log('✅ Environment variables found')
console.log('   URL:', supabaseUrl.substring(0, 30) + '...')

// Check 2: Basic network connectivity
console.log('\n🌐 Step 2: Testing network connectivity...')
try {
  const response = await fetch(supabaseUrl)
  console.log('✅ Can reach Supabase URL')
  console.log('   Status:', response.status, response.statusText)
} catch (error) {
  console.error('❌ Cannot reach Supabase URL')
  console.error('   Error:', error.message)
  console.log('\n💡 Possible causes:')
  console.log('   - Your network/VPN is blocking Supabase')
  console.log('   - Supabase project is paused')
  console.log('   - Firewall restrictions')
  console.log('\nSee SUPABASE_CONNECTION_TROUBLESHOOTING.md for solutions')
  process.exit(1)
}

// Check 3: Supabase client initialization
console.log('\n🔌 Step 3: Initializing Supabase client...')
let supabase
try {
  supabase = createClient(supabaseUrl, supabaseAnonKey, {
    auth: {
      persistSession: false
    }
  })
  console.log('✅ Supabase client initialized')
} catch (error) {
  console.error('❌ Failed to initialize Supabase client')
  console.error('   Error:', error.message)
  process.exit(1)
}

// Check 4: Test database query
console.log('\n💾 Step 4: Testing database connection...')
try {
  const { data, error } = await supabase
    .from('user_profiles')
    .select('id')
    .limit(1)
  
  if (error) {
    if (error.code === '42P01') {
      console.log('⚠️  Table "user_profiles" does not exist')
      console.log('   This is normal if you haven\'t run migrations yet')
      console.log('   Run: admin_system_settings_migration.sql')
    } else {
      throw error
    }
  } else {
    console.log('✅ Database connection successful')
    console.log('   Table "user_profiles" is accessible')
  }
} catch (error) {
  console.error('❌ Database query failed')
  console.error('   Error:', error.message)
  console.log('\n💡 This usually means:')
  console.log('   - Your Supabase project is paused (check dashboard)')
  console.log('   - RLS policies are blocking access')
  console.log('   - Table doesn\'t exist yet')
}

// Check 5: Test auth functionality
console.log('\n🔐 Step 5: Testing auth connection...')
try {
  const { data, error } = await supabase.auth.getSession()
  
  if (error) {
    console.error('⚠️  Auth check failed:', error.message)
  } else {
    console.log('✅ Auth system is responsive')
    console.log('   Current session:', data.session ? 'Active' : 'No active session (normal)')
  }
} catch (error) {
  console.error('❌ Auth connection failed')
  console.error('   Error:', error.message)
}

// Final summary
console.log('\n' + '='.repeat(50))
console.log('\n✨ Diagnostics Complete!\n')
console.log('If you see "Failed to fetch" errors in Supabase Dashboard:')
console.log('1. Check if project is paused (Dashboard → Settings)')
console.log('2. Try in incognito/private browsing mode')
console.log('3. Disable VPN temporarily')
console.log('4. Clear browser cache')
console.log('\nFor detailed troubleshooting, see:')
console.log('   SUPABASE_CONNECTION_TROUBLESHOOTING.md')
console.log('\n' + '='.repeat(50) + '\n')
