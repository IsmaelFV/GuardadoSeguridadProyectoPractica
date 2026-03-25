import { defineMiddleware } from 'astro:middleware';
import { applySecurityHeaders } from '@lib/security/headers';
import { validateOrigin } from '@lib/security/csrf';
import { AuthError } from '@lib/supabase/helpers';

/**
 * Global Astro middleware – applies to every SSR request.
 *
 * 1. CSRF / Origin validation on mutation requests to /api/*
 * 2. Auth error handling — catches AuthError from requireUser()
 * 3. Security headers on every response
 */
export const onRequest = defineMiddleware(async ({ request }, next) => {
  // ── CSRF / Origin check ──────────────────────────
  const originError = validateOrigin(request);
  if (originError) {
    return new Response(
      JSON.stringify({ error: originError }),
      { status: 403, headers: { 'Content-Type': 'application/json' } },
    );
  }

  // ── Continue to route handler ────────────────────
  try {
    const response = await next();
    return applySecurityHeaders(response);
  } catch (err) {
    // Convert AuthError into a proper 401 JSON response
    // instead of letting it reach the dev error overlay.
    if (err instanceof AuthError) {
      return applySecurityHeaders(
        new Response(
          JSON.stringify({ error: 'Unauthorized' }),
          { status: 401, headers: { 'Content-Type': 'application/json' } },
        ),
      );
    }
    throw err;
  }
});
