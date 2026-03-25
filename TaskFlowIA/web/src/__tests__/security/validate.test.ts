/**
 * Tests for Zod validation schemas and parseBody / parseQuery helpers.
 */
import { describe, it, expect } from 'vitest';
import { schemas, parseBody, parseQuery } from '../../lib/security/validate';

// ── Schema validation tests ─────────────────────────────────

describe('schemas.taskCreate', () => {
  it('accepts valid payload', () => {
    const result = schemas.taskCreate.safeParse({
      project_id: 'proj-1',
      title: 'New task',
    });
    expect(result.success).toBe(true);
  });

  it('applies defaults for status and priority', () => {
    const result = schemas.taskCreate.safeParse({
      project_id: 'proj-1',
      title: 'New task',
    });
    expect(result.success).toBe(true);
    if (result.success) {
      expect(result.data.status).toBe('todo');
      expect(result.data.priority).toBe('medium');
    }
  });

  it('rejects empty title', () => {
    const result = schemas.taskCreate.safeParse({
      project_id: 'proj-1',
      title: '',
    });
    expect(result.success).toBe(false);
  });

  it('rejects invalid status enum', () => {
    const result = schemas.taskCreate.safeParse({
      project_id: 'proj-1',
      title: 'Task',
      status: 'invalid_status',
    });
    expect(result.success).toBe(false);
  });

  it('rejects missing project_id', () => {
    const result = schemas.taskCreate.safeParse({ title: 'Task' });
    expect(result.success).toBe(false);
  });
});

describe('schemas.memberInvite', () => {
  it('accepts valid email + role', () => {
    const result = schemas.memberInvite.safeParse({
      email: 'user@example.com',
      role: 'admin_empresa',
    });
    expect(result.success).toBe(true);
  });

  it('defaults role to miembro', () => {
    const result = schemas.memberInvite.safeParse({
      email: 'user@example.com',
    });
    expect(result.success).toBe(true);
    if (result.success) {
      expect(result.data.role).toBe('miembro');
    }
  });

  it('rejects invalid email', () => {
    const result = schemas.memberInvite.safeParse({
      email: 'not-an-email',
      role: 'miembro',
    });
    expect(result.success).toBe(false);
  });

  it('rejects invalid role', () => {
    const result = schemas.memberInvite.safeParse({
      email: 'user@example.com',
      role: 'superadmin',
    });
    expect(result.success).toBe(false);
  });
});

describe('schemas.invoiceCreate', () => {
  it('accepts valid invoice payload', () => {
    const result = schemas.invoiceCreate.safeParse({
      project_id: 'proj-1',
      customer: 'ACME Corp',
      period_start: '2025-01-01',
      period_end: '2025-01-31',
      rate_per_hour: 50,
    });
    expect(result.success).toBe(true);
  });

  it('rejects bad date format', () => {
    const result = schemas.invoiceCreate.safeParse({
      project_id: 'proj-1',
      customer: 'ACME',
      period_start: '01-2025-01',
      period_end: '2025-01-31',
      rate_per_hour: 50,
    });
    expect(result.success).toBe(false);
  });

  it('rejects zero rate', () => {
    const result = schemas.invoiceCreate.safeParse({
      project_id: 'proj-1',
      customer: 'ACME',
      period_start: '2025-01-01',
      period_end: '2025-01-31',
      rate_per_hour: 0,
    });
    expect(result.success).toBe(false);
  });

  it('rejects negative rate', () => {
    const result = schemas.invoiceCreate.safeParse({
      project_id: 'proj-1',
      customer: 'ACME',
      period_start: '2025-01-01',
      period_end: '2025-01-31',
      rate_per_hour: -10,
    });
    expect(result.success).toBe(false);
  });
});

describe('schemas.timeManual', () => {
  it('accepts valid manual entry', () => {
    const result = schemas.timeManual.safeParse({
      task_id: 'task-1',
      date: '2025-06-10',
      minutes: 60,
    });
    expect(result.success).toBe(true);
  });

  it('rejects minutes > 1440', () => {
    const result = schemas.timeManual.safeParse({
      task_id: 'task-1',
      date: '2025-06-10',
      minutes: 1441,
    });
    expect(result.success).toBe(false);
  });

  it('rejects minutes < 1', () => {
    const result = schemas.timeManual.safeParse({
      task_id: 'task-1',
      date: '2025-06-10',
      minutes: 0,
    });
    expect(result.success).toBe(false);
  });
});

describe('schemas.projectMemberAdd', () => {
  it('accepts valid add with default role', () => {
    const result = schemas.projectMemberAdd.safeParse({
      project_id: 'proj-1',
      user_id: 'user-1',
    });
    expect(result.success).toBe(true);
    if (result.success) {
      expect(result.data.role).toBe('member');
    }
  });

  it('rejects invalid project role', () => {
    const result = schemas.projectMemberAdd.safeParse({
      project_id: 'proj-1',
      user_id: 'user-1',
      role: 'superadmin',
    });
    expect(result.success).toBe(false);
  });
});

// ── parseBody tests ─────────────────────────────────────────

describe('parseBody', () => {
  it('returns parsed data on valid JSON', async () => {
    const req = new Request('http://localhost/api/test', {
      method: 'POST',
      body: JSON.stringify({ task_id: 'task-1' }),
      headers: { 'Content-Type': 'application/json' },
    });
    const result = await parseBody(req, schemas.timeStart);
    expect(result.ok).toBe(true);
    if (result.ok) {
      expect(result.data.task_id).toBe('task-1');
    }
  });

  it('returns 400 on invalid JSON', async () => {
    const req = new Request('http://localhost/api/test', {
      method: 'POST',
      body: 'not json',
      headers: { 'Content-Type': 'text/plain' },
    });
    const result = await parseBody(req, schemas.timeStart);
    expect(result.ok).toBe(false);
    if (!result.ok) {
      expect(result.error.status).toBe(400);
    }
  });

  it('returns 400 on schema violation', async () => {
    const req = new Request('http://localhost/api/test', {
      method: 'POST',
      body: JSON.stringify({ wrong_field: true }),
      headers: { 'Content-Type': 'application/json' },
    });
    const result = await parseBody(req, schemas.timeStart);
    expect(result.ok).toBe(false);
    if (!result.ok) {
      expect(result.error.status).toBe(400);
      const body = await result.error.json();
      expect(body.details).toBeDefined();
    }
  });
});

// ── parseQuery tests ────────────────────────────────────────

describe('parseQuery', () => {
  it('parses query params against schema', () => {
    const url = new URL('http://localhost/api/comments?task_id=task-1');
    const result = parseQuery(url, schemas.commentList);
    expect(result.ok).toBe(true);
    if (result.ok) {
      expect(result.data.task_id).toBe('task-1');
    }
  });

  it('returns error on missing required param', () => {
    const url = new URL('http://localhost/api/comments');
    const result = parseQuery(url, schemas.commentList);
    expect(result.ok).toBe(false);
    if (!result.ok) {
      expect(result.error.status).toBe(400);
    }
  });
});
