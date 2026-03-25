/**
 * Tests for memberRepository — RBAC helper `isAdmin` and `listMembers`.
 * Supabase client is fully mocked.
 */
import { describe, it, expect, vi, beforeEach } from 'vitest';

// We test the pure logic by mocking the Supabase client
// The repository accepts a client as first param — no import.meta.env needed.

const TENANT = 'tenant-1';
const USER = 'user-1';
const ADMIN_ROLE_ID = 'role-admin-id';
const JEFE_ROLE_ID = 'role-jefe-id';
const MIEMBRO_ROLE_ID = 'role-miembro-id';

// ── helper: build a chainable mock builder ──────────────────
function chainable(resolveValue: { data: unknown; error: unknown }) {
  const proxy: Record<string, unknown> = {};
  const methods = ['select', 'insert', 'update', 'delete', 'eq', 'in', 'order', 'limit', 'single', 'neq'];
  for (const m of methods) {
    proxy[m] = vi.fn().mockReturnValue(proxy);
  }
  // Make it thenable (await resolves to data)
  proxy.then = (resolve: (_v: unknown) => void) => {
    resolve(resolveValue);
    return proxy;
  };
  return proxy;
}

describe('memberRepository.isAdmin', () => {
  let isAdmin: typeof import('../../lib/repositories/memberRepository').isAdmin;

  beforeEach(async () => {
    vi.resetModules();
    const mod = await import('../../lib/repositories/memberRepository');
    isAdmin = mod.isAdmin;
  });

  it('returns true when user has admin_empresa role', async () => {
    const calls: Record<string, ReturnType<typeof chainable>> = {};

    const supabase = {
      from: vi.fn().mockImplementation((table: string) => {
        if (table === 'user_roles') {
          calls.user_roles = chainable({ data: [{ role_id: ADMIN_ROLE_ID }], error: null });
          return calls.user_roles;
        }
        if (table === 'roles') {
          calls.roles = chainable({ data: [{ name: 'admin_empresa' }], error: null });
          return calls.roles;
        }
        return chainable({ data: [], error: null });
      }),
    };

    const result = await isAdmin(supabase as never, TENANT, USER);
    expect(result).toBe(true);
  });

  it('returns true when user has jefe_proyecto role', async () => {
    const supabase = {
      from: vi.fn().mockImplementation((table: string) => {
        if (table === 'user_roles') {
          return chainable({ data: [{ role_id: JEFE_ROLE_ID }], error: null });
        }
        if (table === 'roles') {
          return chainable({ data: [{ name: 'jefe_proyecto' }], error: null });
        }
        return chainable({ data: [], error: null });
      }),
    };

    const result = await isAdmin(supabase as never, TENANT, USER);
    expect(result).toBe(true);
  });

  it('returns false when user is plain miembro', async () => {
    const supabase = {
      from: vi.fn().mockImplementation((table: string) => {
        if (table === 'user_roles') {
          return chainable({ data: [{ role_id: MIEMBRO_ROLE_ID }], error: null });
        }
        if (table === 'roles') {
          return chainable({ data: [{ name: 'miembro' }], error: null });
        }
        return chainable({ data: [], error: null });
      }),
    };

    const result = await isAdmin(supabase as never, TENANT, USER);
    expect(result).toBe(false);
  });

  it('returns false when user has no roles', async () => {
    const supabase = {
      from: vi.fn().mockImplementation(() => {
        return chainable({ data: [], error: null });
      }),
    };

    const result = await isAdmin(supabase as never, TENANT, USER);
    expect(result).toBe(false);
  });

  it('returns false when user_roles query returns null data', async () => {
    const supabase = {
      from: vi.fn().mockImplementation(() => {
        return chainable({ data: null, error: null });
      }),
    };

    const result = await isAdmin(supabase as never, TENANT, USER);
    expect(result).toBe(false);
  });
});

describe('memberRepository.listMembers', () => {
  let listMembers: typeof import('../../lib/repositories/memberRepository').listMembers;

  beforeEach(async () => {
    vi.resetModules();
    const mod = await import('../../lib/repositories/memberRepository');
    listMembers = mod.listMembers;
  });

  it('joins users, roles, and user_roles correctly', async () => {
    const supabase = {
      from: vi.fn().mockImplementation((table: string) => {
        if (table === 'users') {
          return chainable({
            data: [
              { id: 'u1', name: 'Alice', email: 'a@b.com', status: 'active', created_at: '2025-01-01' },
              { id: 'u2', name: 'Bob', email: 'b@b.com', status: 'active', created_at: '2025-01-02' },
            ],
            error: null,
          });
        }
        if (table === 'roles') {
          return chainable({
            data: [
              { id: ADMIN_ROLE_ID, name: 'admin_empresa' },
              { id: MIEMBRO_ROLE_ID, name: 'miembro' },
            ],
            error: null,
          });
        }
        if (table === 'user_roles') {
          return chainable({
            data: [
              { user_id: 'u1', role_id: ADMIN_ROLE_ID },
              { user_id: 'u2', role_id: MIEMBRO_ROLE_ID },
            ],
            error: null,
          });
        }
        return chainable({ data: [], error: null });
      }),
    };

    const members = await listMembers(supabase as never, TENANT);
    expect(members).toHaveLength(2);
    expect(members[0].role).toBe('admin_empresa');
    expect(members[1].role).toBe('miembro');
  });

  it('returns empty array when no users found', async () => {
    const supabase = {
      from: vi.fn().mockImplementation(() => {
        return chainable({ data: [], error: null });
      }),
    };

    const members = await listMembers(supabase as never, TENANT);
    expect(members).toEqual([]);
  });

  it('defaults role to miembro when user has no role assignment', async () => {
    const supabase = {
      from: vi.fn().mockImplementation((table: string) => {
        if (table === 'users') {
          return chainable({
            data: [{ id: 'u1', name: 'Solo', email: 's@b.com', status: 'active', created_at: '2025-01-01' }],
            error: null,
          });
        }
        if (table === 'roles') {
          return chainable({ data: [], error: null });
        }
        if (table === 'user_roles') {
          return chainable({ data: [], error: null });
        }
        return chainable({ data: [], error: null });
      }),
    };

    const members = await listMembers(supabase as never, TENANT);
    expect(members).toHaveLength(1);
    expect(members[0].role).toBe('miembro');
  });
});
