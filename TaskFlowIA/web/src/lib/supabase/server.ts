import { createServerClient as createClient, parseCookieHeader, serializeCookieHeader } from '@supabase/ssr';
import type { Database } from './types';

/**
 * Creates a Supabase client for use on the **server** (Astro pages / API routes).
 *
 * Session tokens are read from the incoming `Cookie` header and any
 * set-cookie instructions are collected in the `Set-Cookie` response headers.
 *
 * Usage in an Astro page / endpoint:
 * ```ts
 * const { supabase, headers } = createServerSupabase(Astro.request);
 * // ... use supabase ...
 * return new Response(body, { headers });
 * ```
 */
export function createServerSupabase(request: Request) {
  const url = import.meta.env.PUBLIC_SUPABASE_URL;
  const anonKey = import.meta.env.PUBLIC_SUPABASE_ANON_KEY;

  const headers = new Headers();

  const supabase = createClient<Database>(url, anonKey, {
    cookies: {
      getAll() {
        return parseCookieHeader(request.headers.get('Cookie') ?? '')
          .filter((c): c is { name: string; value: string } => c.value != null);
      },
      setAll(cookiesToSet) {
        cookiesToSet.forEach(({ name, value, options }) => {
          headers.append(
            'Set-Cookie',
            serializeCookieHeader(name, value, options),
          );
        });
      },
    },
  });

  return { supabase, headers };
}

/**
 * Build a JSON Response that correctly preserves multiple Set-Cookie headers
 * from the Supabase SSR client.
 *
 * ⚠️ Do NOT use `Object.fromEntries(headers.entries())` — it collapses
 * multiple Set-Cookie values into one broken comma-separated string.
 */
export function jsonResponse(body: unknown, status: number, cookieHeaders?: Headers): Response {
  const h = new Headers(cookieHeaders);
  h.set('Content-Type', 'application/json');
  return new Response(JSON.stringify(body), { status, headers: h });
}

/**
 * Creates a Supabase **admin** client using the service-role key.
 * This bypasses RLS — use only in trusted server-side contexts
 * (e.g., cron jobs, webhooks, admin operations).
 *
 * ⚠️  Never import this in client-bundled code.
 */
export function createServiceClient() {
  const url = import.meta.env.PUBLIC_SUPABASE_URL;
  const serviceKey = import.meta.env.SUPABASE_SERVICE_ROLE_KEY;

  return createClient<Database>(url, serviceKey, {
    cookies: {
      getAll() {
        return [];
      },
      setAll() {
        // Service client doesn't need cookie persistence
      },
    },
  });
}
