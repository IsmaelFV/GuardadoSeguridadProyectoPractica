import { describe, it, expect } from 'vitest';
import { parseCookies, getSetCookieHeaders } from '../http/cookies';

describe('parseCookies', () => {
  it('parses a standard cookie header', () => {
    const result = parseCookies('foo=bar; baz=qux');
    expect(result).toEqual({ foo: 'bar', baz: 'qux' });
  });

  it('returns empty object for empty string', () => {
    expect(parseCookies('')).toEqual({});
  });

  it('handles encoded values', () => {
    const result = parseCookies('name=hello%20world');
    expect(result).toEqual({ name: 'hello world' });
  });

  it('handles values with = signs', () => {
    const result = parseCookies('token=abc=def=ghi');
    expect(result).toEqual({ token: 'abc=def=ghi' });
  });
});

describe('getSetCookieHeaders', () => {
  it('extracts set-cookie headers', () => {
    const headers = new Headers();
    headers.append('Set-Cookie', 'a=1; Path=/');
    headers.append('Set-Cookie', 'b=2; Path=/');
    headers.append('Content-Type', 'text/html');

    const cookies = getSetCookieHeaders(headers);
    expect(cookies.length).toBeGreaterThanOrEqual(1);
    expect(cookies.some((c) => c.includes('a=1') || c.includes('b=2'))).toBe(true);
  });

  it('returns empty array when no set-cookie', () => {
    const headers = new Headers();
    headers.set('Content-Type', 'application/json');
    expect(getSetCookieHeaders(headers)).toEqual([]);
  });
});
