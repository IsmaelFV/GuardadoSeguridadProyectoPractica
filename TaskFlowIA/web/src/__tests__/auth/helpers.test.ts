/**
 * Tests for auth helpers: getSession, getUser, requireUser.
 * Supabase client is fully mocked.
 */
import { describe, it, expect, vi, beforeEach } from 'vitest';
import type { AuthError as AuthErrorType } from '../../lib/supabase/helpers';

describe('auth helpers', () => {
  let getSession: typeof import('../../lib/supabase/helpers').getSession;
  let getUser: typeof import('../../lib/supabase/helpers').getUser;
  let requireUser: typeof import('../../lib/supabase/helpers').requireUser;
  let AuthError: typeof import('../../lib/supabase/helpers').AuthError;

  beforeEach(async () => {
    vi.resetModules();
    const mod = await import('../../lib/supabase/helpers');
    getSession = mod.getSession;
    getUser = mod.getUser;
    requireUser = mod.requireUser;
    AuthError = mod.AuthError;
  });

  describe('getSession', () => {
    it('returns session when authenticated', async () => {
      const session = { user: { id: 'u1' }, access_token: 'tok' };
      const supabase = {
        auth: {
          getSession: vi.fn().mockResolvedValue({ data: { session }, error: null }),
        },
      };

      const result = await getSession(supabase as never);
      expect(result).toBe(session);
    });

    it('returns null when no session', async () => {
      const supabase = {
        auth: {
          getSession: vi.fn().mockResolvedValue({ data: { session: null }, error: null }),
        },
      };

      const result = await getSession(supabase as never);
      expect(result).toBeNull();
    });

    it('returns null on error', async () => {
      const supabase = {
        auth: {
          getSession: vi.fn().mockResolvedValue({ data: { session: null }, error: { message: 'err' } }),
        },
      };

      const result = await getSession(supabase as never);
      expect(result).toBeNull();
    });
  });

  describe('getUser', () => {
    it('returns user profile when authenticated', async () => {
      const user = { id: 'u1', name: 'Alice', email: 'a@b.com', tenant_id: 't1' };

      // Build a chainable mock that supports .eq().eq().single() and .in().eq()
      const makeChainable = (resolvedValue: unknown) => {
        const chain: Record<string, unknown> = {};
        chain.eq = vi.fn().mockReturnValue(chain);
        chain.in = vi.fn().mockReturnValue(chain);
        chain.single = vi.fn().mockResolvedValue(resolvedValue);
        // Also allow awaiting directly (for queries without .single())
        chain.then = (resolve: (v: unknown) => void) => Promise.resolve(resolvedValue).then(resolve);
        return chain;
      };

      const supabase = {
        auth: {
          getSession: vi.fn().mockResolvedValue({
            data: { session: { user: { id: 'u1' } } },
            error: null,
          }),
        },
        from: vi.fn().mockImplementation((table: string) => ({
          select: vi.fn().mockReturnValue(
            table === 'users'
              ? makeChainable({ data: user, error: null })
              : table === 'user_roles'
                ? makeChainable({ data: [], error: null })
                : makeChainable({ data: [], error: null })
          ),
        })),
      };

      const result = await getUser(supabase as never);
      expect(result).toMatchObject({ id: 'u1', name: 'Alice', role: 'miembro' });
    });

    it('returns null when no session', async () => {
      const supabase = {
        auth: {
          getSession: vi.fn().mockResolvedValue({ data: { session: null }, error: null }),
        },
      };

      const result = await getUser(supabase as never);
      expect(result).toBeNull();
    });
  });

  describe('requireUser', () => {
    it('returns user when authenticated', async () => {
      const user = { id: 'u1', name: 'Alice', email: 'a@b.com', tenant_id: 't1' };

      const makeChainable = (resolvedValue: unknown) => {
        const chain: Record<string, unknown> = {};
        chain.eq = vi.fn().mockReturnValue(chain);
        chain.in = vi.fn().mockReturnValue(chain);
        chain.single = vi.fn().mockResolvedValue(resolvedValue);
        chain.then = (resolve: (v: unknown) => void) => Promise.resolve(resolvedValue).then(resolve);
        return chain;
      };

      const supabase = {
        auth: {
          getSession: vi.fn().mockResolvedValue({
            data: { session: { user: { id: 'u1' } } },
            error: null,
          }),
        },
        from: vi.fn().mockImplementation((table: string) => ({
          select: vi.fn().mockReturnValue(
            table === 'users'
              ? makeChainable({ data: user, error: null })
              : makeChainable({ data: [], error: null })
          ),
        })),
      };

      const result = await requireUser(supabase as never);
      expect(result).toMatchObject({ id: 'u1', name: 'Alice', role: 'miembro' });
    });

    it('throws AuthError when unauthenticated', async () => {
      const supabase = {
        auth: {
          getSession: vi.fn().mockResolvedValue({ data: { session: null }, error: null }),
        },
      };

      try {
        await requireUser(supabase as never);
        expect.fail('should have thrown');
      } catch (thrown) {
        expect(thrown).toBeInstanceOf(AuthError);
        expect((thrown as AuthErrorType).status).toBe(401);
        expect((thrown as AuthErrorType).message).toBe('Unauthorized');
      }
    });
  });
});
