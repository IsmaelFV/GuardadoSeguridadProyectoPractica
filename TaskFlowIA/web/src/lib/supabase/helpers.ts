import type { SupabaseClient } from '@supabase/supabase-js';
import type { Database, User } from '../supabase/types';
import { getUserRole } from '../auth/permissions';

type Client = SupabaseClient<Database>;

/**
 * Custom error for authentication failures.
 * Thrown by `requireUser()` — catch it in API routes to return a 401 Response.
 */
export class AuthError extends Error {
  readonly status = 401;
  constructor() {
    super('Unauthorized');
    this.name = 'AuthError';
  }
}

/**
 * Retrieve the current session. Returns `null` if unauthenticated.
 */
export async function getSession(supabase: Client) {
  const { data: { session }, error } = await supabase.auth.getSession();
  if (error || !session) return null;
  return session;
}

/**
 * Retrieve the authenticated user's profile from `public.users`.
 * Also resolves their tenant role from user_roles → roles.
 * Returns `null` if no session or the profile row is missing.
 */
export async function getUser(supabase: Client): Promise<User | null> {
  const session = await getSession(supabase);
  if (!session) return null;

  const { data, error } = await supabase
    .from('users')
    .select('*')
    .eq('id', session.user.id)
    .single() as unknown as { data: User | null; error: { message: string } | null };

  if (error || !data) return null;

  // Resolve tenant role
  const role = await getUserRole(supabase, data.tenant_id, data.id);
  return { ...data, role };
}

/**
 * Like `getUser()` but throws `AuthError` if unauthenticated.
 * Designed for use inside API routes / protected pages.
 */
export async function requireUser(supabase: Client): Promise<User> {
  const user = await getUser(supabase);
  if (!user) {
    throw new AuthError();
  }
  return user;
}

/**
 * Build a JSON 401 Response from an AuthError.
 * Use in catch blocks: `if (err instanceof AuthError) return unauthorizedResponse(headers);`
 */
export function unauthorizedResponse(headers?: Headers): Response {
  const h: Record<string, string> = { 'Content-Type': 'application/json' };
  if (headers) {
    for (const [k, v] of headers.entries()) h[k] = v;
  }
  return new Response(JSON.stringify({ error: 'Unauthorized' }), { status: 401, headers: h });
}
