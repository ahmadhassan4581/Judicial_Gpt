/**
 * Vercel Serverless Function - Groq API Proxy
 * This function acts as a secure proxy between your frontend and Groq API
 * API keys are stored in Vercel Environment Variables (not in frontend)
 */

export default async function handler(req, res) {
  // Only allow POST requests
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  // Get API key from Vercel environment variables (NOT prefixed with VITE_)
  const apiKey = process.env.GROQ_API_KEY;
  
  if (!apiKey) {
    console.error('GROQ_API_KEY not configured in Vercel environment');
    return res.status(500).json({ error: 'API configuration error' });
  }

  try {
    const { messages, model = 'mixtral-8x7b-32768', stream = false, ...options } = req.body;

    if (!messages || !Array.isArray(messages)) {
      return res.status(400).json({ error: 'Invalid request: messages array required' });
    }

    const response = await fetch('https://api.groq.com/openai/v1/chat/completions', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${apiKey}`,
      },
      body: JSON.stringify({
        messages,
        model,
        stream,
        ...options,
      }),
    });

    if (!response.ok) {
      const errorText = await response.text();
      console.error('Groq API error:', response.status, errorText);
      return res.status(response.status).json({ 
        error: 'AI service error',
        details: response.statusText 
      });
    }

    // If streaming, forward the stream
    if (stream) {
      res.setHeader('Content-Type', 'text/event-stream');
      res.setHeader('Cache-Control', 'no-cache');
      res.setHeader('Connection', 'keep-alive');
      
      const reader = response.body.getReader();
      const decoder = new TextDecoder();

      while (true) {
        const { done, value } = await reader.read();
        if (done) break;
        
        const chunk = decoder.decode(value);
        res.write(chunk);
      }
      
      res.end();
    } else {
      // Non-streaming response
      const data = await response.json();
      res.status(200).json(data);
    }

  } catch (error) {
    console.error('Groq proxy error:', error);
    res.status(500).json({ 
      error: 'Internal server error',
      message: error.message 
    });
  }
}
