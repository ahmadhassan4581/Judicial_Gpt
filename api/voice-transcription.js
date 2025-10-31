/**
 * Vercel Serverless Function - Voice Transcription API Proxy
 * Proxies audio transcription requests to your voice service
 */

export default async function handler(req, res) {
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  const voiceApiUrl = process.env.VOICE_API_URL;
  
  if (!voiceApiUrl) {
    return res.status(503).json({ error: 'Voice transcription service not configured' });
  }

  try {
    // Forward the request to the voice transcription service
    const response = await fetch(`${voiceApiUrl}/transcribe`, {
      method: 'POST',
      headers: {
        'Content-Type': req.headers['content-type'],
      },
      body: req.body,
    });

    if (!response.ok) {
      console.error('Voice transcription error:', response.status);
      return res.status(response.status).json({ 
        error: 'Transcription service error' 
      });
    }

    const data = await response.json();
    res.status(200).json(data);

  } catch (error) {
    console.error('Voice transcription proxy error:', error);
    res.status(500).json({ 
      error: 'Internal server error',
      message: error.message 
    });
  }
}

// Configure body parsing for audio uploads
export const config = {
  api: {
    bodyParser: {
      sizeLimit: '50mb',
    },
  },
};
