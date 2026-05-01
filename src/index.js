const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type',
};

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (request.method === 'OPTIONS') {
      return new Response(null, { headers: CORS });
    }

    try {
      if (url.pathname === '/api/feedback' && request.method === 'GET') {
        return getFeedback(env);
      }
      if (url.pathname === '/api/submit' && request.method === 'POST') {
        return submitFeedback(request, env);
      }
      // Fall through to static assets (public/index.html for /)
      return env.ASSETS.fetch(request);
    } catch (err) {
      return json({ error: err.message }, 500);
    }
  },
};

async function getFeedback(env) {
  const { results } = await env.DB.prepare(
    'SELECT * FROM feedback ORDER BY created_at DESC'
  ).all();
  return json(results);
}

async function submitFeedback(request, env) {
  let body;
  try {
    body = await request.json();
  } catch {
    return json({ error: 'Invalid JSON body' }, 400);
  }

  const { source, content } = body;
  if (!source || !content) {
    return json({ error: 'source and content are required' }, 400);
  }

  // Insert with neutral placeholder values that AI will overwrite
  const insert = await env.DB.prepare(
    `INSERT INTO feedback (source, content, sentiment, theme, urgency, status)
     VALUES (?, ?, 50, 'other', 'medium', 'open')`
  ).bind(source, content.trim()).run();

  const id = insert.meta.last_row_id;

  // Analyze with Workers AI and update the row
  try {
    const analysis = await analyzeWithAI(content, env);
    await env.DB.prepare(
      `UPDATE feedback SET sentiment = ?, theme = ?, urgency = ? WHERE id = ?`
    ).bind(analysis.sentiment, analysis.theme, analysis.urgency, id).run();
  } catch (aiErr) {
    // Keep placeholder values if AI fails — not fatal
    console.error('AI analysis failed:', aiErr.message);
  }

  const { results } = await env.DB.prepare(
    'SELECT * FROM feedback WHERE id = ?'
  ).bind(id).all();

  return json(results[0] ?? { id, source, content }, 201);
}

async function analyzeWithAI(content, env) {
  const safeContent = content.replace(/"/g, "'").slice(0, 500);

  const response = await env.AI.run('@cf/meta/llama-3-8b-instruct', {
    messages: [
      {
        role: 'system',
        content: 'You are a feedback classifier. Always respond with valid JSON only — no explanation, no markdown.',
      },
      {
        role: 'user',
        content: `Analyze this user feedback and return ONLY a JSON object:

Feedback: "${safeContent}"

Required format:
{
  "sentiment": <integer 0-100, where 0=extremely negative, 50=neutral, 100=extremely positive>,
  "theme": "<one of: auth, api, docs, ui, performance, billing, other>",
  "urgency": "<one of: low, medium, high>"
}`,
      },
    ],
    max_tokens: 120,
  });

  const text = response.response ?? '';
  const match = text.match(/\{[\s\S]*?\}/);
  if (!match) throw new Error('No JSON found in AI response');

  const parsed = JSON.parse(match[0]);

  const validThemes = ['auth', 'api', 'docs', 'ui', 'performance', 'billing', 'other'];
  const validUrgency = ['low', 'medium', 'high'];

  return {
    sentiment: Math.min(100, Math.max(0, Number(parsed.sentiment) || 50)),
    theme: validThemes.includes(parsed.theme) ? parsed.theme : 'other',
    urgency: validUrgency.includes(parsed.urgency) ? parsed.urgency : 'medium',
  };
}

function json(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'Content-Type': 'application/json', ...CORS },
  });
}
