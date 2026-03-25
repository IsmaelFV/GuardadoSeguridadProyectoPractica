/**
 * Supabase mock factory for unit tests.
 *
 * Creates a chainable mock that mirrors the Supabase client query-builder API.
 * Each method returns `this` so calls like `.from('x').select('*').eq('a',b)` chain.
 * The final implicit `.then()` resolves to `{ data, error }`.
 */
import { vi } from 'vitest';

export interface MockQueryResult {
  data: unknown;
  error: { message: string } | null;
}

export function createMockSupabase(overrides?: Record<string, MockQueryResult>) {
  const results = new Map<string, MockQueryResult>(
    Object.entries(overrides ?? {}),
  );

  let currentTable = '';

  const builder: Record<string, unknown> = {};

  // Every chaining method returns the builder itself
  const chainMethods = [
    'select', 'insert', 'update', 'delete', 'upsert',
    'eq', 'neq', 'gt', 'gte', 'lt', 'lte', 'in',
    'like', 'ilike', 'is', 'not',
    'order', 'limit', 'range', 'single', 'maybeSingle',
    'filter', 'match', 'or', 'contains', 'overlaps',
    'textSearch', 'csv',
  ];

  for (const m of chainMethods) {
    builder[m] = vi.fn().mockImplementation(() => {
      const result = results.get(currentTable) ?? { data: [], error: null };
      // Return a thenable so await works, but also keep chaining
      const thenable = Object.create(builder);
      thenable.then = (resolve: (_v: MockQueryResult) => void) => {
        resolve(result);
        return thenable;
      };
      return thenable;
    });
  }

  const supabase = {
    from: vi.fn().mockImplementation((table: string) => {
      currentTable = table;
      return builder;
    }),
    auth: {
      getSession: vi.fn().mockResolvedValue({
        data: { session: { user: { id: 'user-1' }, access_token: 'tok' } },
        error: null,
      }),
      getUser: vi.fn().mockResolvedValue({
        data: { user: { id: 'user-1', email: 'test@example.com' } },
        error: null,
      }),
    },
    storage: {
      from: vi.fn().mockReturnValue({
        upload: vi.fn().mockResolvedValue({ data: { path: 'file.pdf' }, error: null }),
        remove: vi.fn().mockResolvedValue({ data: {}, error: null }),
        createSignedUrl: vi.fn().mockResolvedValue({ data: { signedUrl: 'https://signed.url' }, error: null }),
      }),
    },
  };

  return { supabase, builder, setResult: (table: string, result: MockQueryResult) => results.set(table, result) };
}
