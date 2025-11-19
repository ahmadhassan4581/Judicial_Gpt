// Test SMTP Configuration
import dotenv from 'dotenv';
import nodemailer from 'nodemailer';

// Load environment variables
dotenv.config({ path: '.env.local' });

// Override with the app password for testing
process.env.SMTP_PASSWORD = 'jxzzlxjutvdfthth';

console.log('🔍 Testing SMTP Configuration...');
console.log('📧 SMTP Host:', process.env.SMTP_HOST || 'NOT SET');
console.log('📧 SMTP Port:', process.env.SMTP_PORT || 'NOT SET');
console.log('📧 SMTP User:', process.env.SMTP_USER || 'NOT SET');
console.log('📧 SMTP Password:', process.env.SMTP_PASSWORD ? '***SET***' : 'NOT SET');
console.log('📧 Email Verification Enabled:', process.env.EMAIL_VERIFICATION_ENABLED || 'NOT SET');

// Test email configuration
const config = {
  host: process.env.SMTP_HOST || 'smtp.gmail.com',
  port: parseInt(process.env.SMTP_PORT || '587'),
  secure: process.env.SMTP_SECURE === 'true',
  auth: {
    user: process.env.SMTP_USER,
    pass: process.env.SMTP_PASSWORD,
  },
};

console.log('\n🔧 SMTP Config:', {
  host: config.host,
  port: config.port,
  secure: config.secure,
  user: config.auth.user,
  hasPassword: !!config.auth.pass
});

if (!config.auth.user || !config.auth.pass) {
  console.log('\n❌ SMTP credentials are missing!');
  console.log('Please check your .env.local file and ensure these variables are set:');
  console.log('- SMTP_HOST=smtp.gmail.com');
  console.log('- SMTP_PORT=587');
  console.log('- SMTP_USER=your-email@gmail.com');
  console.log('- SMTP_PASSWORD=your-app-password');
  console.log('- EMAIL_VERIFICATION_ENABLED=true');
  process.exit(1);
}

// Test connection
try {
  console.log('\n🔌 Testing SMTP connection...');
  const transporter = nodemailer.createTransport(config);
  
  const result = await transporter.verify();
  console.log('✅ SMTP connection successful!', result);
  
  // Send test email
  console.log('\n📤 Sending test email...');
  const info = await transporter.sendMail({
    from: `Judicial GPT <${config.auth.user}>`,
    to: 'jixewer263@chaineor.com',
    subject: '🧪 Test Email from Judicial GPT',
    html: `
      <h2>✅ SMTP Test Successful!</h2>
      <p>This is a test email to verify your SMTP configuration is working.</p>
      <p>Time: ${new Date().toISOString()}</p>
    `,
    text: `SMTP Test Successful! This is a test email sent at ${new Date().toISOString()}`
  });
  
  console.log('✅ Test email sent successfully!');
  console.log('📧 Message ID:', info.messageId);
  console.log('📧 Check your inbox at: jixewer263@chaineor.com');
  
} catch (error) {
  console.log('❌ SMTP test failed:', error.message);
  
  if (error.code === 'EAUTH') {
    console.log('\n🔑 Authentication failed. Please check:');
    console.log('1. Your email and password are correct');
    console.log('2. If using Gmail, you need an "App Password" not your regular password');
    console.log('3. Enable 2-factor authentication and generate an app password');
  } else if (error.code === 'ECONNECTION') {
    console.log('\n🌐 Connection failed. Please check:');
    console.log('1. Your internet connection');
    console.log('2. SMTP host and port are correct');
    console.log('3. Firewall is not blocking the connection');
  }
}
