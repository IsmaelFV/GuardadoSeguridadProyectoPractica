import { describe, it, expect } from 'vitest';

describe('health endpoint', () => {
  it('returns ok status', async () => {
    const { GET } = await import('../pages/api/health');

    const request = new Request('http://localhost:4321/api/health');
    const raw = GET({
      request,
      url: new URL('http://localhost:4321/api/health'),
      params: {},
      redirect: () => new Response(null, { status: 302 }),
      locals: {},
      site: new URL('https://taskflowai.com'),
      generator: 'Astro',
      props: {},
      cookies: {
        get: () => undefined,
        has: () => false,
        set: () => {},
        delete: () => {},
        headers: () => [],
      },
      preferredLocale: undefined,
      preferredLocaleList: undefined,
      currentLocale: undefined,
      clientAddress: '127.0.0.1',
      routePattern: '/api/health',
      rewrite: () => Promise.resolve(new Response()),
      originPathname: '/api/health',
      isPrerendered: false,
      getActionResult: () => undefined,
      callAction: () => Promise.resolve(undefined),
      ResponseWithEncoding: Response,
    } as never);

    const response = raw instanceof Promise ? await raw : raw;

    expect(response).toBeInstanceOf(Response);
    expect(response.status).toBe(200);

    const body = await response.json();
    expect(body.status).toBe('ok');
    expect(body.timestamp).toBeDefined();
  });
});
