/**
 * Vitest global setup — stubs for `import.meta.env` used across modules.
 */
import { vi } from 'vitest';

// Stub import.meta.env used by csrf.ts, server.ts, etc.
vi.stubEnv('SITE', 'https://taskflowai.com');
vi.stubEnv('PUBLIC_SUPABASE_URL', 'https://test.supabase.co');
vi.stubEnv('PUBLIC_SUPABASE_ANON_KEY', 'test-anon-key');
vi.stubEnv('SUPABASE_SERVICE_ROLE_KEY', 'test-service-key');
