import type { APIRoute } from 'astro';
import { createServerSupabase } from '@lib/supabase/server';

/**
 * Supabase auth callback handler.
 * Exchanges the auth code for a session, then redirects to the app.
 */
export const GET: APIRoute = async ({ request, redirect }) => {
  const url = new URL(request.url);
  const code = url.searchParams.get('code');
  const next = url.searchParams.get('next') ?? '/app';

  if (code) {
    const { supabase, headers } = createServerSupabase(request);
    const { error } = await supabase.auth.exchangeCodeForSession(code);

    if (!error) {
      headers.set('Location', next);
      return new Response(null, { status: 302, headers });
    }
  }

  // If no code or exchange failed, redirect to login
  return redirect('/auth/login?error=callback');
};
