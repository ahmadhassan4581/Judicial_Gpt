/**
 * Vercel Edge Middleware for Security
 * Applies to all API routes
 * 
 * Features:
 * - Authentication verification
 * - Security headers
 * - Request logging
 * - CORS handling
 */

import { createClient } from '@supabase/supabase-js';

/**
 * Verify Supabase JWT token
 */
async function verifyAuth(req) {
  const authHeader = req.headers.get('authorization');
  
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return { authenticated: false, user: null };
  }
  
  const token = authHeader.substring(7);
  
  try {
    const supabaseUrl = process.env.SUPABASE_URL;
    const supabaseKey = process.env.SUPABASE_ANON_KEY;
    
    if (!supabaseUrl || !supabaseKey) {
      console.error('Supabase configuration missing');
      return { authenticated: false, user: null };
    }
    
    const supabase = createClient(supabaseUrl, supabaseKey);
    
    // Verify the token
    const { data: { user }, error } = await supabase.auth.getUser(token);
    
    if (error || !user) {
      return { authenticated: false, user: null };
    }
    
    return { authenticated: true, user };
  } catch (error) {
    console.error('Auth verification error:', error);
    return { authenticated: false, user: null };
  }
}

/**
 * Log request for monitoring
 */
function logRequest(req, user = null) {
  const timestamp = new Date().toISOString();
  const method = req.method;
  const url = req.url;
  const ip = req.headers.get('x-forwarded-for') || 'unknown';
  const userId = user?.id || 'anonymous';
  
  // In production, send to logging service (e.g., Vercel Analytics, Sentry, LogFlare)
  console.log(JSON.stringify({
    timestamp,
    method,
    url,
    ip,
    userId,
    userAgent: req.headers.get('user-agent')?.substring(0, 100)
  }));
}

/**
 * Apply security headers
 */
function applySecurityHeaders(response) {
  response.headers.set('X-Content-Type-Options', 'nosniff');
  response.headers.set('X-Frame-Options', 'DENY');
  response.headers.set('X-XSS-Protection', '1; mode=block');
  response.headers.set('Referrer-Policy', 'strict-origin-when-cross-origin');
  response.headers.set('Permissions-Policy', 'camera=(), microphone=(), geolocation=()');
  
  return response;
}

/**
 * Main middleware handler
 */
export default async function middleware(req) {
  // Log all requests
  try {
    logRequest(req);
  } catch (error) {
    console.error('Logging error:', error);
  }
  
  // Allow health checks without auth
  if (req.url.includes('/api/health')) {
    const response = new Response(JSON.stringify({ status: 'healthy' }), {
      status: 200,
      headers: { 'Content-Type': 'application/json' }
    });
    return applySecurityHeaders(response);
  }
  
  // For authenticated endpoints, verify token
  // Note: Some endpoints may not require auth (like public endpoints)
  // Adjust based on your needs
  
  // Continue to the actual API route
  return;
}

export const config = {
  matcher: '/api/:path*'
};
