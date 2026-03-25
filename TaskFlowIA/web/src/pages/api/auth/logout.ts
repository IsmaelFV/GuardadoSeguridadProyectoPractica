import type { APIRoute } from 'astro';
import { createServerSupabase, jsonResponse } from '@lib/supabase/server';

export const POST: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);

  await supabase.auth.signOut();

  return jsonResponse({ ok: true }, 200, headers);
};

/** GET fallback — sign out and redirect to login */
export const GET: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);

  await supabase.auth.signOut();

  headers.set('Location', '/auth/login');
  return new Response(null, { status: 302, headers });
};
