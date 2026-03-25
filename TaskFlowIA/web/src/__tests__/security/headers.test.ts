/**
 * Tests for security headers module.
 */
import { describe, it, expect } from 'vitest';
import { SECURITY_HEADERS, applySecurityHeaders } from '../../lib/security/headers';

describe('SECURITY_HEADERS', () => {
  it('includes all required headers', () => {
    const required = [
      'X-Frame-Options',
      'X-Content-Type-Options',
      'Strict-Transport-Security',
      'Content-Security-Policy',
      'Referrer-Policy',
      'Permissions-Policy',
    ];
    for (const h of required) {
      expect(SECURITY_HEADERS).toHaveProperty(h);
    }
  });

  it('X-Frame-Options is DENY', () => {
    expect(SECURITY_HEADERS['X-Frame-Options']).toBe('DENY');
  });

  it('HSTS has long max-age and preload', () => {
    const hsts = SECURITY_HEADERS['Strict-Transport-Security'];
    expect(hsts).toContain('max-age=63072000');
    expect(hsts).toContain('preload');
    expect(hsts).toContain('includeSubDomains');
  });

  it('CSP blocks frame-ancestors', () => {
    expect(SECURITY_HEADERS['Content-Security-Policy']).toContain("frame-ancestors 'none'");
  });

  it('CSP allows supabase connect-src', () => {
    expect(SECURITY_HEADERS['Content-Security-Policy']).toContain('https://*.supabase.co');
  });
});

describe('applySecurityHeaders', () => {
  it('attaches all security headers to a response', () => {
    const original = new Response('ok', { status: 200 });
    const secured = applySecurityHeaders(original);

    for (const [key, value] of Object.entries(SECURITY_HEADERS)) {
      expect(secured.headers.get(key)).toBe(value);
    }
  });

  it('preserves original status and body', async () => {
    const original = new Response('hello', { status: 201, statusText: 'Created' });
    const secured = applySecurityHeaders(original);

    expect(secured.status).toBe(201);
    expect(await secured.text()).toBe('hello');
  });

  it('does not overwrite existing headers on the response', () => {
    const original = new Response('ok', {
      headers: { 'X-Frame-Options': 'SAMEORIGIN' },
    });
    const secured = applySecurityHeaders(original);
    expect(secured.headers.get('X-Frame-Options')).toBe('SAMEORIGIN');
  });
});
