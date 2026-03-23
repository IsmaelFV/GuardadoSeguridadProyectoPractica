import type { SupabaseClient } from '@supabase/supabase-js';
import type { Database, User } from '../supabase/types';

type Client = SupabaseClient<Database>;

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
 * Returns `null` if no session or the profile row is missing.
 */
export async function getUser(supabase: Client): Promise<User | null> {
  const session = await getSession(supabase);
  if (!session) return null;

  const { data, error } = await supabase
    .from('users')
    .select('*')
    .eq('id', session.user.id)
    .single();

  if (error || !data) return null;
  return data;
}

/**
 * Like `getUser()` but throws a `Response(401)` if unauthenticated.
 * Designed for use inside API routes / protected pages.
 */
export async function requireUser(supabase: Client): Promise<User> {
  const user = await getUser(supabase);
  if (!user) {
    throw new Response(JSON.stringify({ error: 'Unauthorized' }), {
      status: 401,
      headers: { 'Content-Type': 'application/json' },
    });
  }
  return user;
}
