// FP-05 with FP-08: after five failed attempts in a row an account can't be
// signed in to for 15 minutes.
import { admin, client, fail, reply, serve } from '../_shared/server.ts';

serve(async (_req, body) => {
  const { email, password } = body;
  if (typeof email !== 'string' || typeof password !== 'string' || email.length > 254) {
    return fail('bad_request', 400);
  }
  const db = admin();
  const address = email.trim().toLowerCase();

  const { data: locked, error: lockError } = await db.rpc('sign_in_locked', { p_email: address });
  if (lockError) throw lockError;
  if (locked) return fail('too_many_attempts', 429);

  const { data, error } = await client().auth.signInWithPassword({ email: address, password });
  if (error) {
    if (error.code !== 'invalid_credentials') return fail(error.code ?? 'server', error.status ?? 500);
    const { data: nowLocked, error: countError } =
      await db.rpc('sign_in_failed', { p_email: address });
    if (countError) throw countError;
    return nowLocked ? fail('too_many_attempts', 429) : fail('invalid_credentials', 400);
  }
  await db.from('sign_in_attempts').delete().eq('email', address);
  return reply({ refresh_token: data.session!.refresh_token });
});
