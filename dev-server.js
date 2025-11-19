#!/usr/bin/env node

/**
 * Development Server for API Routes
 * Serves the API endpoints locally during development
 * 
 * Usage: node dev-server.js
 */

import express from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import { fileURLToPath } from 'url';
import { dirname, join } from 'path';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

// Load environment variables from .env.local (project root)
dotenv.config({ path: join(__dirname, '.env.local') });

const app = express();
const PORT = 3001;

// Middleware
app.use(cors());
app.use(express.json());

// Import API handlers
async function loadApiHandlers() {
  try {
    const { default: customSignup } = await import('./api/custom-signup.js');
    const { default: sendVerificationEmail } = await import('./api/send-verification-email.js');
    const { default: verifyEmail } = await import('./api/verify-email.js');
    const { default: groqChat } = await import('./api/groq-chat.js');
    const { default: groqStream } = await import('./api/groq-stream.js');
    
    // API Routes
    app.post('/api/custom-signup', customSignup);
    app.post('/api/send-verification-email', sendVerificationEmail);
    app.post('/api/verify-email', verifyEmail);
    app.get('/api/verify-email', verifyEmail);
    app.post('/api/groq-chat', groqChat);
    app.post('/api/groq-stream', groqStream);
    
    console.log('✅ API handlers loaded successfully');
  } catch (error) {
    console.error('❌ Error loading API handlers:', error);
  }
}

// Health check
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', message: 'Development API server is running' });
});

// Start server
async function startServer() {
  await loadApiHandlers();
  
  app.listen(PORT, () => {
    console.log(`🚀 Development API server running on http://localhost:${PORT}`);
    console.log(`📧 Email verification endpoint: http://localhost:${PORT}/api/send-verification-email`);
    console.log('');
    console.log('💡 Now update your frontend to use this API server:');
    console.log('   Change fetch("/api/...") to fetch("http://localhost:3001/api/...")');
  });
}

startServer().catch(console.error);
