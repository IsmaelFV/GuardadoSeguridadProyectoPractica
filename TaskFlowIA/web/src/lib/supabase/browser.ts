import { createBrowserClient as createClient } from '@supabase/ssr';
import type { Database } from './types';

/**
 * Creates a Supabase client for use in the **browser** (client components).
 * Uses the PUBLIC_ env vars which are safe to expose.
 * Auth tokens are stored in cookies managed by @supabase/ssr.
 */
export function createBrowserClient() {
  const url = import.meta.env.PUBLIC_SUPABASE_URL;
  const anonKey = import.meta.env.PUBLIC_SUPABASE_ANON_KEY;

  return createClient<Database>(url, anonKey);
}
