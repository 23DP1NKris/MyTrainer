// Shared by the Edge Functions: clients, the user's session and replies.
import { createClient, type SupabaseClient } from 'npm:@supabase/supabase-js@2';

const url = Deno.env.get('SUPABASE_URL')!;

function key(map: string, legacy: string): string {
  const keys = Deno.env.get(map);
  return (keys && JSON.parse(keys).default) || Deno.env.get(legacy)!;
}

const options = { auth: { persistSession: false, autoRefreshToken: false } };

/** Full rights; never leaves the server. */
export const admin = (): SupabaseClient =>
  createClient(url, key('SUPABASE_SECRET_KEYS', 'SUPABASE_SERVICE_ROLE_KEY'), options);

/** The rights of whoever's token is passed, or of a visitor. */
export const client = (token?: string): SupabaseClient =>
  createClient(url, key('SUPABASE_PUBLISHABLE_KEYS', 'SUPABASE_ANON_KEY'), {
    ...options,
    ...(token ? { global: { headers: { Authorization: `Bearer ${token}` } } } : {}),
  });

export const reply = (body: unknown, status = 200): Response =>
  new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });

export const fail = (error: string, status: number, more: object = {}): Response =>
  reply({ error, ...more }, status);

/** The signed-in, not blocked user, or null. */
export async function activeUser(req: Request, db: SupabaseClient) {
  const token = req.headers.get('Authorization')?.replace(/^Bearer\s+/i, '');
  if (!token) return null;
  const { data } = await db.auth.getUser(token);
  if (!data.user) return null;
  const { data: profile } = await db
    .from('profiles').select('status').eq('id', data.user.id).maybeSingle();
  return profile?.status === 'active' ? { id: data.user.id, token } : null;
}

/** Turns an unexpected error into a reply without its details. */
export function serve(handler: (req: Request, body: Record<string, unknown>) => Promise<Response>) {
  Deno.serve(async (req) => {
    if (req.method !== 'POST') return fail('method', 405);
    let body: unknown;
    try {
      body = await req.json();
    } catch {
      return fail('bad_request', 400);
    }
    if (typeof body !== 'object' || body === null) return fail('bad_request', 400);
    try {
      return await handler(req, body as Record<string, unknown>);
    } catch (e) {
      console.error(e);
      return fail('server', 500);
    }
  });
}
