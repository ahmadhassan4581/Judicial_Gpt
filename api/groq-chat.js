/**
 * Secure Groq API Proxy - Serverless Function
 * This function acts as a secure backend proxy to hide the Groq API key from the client
 * 
 * Security Features:
 * - API key stored server-side only
 * - Rate limiting per IP
 * - Request validation
 * - Error sanitization
 * - CORS restrictions
 */

// Rate limiting: Simple in-memory store (use Redis/Upstash for production)
const rateLimitStore = new Map();
const RATE_LIMIT_WINDOW = 60000; // 1 minute
const MAX_REQUESTS_PER_WINDOW = 20; // 20 requests per minute

/**
 * Rate limiter middleware
 */
function checkRateLimit(identifier) {
  const now = Date.now();
  const userRequests = rateLimitStore.get(identifier) || [];
  
  // Remove old requests outside the window
  const recentRequests = userRequests.filter(time => now - time < RATE_LIMIT_WINDOW);
  
  if (recentRequests.length >= MAX_REQUESTS_PER_WINDOW) {
    return false;
  }
  
  recentRequests.push(now);
  rateLimitStore.set(identifier, recentRequests);
  
  return true;
}

/**
 * Validate request body
 */
function validateRequest(body) {
  if (!body || typeof body !== 'object') {
    return { valid: false, error: 'Invalid request body' };
  }
  
  const { messages, model, temperature, max_completion_tokens } = body;
  
  // Validate messages
  if (!Array.isArray(messages) || messages.length === 0) {
    return { valid: false, error: 'Messages array is required and must not be empty' };
  }
  
  // Validate each message
  for (const msg of messages) {
    if (!msg.role || !msg.content) {
      return { valid: false, error: 'Each message must have role and content' };
    }
    if (!['user', 'assistant', 'system'].includes(msg.role)) {
      return { valid: false, error: 'Invalid message role' };
    }
    if (typeof msg.content !== 'string') {
      return { valid: false, error: 'Message content must be a string' };
    }
  }
  
  // Validate optional parameters
  if (temperature !== undefined && (typeof temperature !== 'number' || temperature < 0 || temperature > 2)) {
    return { valid: false, error: 'Temperature must be a number between 0 and 2' };
  }
  
  if (max_completion_tokens !== undefined && (typeof max_completion_tokens !== 'number' || max_completion_tokens < 1)) {
    return { valid: false, error: 'max_completion_tokens must be a positive number' };
  }
  
  return { valid: true };
}

/**
 * Sanitize error messages to prevent information leakage
 */
function sanitizeError(error) {
  // Never expose internal errors or API keys in production
  if (process.env.NODE_ENV === 'production') {
    return 'An error occurred while processing your request. Please try again.';
  }
  
  // In development, provide more details but still sanitize
  const message = error.message || 'Unknown error';
  // Remove any potential API keys or tokens from error messages
  return message.replace(/Bearer\s+[\w-]+/gi, 'Bearer [REDACTED]')
                .replace(/api[_-]?key[:\s=]+[\w-]+/gi, 'api_key=[REDACTED]');
}

/**
 * Main handler function
 */
export default async function handler(req, res) {
  // Security headers
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('X-Frame-Options', 'DENY');
  res.setHeader('X-XSS-Protection', '1; mode=block');
  
  // Only allow POST requests
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }
  
  // CORS - Only allow requests from your domain in production
  const origin = req.headers.origin;
  const allowedOrigins = process.env.ALLOWED_ORIGINS 
    ? process.env.ALLOWED_ORIGINS.split(',')
    : ['http://localhost:5173', 'http://localhost:3000']; // Development defaults
  
  if (process.env.NODE_ENV === 'production') {
    if (!origin || !allowedOrigins.includes(origin)) {
      return res.status(403).json({ error: 'Forbidden' });
    }
    res.setHeader('Access-Control-Allow-Origin', origin);
  } else {
    res.setHeader('Access-Control-Allow-Origin', origin || '*');
  }
  
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
  res.setHeader('Access-Control-Max-Age', '86400');
  
  // Handle preflight
  if (req.method === 'OPTIONS') {
    return res.status(200).end();
  }
  
  try {
    // Check for API key (server-side only)
    const groqApiKey = process.env.GROQ_API_KEY;
    
    if (!groqApiKey) {
      console.error('GROQ_API_KEY is not configured');
      return res.status(500).json({ error: 'Service configuration error' });
    }
    
    // Rate limiting by IP
    const identifier = req.headers['x-forwarded-for'] || req.socket.remoteAddress || 'unknown';
    
    if (!checkRateLimit(identifier)) {
      return res.status(429).json({ 
        error: 'Rate limit exceeded. Please try again later.',
        retryAfter: RATE_LIMIT_WINDOW / 1000
      });
    }
    
    // Validate request body
    const validation = validateRequest(req.body);
    if (!validation.valid) {
      return res.status(400).json({ error: validation.error });
    }
    
    const { messages, model = 'openai/gpt-oss-120b', temperature = 1, max_completion_tokens = 12000, top_p = 1, stream = false } = req.body;
    
    // Prepare Groq API request
    const groqResponse = await fetch('https://api.groq.com/openai/v1/chat/completions', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${groqApiKey}`
      },
      body: JSON.stringify({
        model,
        messages,
        temperature,
        top_p,
        max_completion_tokens,
        stream
      })
    });
    
    if (!groqResponse.ok) {
      const errorText = await groqResponse.text();
      console.error('Groq API error:', groqResponse.status, errorText);
      
      // Return sanitized error
      return res.status(groqResponse.status).json({ 
        error: sanitizeError(new Error(`Groq API error: ${groqResponse.status}`))
      });
    }
    
    const data = await groqResponse.json();
    
    // Return response
    return res.status(200).json(data);
    
  } catch (error) {
    console.error('Error in Groq proxy:', error);
    return res.status(500).json({ 
      error: sanitizeError(error)
    });
  }
}
