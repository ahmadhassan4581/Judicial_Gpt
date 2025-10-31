/**
 * Vercel Serverless Function - OCR API Proxy
 * Proxies image OCR requests to your OCR service
 */

export default async function handler(req, res) {
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  const ocrApiUrl = process.env.IMAGE_OCR_API_URL;
  
  if (!ocrApiUrl) {
    return res.status(503).json({ error: 'OCR service not configured' });
  }

  try {
    // Forward the request to the OCR service
    const response = await fetch(`${ocrApiUrl}/extract-text`, {
      method: 'POST',
      headers: {
        'Content-Type': req.headers['content-type'],
      },
      body: req.body,
    });

    if (!response.ok) {
      console.error('OCR service error:', response.status);
      return res.status(response.status).json({ 
        error: 'OCR service error' 
      });
    }

    const data = await response.json();
    res.status(200).json(data);

  } catch (error) {
    console.error('OCR proxy error:', error);
    res.status(500).json({ 
      error: 'Internal server error',
      message: error.message 
    });
  }
}

// Configure body parsing for file uploads
export const config = {
  api: {
    bodyParser: {
      sizeLimit: '10mb',
    },
  },
};
