/**
 * CSRF / Origin validation for state-changing requests.
 *
 * Strategy: For POST/PUT/PATCH/DELETE on /api/* we verify that the
 * request's Origin header matches the configured site origin.
 * This blocks cross-origin form submissions and fetch requests
 * from malicious sites.
 *
 * Health-check and GET endpoints are exempt.
 */

const SITE_ORIGIN = import.meta.env.SITE ?? 'https://taskflowai.com';

const MUTATION_METHODS = new Set(['POST', 'PUT', 'PATCH', 'DELETE']);

/**
 * Returns null if the request passes CSRF checks, or an error message
 * if it should be rejected.
 */
export function validateOrigin(request: Request): string | null {
  // Only enforce on mutation methods
  if (!MUTATION_METHODS.has(request.method)) return null;

  // Only enforce on API routes
  const url = new URL(request.url);
  if (!url.pathname.startsWith('/api/')) return null;

  // Health endpoint is public
  if (url.pathname === '/api/health') return null;

  const origin = request.headers.get('Origin');

  // If no Origin header, check Referer as fallback (some browsers omit Origin)
  if (!origin) {
    const referer = request.headers.get('Referer');
    if (!referer) {
      return 'Missing Origin header';
    }
    try {
      const refOrigin = new URL(referer).origin;
      if (!isAllowedOrigin(refOrigin)) {
        return 'Referer origin mismatch';
      }
      return null;
    } catch {
      return 'Invalid Referer header';
    }
  }

  if (!isAllowedOrigin(origin)) {
    return `Origin not allowed: ${origin}`;
  }

  return null;
}

function isAllowedOrigin(origin: string): boolean {
  const siteOrigin = new URL(SITE_ORIGIN).origin;

  // Allow same origin
  if (origin === siteOrigin) return true;

  // Allow localhost during development
  if (
    origin.startsWith('http://localhost:') ||
    origin.startsWith('http://127.0.0.1:')
  ) {
    return true;
  }

  return false;
}
