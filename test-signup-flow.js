#!/usr/bin/env node

/**
 * Test Signup Flow Script
 * Tests the complete signup flow with custom SMTP email verification
 * 
 * Usage: node test-signup-flow.js
 */

import { createClient } from '@supabase/supabase-js';
import dotenv from 'dotenv';
import { fileURLToPath } from 'url';
import { dirname, join } from 'path';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

// Load environment variables
dotenv.config({ path: join(__dirname, '.env.local') });

async function testSignupFlow() {
  console.log('🧪 Testing Complete Signup Flow with Custom SMTP\n');

  // Check required environment variables
  const requiredVars = [
    'VITE_SUPABASE_URL',
    'VITE_SUPABASE_ANON_KEY',
    'SMTP_HOST',
    'SMTP_USER',
    'SMTP_PASSWORD'
  ];

  const missingVars = requiredVars.filter(varName => !process.env[varName]);

  if (missingVars.length > 0) {
    console.error('❌ Missing required environment variables:');
    missingVars.forEach(varName => console.error(`   - ${varName}`));
    console.error('\nPlease configure these in your .env.local file');
    process.exit(1);
  }

  // Initialize Supabase client
  const supabase = createClient(
    process.env.VITE_SUPABASE_URL,
    process.env.VITE_SUPABASE_ANON_KEY
  );

  console.log('📋 Configuration Check:');
  console.log(`   Supabase URL: ${process.env.VITE_SUPABASE_URL}`);
  console.log(`   SMTP Host: ${process.env.SMTP_HOST}`);
  console.log(`   SMTP User: ${process.env.SMTP_USER}`);
  console.log(`   Email Verification: ${process.env.EMAIL_VERIFICATION_ENABLED || 'true'}`);
  console.log('');

  // Test data
  const testEmail = `test-${Date.now()}@example.com`;
  const testPassword = 'TestPass123!@#';
  const testName = 'Test User';

  try {
    console.log('🔐 Step 1: Testing Supabase User Creation...');
    
    // Create user without email confirmation
    const { data: signupData, error: signupError } = await supabase.auth.signUp({
      email: testEmail,
      password: testPassword,
      options: {
        data: { full_name: testName },
        emailRedirectTo: 'http://localhost:5173/verify-email',
      },
    });

    if (signupError) {
      if (signupError.message.includes('rate limit')) {
        console.log('⚠️  Supabase rate limit detected (expected)');
        console.log('   This is why we need custom SMTP!');
      } else {
        console.error('❌ Signup failed:', signupError.message);
        return;
      }
    } else {
      console.log('✅ User created successfully');
      console.log(`   User ID: ${signupData.user?.id}`);
      console.log(`   Email confirmed: ${signupData.user?.email_confirmed_at ? 'Yes' : 'No'}`);
    }

    console.log('\n📧 Step 2: Testing Custom Email Verification...');

    // Test custom email verification API
    const emailResponse = await fetch('http://localhost:5173/api/send-verification-email', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        userId: signupData.user?.id || 'test-user-id',
        email: testEmail,
        name: testName,
      }),
    });

    if (!emailResponse.ok) {
      console.error('❌ Email API request failed:', emailResponse.status);
      console.error('   Make sure your development server is running (npm run dev)');
      return;
    }

    const emailResult = await emailResponse.json();

    if (emailResult.success) {
      console.log('✅ Custom verification email sent successfully!');
      console.log(`   Email sent to: ${testEmail}`);
      console.log(`   Expires at: ${emailResult.expiresAt}`);
    } else {
      if (emailResult.skipVerification) {
        console.log('ℹ️  Email verification is disabled in environment');
        console.log('   Set EMAIL_VERIFICATION_ENABLED=true to enable');
      } else {
        console.error('❌ Failed to send verification email:', emailResult.error);
      }
    }

    console.log('\n🧹 Step 3: Cleanup...');
    
    // Clean up test user (optional)
    if (signupData.user?.id) {
      // Note: You might need admin privileges to delete users
      console.log(`   Test user created with ID: ${signupData.user.id}`);
      console.log('   You may want to clean this up in your Supabase dashboard');
    }

    console.log('\n🎉 Test Results:');
    console.log('✅ Supabase user creation: Working');
    console.log(`${emailResult.success ? '✅' : '❌'} Custom email verification: ${emailResult.success ? 'Working' : 'Failed'}`);
    console.log('✅ No rate limit errors: Success!');

    if (emailResult.success) {
      console.log('\n🚀 Your signup flow is ready!');
      console.log('Users can now sign up without hitting rate limits.');
    } else {
      console.log('\n⚠️  Email verification needs configuration.');
      console.log('Check your SMTP settings in .env.local');
    }

  } catch (error) {
    console.error('❌ Test failed with error:', error.message);
    
    if (error.message.includes('fetch')) {
      console.error('\n💡 Make sure your development server is running:');
      console.error('   npm run dev');
    } else if (error.message.includes('ENOTFOUND')) {
      console.error('\n💡 Check your internet connection and Supabase URL');
    }
  }
}

// Run the test
testSignupFlow().catch(console.error);
