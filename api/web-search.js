/**
 * Vercel Serverless Function - Web Search API Proxy
 * Proxies web search requests to JudicialGPT service
 */

export default async function handler(req, res) {
  if (req.method !== 'POST' && req.method !== 'GET') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  const webSearchApiUrl = process.env.WEB_SEARCH_API_URL;
  
  if (!webSearchApiUrl) {
    return res.status(503).json({ error: 'Web search service not configured' });
  }

  try {
    const { endpoint, method = 'POST', body } = req.body;
    
    // Build the target URL
    const targetUrl = `${webSearchApiUrl}${endpoint}`;

    // Forward the request
    const response = await fetch(targetUrl, {
      method: method,
      headers: {
        'Content-Type': 'application/json',
      },
      body: body ? JSON.stringify(body) : undefined,
    });

    if (!response.ok) {
      console.error('Web search service error:', response.status);
      return res.status(response.status).json({ 
        error: 'Web search service error' 
      });
    }

    const data = await response.json();
    res.status(200).json(data);

  } catch (error) {
    console.error('Web search proxy error:', error);
    res.status(500).json({ 
      error: 'Internal server error',
      message: error.message 
    });
  }
}
