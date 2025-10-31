/**
 * Vercel Serverless Function - PDF Reader API Proxy
 * Proxies PDF reading requests to your PDF service
 */

export default async function handler(req, res) {
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  const pdfReaderApiUrl = process.env.PDF_READER_API_URL || 
    'https://judgegpt-file-read-222957019725.europe-west1.run.app';

  try {
    // Forward the request to the PDF reader service
    const response = await fetch(pdfReaderApiUrl, {
      method: 'POST',
      headers: {
        'Content-Type': req.headers['content-type'],
      },
      body: req.body,
    });

    if (!response.ok) {
      console.error('PDF reader service error:', response.status);
      return res.status(response.status).json({ 
        error: 'PDF reader service error' 
      });
    }

    const text = await response.text();
    res.status(200).send(text);

  } catch (error) {
    console.error('PDF reader proxy error:', error);
    res.status(500).json({ 
      error: 'Internal server error',
      message: error.message 
    });
  }
}

// Configure body parsing for PDF uploads
export const config = {
  api: {
    bodyParser: {
      sizeLimit: '50mb',
    },
  },
};
