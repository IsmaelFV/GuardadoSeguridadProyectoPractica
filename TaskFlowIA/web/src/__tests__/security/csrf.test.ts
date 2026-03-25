/**
 * Tests for CSRF / Origin validation module.
 */
import { describe, it, expect } from 'vitest';
import { validateOrigin } from '../../lib/security/csrf';

function makeRequest(
  method: string,
  path: string,
  headers: Record<string, string> = {},
): Request {
  return new Request(`https://taskflowai.com${path}`, {
    method,
    headers,
  });
}

describe('validateOrigin', () => {
  // ── GET requests should pass unconditionally ──
  it('allows GET requests without Origin header', () => {
    const req = makeRequest('GET', '/api/tasks');
    expect(validateOrigin(req)).toBeNull();
  });

  // ── Non-API routes should pass ──
  it('allows POST to non-API paths', () => {
    const req = makeRequest('POST', '/login', { Origin: 'https://evil.com' });
    expect(validateOrigin(req)).toBeNull();
  });

  // ── Health endpoint exempt ──
  it('allows POST to /api/health without Origin', () => {
    const req = makeRequest('POST', '/api/health');
    expect(validateOrigin(req)).toBeNull();
  });

  // ── Same-origin should pass ──
  it('allows same-origin POST', () => {
    const req = makeRequest('POST', '/api/tasks/create', {
      Origin: 'https://taskflowai.com',
    });
    expect(validateOrigin(req)).toBeNull();
  });

  // ── Localhost dev should pass ──
  it('allows localhost origin in DEV', () => {
    const req = makeRequest('POST', '/api/tasks/create', {
      Origin: 'http://localhost:4321',
    });
    expect(validateOrigin(req)).toBeNull();
  });

  it('allows 127.0.0.1 origin in DEV', () => {
    const req = makeRequest('POST', '/api/tasks/create', {
      Origin: 'http://127.0.0.1:4321',
    });
    expect(validateOrigin(req)).toBeNull();
  });

  // ── Cross-origin should be blocked ──
  it('blocks cross-origin POST', () => {
    const req = makeRequest('POST', '/api/tasks/create', {
      Origin: 'https://evil.com',
    });
    const err = validateOrigin(req);
    expect(err).toContain('Origin not allowed');
  });

  it('blocks PUT from foreign origin', () => {
    const req = makeRequest('PUT', '/api/projects/update', {
      Origin: 'https://attacker.io',
    });
    expect(validateOrigin(req)).toContain('Origin not allowed');
  });

  it('blocks DELETE from foreign origin', () => {
    const req = makeRequest('DELETE', '/api/members/remove', {
      Origin: 'https://bad.site',
    });
    expect(validateOrigin(req)).toContain('Origin not allowed');
  });

  // ── Missing Origin uses Referer fallback ──
  it('allows valid Referer when Origin is missing', () => {
    const req = makeRequest('POST', '/api/tasks/create', {
      Referer: 'https://taskflowai.com/dashboard',
    });
    expect(validateOrigin(req)).toBeNull();
  });

  it('blocks when Referer is foreign and Origin is missing', () => {
    const req = makeRequest('POST', '/api/tasks/create', {
      Referer: 'https://evil.com/page',
    });
    expect(validateOrigin(req)).toBe('Referer origin mismatch');
  });

  it('blocks when no Origin and no Referer', () => {
    const req = makeRequest('POST', '/api/tasks/create');
    expect(validateOrigin(req)).toBe('Missing Origin header');
  });

  // ── PATCH method ──
  it('blocks cross-origin PATCH', () => {
    const req = makeRequest('PATCH', '/api/members/role', {
      Origin: 'https://phishing.com',
    });
    expect(validateOrigin(req)).toContain('Origin not allowed');
  });
});
