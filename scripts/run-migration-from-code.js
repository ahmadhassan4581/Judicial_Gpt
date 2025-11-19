// Run SQL Migration from Code
// Use this if you can't access Supabase SQL Editor

import { createClient } from '@supabase/supabase-js'
import dotenv from 'dotenv'
import { readFileSync } from 'fs'
import { fileURLToPath } from 'url'
import { dirname, join } from 'path'

const __filename = fileURLToPath(import.meta.url)
const __dirname = dirname(__filename)

// Load environment variables
dotenv.config({ path: join(__dirname, '../.env.local') })

const supabaseUrl = process.env.VITE_SUPABASE_URL || process.env.SUPABASE_URL
const supabaseServiceKey = process.env.SUPABASE_SERVICE_ROLE_KEY

console.log('\n🔄 SQL Migration Runner\n')
console.log('=' .repeat(50))

// Validate credentials
if (!supabaseUrl) {
  console.error('❌ Missing SUPABASE_URL in .env.local')
  process.exit(1)
}

if (!supabaseServiceKey) {
  console.error('❌ Missing SUPABASE_SERVICE_ROLE_KEY in .env.local')
  console.log('\n💡 To run migrations, you need the service role key:')
  console.log('   1. Go to Supabase Dashboard → Settings → API')
  console.log('   2. Copy the "service_role" key (NOT anon key)')
  console.log('   3. Add to .env.local as SUPABASE_SERVICE_ROLE_KEY')
  console.log('\n⚠️  WARNING: Keep service role key secret!')
  process.exit(1)
}

// Initialize Supabase with service role (bypasses RLS)
const supabase = createClient(supabaseUrl, supabaseServiceKey, {
  auth: {
    persistSession: false,
    autoRefreshToken: false
  }
})

// Function to execute raw SQL (requires custom function in Supabase)
async function executeSQLFile(filePath) {
  try {
    console.log(`\n📄 Reading SQL file: ${filePath}`)
    const sql = readFileSync(filePath, 'utf8')
    
    console.log('🚀 Executing SQL...\n')
    
    // Split SQL into individual statements
    const statements = sql
      .split(';')
      .map(s => s.trim())
      .filter(s => s.length > 0 && !s.startsWith('--'))
    
    console.log(`Found ${statements.length} SQL statements\n`)
    
    let successCount = 0
    let errorCount = 0
    
    for (let i = 0; i < statements.length; i++) {
      const statement = statements[i]
      
      // Skip comments and DO blocks (they need special handling)
      if (statement.startsWith('DO $$') || statement.startsWith('--')) {
        console.log(`⏭️  Skipping statement ${i + 1} (DO block or comment)`)
        continue
      }
      
      console.log(`\n[${i + 1}/${statements.length}] Executing...`)
      console.log(statement.substring(0, 100) + '...')
      
      try {
        // Use Supabase's raw SQL execution
        const { data, error } = await supabase.rpc('exec_sql', { 
          sql_query: statement + ';' 
        })
        
        if (error) {
          throw error
        }
        
        console.log('✅ Success')
        successCount++
      } catch (error) {
        console.error('❌ Error:', error.message)
        errorCount++
        
        // Ask user if they want to continue
        if (errorCount > 3) {
          console.error('\n⚠️  Too many errors, stopping execution')
          break
        }
      }
    }
    
    console.log('\n' + '='.repeat(50))
    console.log('\n📊 Migration Summary:')
    console.log(`   ✅ Successful: ${successCount}`)
    console.log(`   ❌ Errors: ${errorCount}`)
    console.log('\n' + '='.repeat(50) + '\n')
    
    if (errorCount === 0) {
      console.log('🎉 Migration completed successfully!\n')
    } else {
      console.log('⚠️  Migration completed with errors')
      console.log('   Check the errors above and retry if needed\n')
    }
    
  } catch (error) {
    console.error('\n❌ Fatal error:', error.message)
    console.log('\n💡 Alternative approach:')
    console.log('   1. Use Supabase CLI: supabase db push')
    console.log('   2. Copy SQL to Supabase Dashboard SQL Editor')
    console.log('   3. Use a PostgreSQL client (DBeaver, pgAdmin)')
    process.exit(1)
  }
}

// NOTE: This script requires a custom SQL function in your database
console.log('\n⚠️  IMPORTANT: This script requires a custom function')
console.log('Run this SQL in Supabase SQL Editor first:\n')
console.log(`
CREATE OR REPLACE FUNCTION exec_sql(sql_query text)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  result json;
BEGIN
  EXECUTE sql_query;
  RETURN json_build_object('success', true);
EXCEPTION
  WHEN OTHERS THEN
    RETURN json_build_object('success', false, 'error', SQLERRM);
END;
$$;
`)
console.log('\nPress Ctrl+C to cancel, or Enter to continue...\n')

// Wait for user confirmation
process.stdin.once('data', async () => {
  try {
    // Check if exec_sql function exists
    const { data, error } = await supabase.rpc('exec_sql', { 
      sql_query: 'SELECT 1' 
    })
    
    if (error && error.message.includes('function') && error.message.includes('does not exist')) {
      console.error('\n❌ Function exec_sql does not exist')
      console.log('Please create it using the SQL above first')
      process.exit(1)
    }
    
    // Run the migration
    await executeSQLFile(join(__dirname, '../admin_system_settings_migration.sql'))
    
  } catch (error) {
    console.error('Error:', error.message)
    process.exit(1)
  }
})
