/**
 * Cookie-related helpers for Astro SSR.
 */

/** Parse a `Cookie` header string into a name→value map. */
export function parseCookies(header: string): Record<string, string> {
  const cookies: Record<string, string> = {};
  if (!header) return cookies;

  for (const pair of header.split(';')) {
    const idx = pair.indexOf('=');
    if (idx === -1) continue;
    const name = pair.slice(0, idx).trim();
    const value = pair.slice(idx + 1).trim();
    if (name) cookies[name] = decodeURIComponent(value);
  }

  return cookies;
}

/** Merge multiple `Set-Cookie` values from a Headers object into an array. */
export function getSetCookieHeaders(headers: Headers): string[] {
  const values: string[] = [];
  headers.forEach((value, key) => {
    if (key.toLowerCase() === 'set-cookie') {
      values.push(value);
    }
  });
  return values;
}
