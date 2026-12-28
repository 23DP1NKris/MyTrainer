// FP-23: a photo of a meal becomes a nutrition estimate. The photo isn't kept.
import { activeUser, admin, client, fail, reply, serve } from '../_shared/server.ts';
import { outputText, prompt, readEstimate, schema } from '../_shared/estimate.ts';

const model = Deno.env.get('GEMINI_MODEL') ?? 'gemini-helium';

serve(async (req, body) => {
  const db = admin();
  const user = await activeUser(req, db);
  if (!user) return fail('unauthorized', 401);

  const apiKey = Deno.env.get('GEMINI_API_KEY');
  if (!apiKey) return fail('not_configured', 503);

  const image = body.image;
  // The app sends a reduced JPEG; 4 MB of base64 is far above that.
  if (typeof image !== 'string' || !image.startsWith('/9j/') || image.length > 4_000_000) {
    return fail('bad_image', 400);
  }

  // Counted before the check, so that simultaneous requests can't pass the
  // daily limit together (KĻ-14).
  const { data: request, error } = await db.from('ai_requests')
    .insert({ user_id: user.id, status: 'failed' }).select('id').single();
  if (error) throw error;
  const { data: quota, error: quotaError } = await client(user.token).rpc('ai_quota').single();
  if (quotaError) throw quotaError;
  const { daily_limit, used } = quota as { daily_limit: number; used: number };
  if (used > daily_limit) {
    await db.from('ai_requests').delete().eq('id', request.id);
    return fail('limit', 429, { limit: daily_limit });
  }

  let answer: Response;
  try {
    answer = await fetch('https://generativelanguage.googleapis.com/v1beta/interactions', {
      method: 'POST',
      signal: AbortSignal.timeout(18_000), // the app stops waiting after 20 s
      headers: {
        'x-goog-api-key': apiKey,
        'Content-Type': 'application/json',
        'Api-Revision': '2026-05-20',
      },
      body: JSON.stringify({
        model,
        store: false,
        input: [
          { type: 'text', text: prompt(body.language === 'en' ? 'en' : 'lv') },
          { type: 'image', data: image, mime_type: 'image/jpeg' },
        ],
        generation_config: { thinking_level: 'low' },
        response_format: { type: 'text', mime_type: 'application/json', schema },
      }),
    });
    if (!answer.ok) {
      console.error('Gemini', answer.status, (await answer.text()).slice(0, 500));
      return fail('service', 502);
    }
    const estimate = readEstimate(outputText(await answer.json()));
    if (!estimate) return fail('not_recognised', 422);
    await db.from('ai_requests').update({ status: 'success' }).eq('id', request.id);
    return reply(estimate);
  } catch (e) {
    console.error('Gemini', e);
    return fail('service', 504);
  }
});
