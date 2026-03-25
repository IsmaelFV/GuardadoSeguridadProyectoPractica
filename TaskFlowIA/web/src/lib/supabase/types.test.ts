import { describe, it, expect } from 'vitest';
import type {
  Database,
  Tenant,
  User,
  TaskStatus,
  TaskPriority,
  TenantPlan,
  ProjectRole,
} from '../supabase/types';

describe('Database types', () => {
  it('Tenant row matches expected shape', () => {
    const tenant: Tenant = {
      id: '00000000-0000-0000-0000-000000000001',
      name: 'Acme Corp',
      plan: 'pro',
      status: 'active',
      created_at: new Date().toISOString(),
    };
    expect(tenant.plan).toBe('pro');
  });

  it('User row matches expected shape', () => {
    const user: User = {
      id: '00000000-0000-0000-0000-000000000002',
      tenant_id: '00000000-0000-0000-0000-000000000001',
      name: 'John',
      email: 'john@acme.com',
      status: 'active',
      created_at: new Date().toISOString(),
    };
    expect(user.email).toContain('@');
  });

  it('Task enums are correctly typed', () => {
    const status: TaskStatus = 'in_progress';
    const priority: TaskPriority = 'urgent';
    expect(status).toBe('in_progress');
    expect(priority).toBe('urgent');
  });

  it('enum union types accept valid values', () => {
    const plan: TenantPlan = 'enterprise';
    const role: ProjectRole = 'viewer';
    expect(plan).toBe('enterprise');
    expect(role).toBe('viewer');
  });

  it('Database interface has all expected tables', () => {
    // This is a compile-time check — if the type is wrong, TS will fail
    type TableNames = keyof Database['public']['Tables'];
    const tables: TableNames[] = [
      'tenants', 'users', 'roles', 'permissions', 'user_roles',
      'role_permissions', 'projects', 'project_members', 'milestones',
      'tasks', 'task_comments', 'time_entries', 'timers', 'notifications',
      'integrations', 'repos', 'repo_events', 'invoices', 'invoice_lines',
      'task_attachments',
    ];
    expect(tables).toHaveLength(20);
  });

  it('Database interface has RLS helper functions', () => {
    type FnNames = keyof Database['public']['Functions'];
    const fns: FnNames[] = ['get_my_tenant_id', 'user_has_role', 'is_project_member'];
    expect(fns).toHaveLength(3);
  });
});
