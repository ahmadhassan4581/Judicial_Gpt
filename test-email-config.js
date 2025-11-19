#!/usr/bin/env node

/**
 * Email Configuration Test Script
 * Run this to test your SMTP configuration before testing signup
 * 
 * Usage: node test-email-config.js your-test-email@example.com
 */

import nodemailer from 'nodemailer';
import dotenv from 'dotenv';
import { fileURLToPath } from 'url';
import { dirname, join } from 'path';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

// Load environment variables
dotenv.config({ path: join(__dirname, '.env.local') });

async function testEmailConfig() {
  console.log('🔧 Testing Email Configuration...\n');

  // Check environment variables
  const requiredVars = ['SMTP_HOST', 'SMTP_USER', 'SMTP_PASSWORD'];
  const missingVars = requiredVars.filter(varName => !process.env[varName]);

  if (missingVars.length > 0) {
    console.error('❌ Missing required environment variables:');
    missingVars.forEach(varName => console.error(`   - ${varName}`));
    console.error('\nPlease configure these in your .env.local file');
    process.exit(1);
  }

  // Display configuration
  console.log('📋 SMTP Configuration:');
  console.log(`   Host: ${process.env.SMTP_HOST}`);
  console.log(`   Port: ${process.env.SMTP_PORT || '587'}`);
  console.log(`   User: ${process.env.SMTP_USER}`);
  console.log(`   Secure: ${process.env.SMTP_SECURE || 'false'}`);
  console.log('');

  // Create transporter
  const transporter = nodemailer.createTransport({
    host: process.env.SMTP_HOST,
    port: parseInt(process.env.SMTP_PORT || '587'),
    secure: process.env.SMTP_SECURE === 'true',
    auth: {
      user: process.env.SMTP_USER,
      pass: process.env.SMTP_PASSWORD,
    },
  });

  try {
    // Test connection
    console.log('🔗 Testing SMTP connection...');
    await transporter.verify();
    console.log('✅ SMTP connection successful!\n');

    // Send test email if recipient provided
    const testEmail = process.argv[2];
    if (testEmail) {
      console.log(`📧 Sending test email to ${testEmail}...`);
      
      const info = await transporter.sendMail({
        from: `"${process.env.SMTP_FROM_NAME || 'Judicial GPT'}" <${process.env.SMTP_FROM_EMAIL || process.env.SMTP_USER}>`,
        to: testEmail,
        subject: '✅ Email Configuration Test - Judicial GPT',
        html: `
          <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
            <h2 style="color: #2563eb;">🎉 Email Configuration Test Successful!</h2>
            <p>Your SMTP configuration is working correctly.</p>
            <p><strong>Configuration Details:</strong></p>
            <ul>
              <li>Host: ${process.env.SMTP_HOST}</li>
              <li>Port: ${process.env.SMTP_PORT || '587'}</li>
              <li>User: ${process.env.SMTP_USER}</li>
            </ul>
            <p>You can now test user signup with email confirmation in your application.</p>
            <hr>
            <p style="color: #666; font-size: 12px;">
              This is a test email from Judicial GPT email configuration test.
            </p>
          </div>
        `,
        text: `
Email Configuration Test Successful!

Your SMTP configuration is working correctly.

Configuration Details:
- Host: ${process.env.SMTP_HOST}
- Port: ${process.env.SMTP_PORT || '587'}
- User: ${process.env.SMTP_USER}

You can now test user signup with email confirmation in your application.
        `
      });

      console.log('✅ Test email sent successfully!');
      console.log(`   Message ID: ${info.messageId}`);
      if (info.preview) {
        console.log(`   Preview URL: ${info.preview}`);
      }
    } else {
      console.log('💡 To send a test email, run:');
      console.log('   node test-email-config.js your-email@example.com');
    }

    console.log('\n🎉 Email configuration is ready!');
    console.log('You can now test user signup with email confirmation.');

  } catch (error) {
    console.error('❌ Email configuration test failed:');
    console.error(`   Error: ${error.message}`);
    
    if (error.code === 'EAUTH') {
      console.error('\n💡 Authentication failed. Check:');
      console.error('   - SMTP username and password are correct');
      console.error('   - If using Gmail, use an App Password (not your regular password)');
      console.error('   - 2-Factor Authentication is enabled for Gmail');
    } else if (error.code === 'ECONNECTION') {
      console.error('\n💡 Connection failed. Check:');
      console.error('   - SMTP host and port are correct');
      console.error('   - Your internet connection');
      console.error('   - Firewall settings');
    }
    
    process.exit(1);
  }
}

// Run the test
testEmailConfig().catch(console.error);
