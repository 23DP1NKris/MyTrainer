// FP-23: a photo of a meal, or a sentence about it, becomes a nutrition
// estimate. The text of a workout becomes its sets. None of them is kept.
import { activeUser, admin, client, fail, reply, serve } from '../_shared/server.ts';
import { outputText, prompt, readEstimate, readNote, readSentence, readSpoken, schema, spokenPrompt, spokenSchema } from '../_shared/estimate.ts';
import { readWorkout, readWorkoutText, workoutPrompt, workoutSchema } from '../_shared/workout.ts';

const model = Deno.env.get('CLAUDE_MODEL') ?? 'claude-haiku-5-5';

serve(async (req, body) => {
  const db = admin();
  const user = await activeUser(req, db);
  if (!user) return fail('unauthorized', 401);

  const apiKey = Deno.env.get('ANTHROPIC_API_KEY');
  if (!apiKey) return fail('not_configured', 503);

  const workout = body.about === 'workout';
  const sentence = workout ? readWorkoutText(body.text) : readSentence(body.text);
  const image = body.image;
  // The app sends a reduced JPEG; 4 MB of base64 is far above that.
  if (workout && !sentence) return fail('bad_request', 400);
  if (sentence) {
    if (image !== undefined) return fail('bad_request', 400);
  } else if (typeof image !== 'string' || !image.startsWith('/9j/') || image.length > 4_000_000) {
    return fail('bad_image', 400);
  }
  const language = String(body.language);

  // The app's own common foods, so that the AI's choice gets exact values, or
  // its exercises.
  let list: any[] = [];
  if (workout) {
    const { data, error } = await db.from('exercises').select('id, name').order('name').limit(400);
    if (error) throw error;
    list = data;
  } else if (sentence) {
    const { data, error } = await db.from('products').select('*')
      .eq('status', 'approved').not('aliases', 'is', null).order('name').limit(400);
    if (error) throw error;
    list = data;
  }

  // Photos have a daily limit by the user's plan, sentences don't.
  const kind = sentence ? 'text' : 'photo';

  // Counted before the check, so that simultaneous requests can't pass the
  // daily limit together (KĻ-14).
  const { data: request, error } = await db.from('ai_requests')
    .insert({ user_id: user.id, status: 'failed', kind }).select('id').single();
  if (error) throw error;
  if (!sentence) {
    const { data: quota, error: quotaError } = await client(user.token).rpc('ai_quota').single();
    if (quotaError) throw quotaError;
    const { daily_limit, used } = quota as { daily_limit: number; used: number };
    if (used > daily_limit) {
      await db.from('ai_requests').delete().eq('id', request.id);
      return fail('limit', 429, { limit: daily_limit });
    }
  }

  let answer: Response;
  try {
    answer = await fetch('https://api.anthropic.com/v1/messages', {
      method: 'POST',
      signal: AbortSignal.timeout(18_000), // the app stops waiting after 20 s
      headers: {
        'x-api-key': apiKey,
        'anthropic-version': '2023-06-01',
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        model,
        max_tokens: 3000, // includes the model's thinking
        output_config: {
          effort: 'low',
          format: { type: 'json_schema', schema: workout ? workoutSchema : sentence ? spokenSchema : schema },
        },
        messages: [{
          role: 'user',
          content: workout ? workoutPrompt(sentence, language, list) : sentence ? spokenPrompt(sentence, language, list) : [
            { type: 'image', source: { type: 'base64', media_type: 'image/jpeg', data: image } },
            { type: 'text', text: prompt(language, readNote(body.note)) },
          ],
        }],
      }),
    });
    if (!answer.ok) {
      console.error('Claude', answer.status, (await answer.text()).slice(0, 500));
      return fail('service', 502);
    }
    const text = outputText(await answer.json());
    const found = workout ? readWorkout(text, list) : sentence ? readSpoken(text, list) : null;
    const estimate = sentence ? found && { [workout ? 'exercises' : 'items']: found } : readEstimate(text);
    if (!estimate) return fail('not_recognised', 422);
    await db.from('ai_requests').update({ status: 'success' }).eq('id', request.id);
    return reply(estimate);
  } catch (e) {
    console.error('Claude', e);
    return fail('service', 504);
  }
});
