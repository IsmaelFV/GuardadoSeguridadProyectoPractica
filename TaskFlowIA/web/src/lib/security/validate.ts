/**
 * Centralized Zod schemas for API request validation.
 *
 * Every POST/PUT/PATCH/DELETE API route should parse the request body
 * through its corresponding schema before processing.
 *
 * Usage in an API route:
 *   import { parseBody, schemas } from '@lib/security/validate';
 *   const parsed = await parseBody(request, schemas.taskCreate);
 *   if (!parsed.ok) return parsed.error; // Response with 400
 */

import { z } from 'zod';

// ── Reusable primitives ──────────────────────────────────────

const uuid = z.string().trim().min(1);
const dateStr = z.string().regex(/^\d{4}-\d{2}-\d{2}$/, 'Formato YYYY-MM-DD requerido');
const optionalDate = z.string().regex(/^\d{4}-\d{2}-\d{2}$/).nullable().optional();

// ── Task schemas ─────────────────────────────────────────────

const taskStatuses = ['todo', 'in_progress', 'done', 'blocked', 'cancelled'] as const;
const taskPriorities = ['low', 'medium', 'high', 'urgent'] as const;

const taskCreate = z.object({
  project_id: uuid,
  title: z.string().trim().min(1, 'El título es obligatorio').max(500),
  status: z.enum(taskStatuses).default('todo'),
  priority: z.enum(taskPriorities).default('medium'),
  estimate_minutes: z.number().int().positive().nullable().optional(),
  due_date: optionalDate,
  assignee_id: uuid.nullable().optional(),
  parent_task_id: uuid.nullable().optional(),
});

const taskUpdate = z.object({
  id: uuid,
  title: z.string().trim().min(1).max(500).optional(),
  status: z.enum(taskStatuses).optional(),
  priority: z.enum(taskPriorities).optional(),
  estimate_minutes: z.number().int().positive().nullable().optional(),
  due_date: optionalDate,
  assignee_id: uuid.nullable().optional(),
});

const taskAssign = z.object({
  id: uuid,
  assignee_id: uuid.nullable(),
});

const taskStatus = z.object({
  id: uuid,
  status: z.enum(taskStatuses),
});

// ── Time tracking schemas ────────────────────────────────────

const timeStart = z.object({
  task_id: uuid,
});

const timeStop = z.object({
  timer_id: uuid,
});

const timeManual = z.object({
  task_id: uuid,
  date: dateStr,
  minutes: z.number().int().min(1).max(1440),
  note: z.string().max(2000).optional(),
});

const timeUpdate = z.object({
  entry_id: uuid,
  minutes: z.number().int().min(1).max(1440).optional(),
  note: z.string().max(2000).nullable().optional(),
});

const timeDelete = z.object({
  entry_id: uuid,
});

const timeApprovalAction = z.object({
  entry_id: uuid,
});

// ── Comment schemas ──────────────────────────────────────────

const commentCreate = z.object({
  task_id: uuid,
  body: z.string().trim().min(1, 'El comentario no puede estar vacío').max(5000),
});

const commentDelete = z.object({
  id: uuid,
});

const commentList = z.object({
  task_id: uuid,
});

// ── Members schemas ──────────────────────────────────────────

const tenantRoles = ['admin_empresa', 'jefe_proyecto', 'miembro', 'cliente'] as const;

const memberInvite = z.object({
  email: z.string().trim().email('Email inválido'),
  role: z.enum(tenantRoles).default('miembro'),
});

const memberRole = z.object({
  user_id: uuid,
  role: z.enum(tenantRoles),
});

const memberRemove = z.object({
  user_id: uuid,
});

// ── Project schemas ──────────────────────────────────────────

const projectStatuses = ['active', 'paused', 'completed', 'archived'] as const;

const projectCreate = z.object({
  name: z.string().trim().min(1, 'El nombre es obligatorio').max(200),
  client_name: z.string().trim().max(200).nullable().optional(),
  status: z.enum(projectStatuses).default('active'),
  start_date: optionalDate,
  end_date_est: optionalDate,
  budget_hours: z.number().min(0).nullable().optional(),
});

const projectUpdate = z.object({
  id: uuid,
  name: z.string().trim().min(1).max(200).optional(),
  client_name: z.string().trim().max(200).nullable().optional(),
  status: z.enum(projectStatuses).optional(),
  start_date: optionalDate,
  end_date_est: optionalDate,
  budget_hours: z.number().min(0).nullable().optional(),
});

// ── Project members schemas ──────────────────────────────────

const projectRoles = ['owner', 'manager', 'member', 'viewer'] as const;

const projectMemberAdd = z.object({
  project_id: uuid,
  user_id: uuid,
  role: z.enum(projectRoles).default('member'),
});

const projectMemberRole = z.object({
  project_id: uuid,
  user_id: uuid,
  role: z.enum(projectRoles),
});

const projectMemberRemove = z.object({
  project_id: uuid,
  user_id: uuid,
});

// ── Notifications schemas ────────────────────────────────────

const notificationRead = z.object({
  id: uuid,
});

// ── Attachments schemas ──────────────────────────────────────

const attachmentDelete = z.object({
  attachment_id: uuid,
});

// ── AI schemas ───────────────────────────────────────────────

const aiEstimate = z.object({
  task_id: uuid,
  apply: z.boolean().optional(),
});

const aiSubtasks = z.object({
  task_id: uuid,
  apply: z.boolean().optional(),
});

const aiSummarize = z.object({
  project_id: uuid,
});

// ── Invoice schemas ──────────────────────────────────────────

const invoiceCreate = z.object({
  project_id: uuid,
  customer: z.string().trim().min(1, 'El cliente es obligatorio').max(200),
  period_start: dateStr,
  period_end: dateStr,
  rate_per_hour: z.number().positive('La tarifa debe ser mayor a 0'),
});

// ── Export ────────────────────────────────────────────────────

export const schemas = {
  taskCreate,
  taskUpdate,
  taskAssign,
  taskStatus,
  timeStart,
  timeStop,
  timeManual,
  timeUpdate,
  timeDelete,
  timeApprovalAction,
  commentCreate,
  commentDelete,
  commentList,
  memberInvite,
  memberRole,
  memberRemove,
  projectCreate,
  projectUpdate,
  projectMemberAdd,
  projectMemberRole,
  projectMemberRemove,
  notificationRead,
  attachmentDelete,
  aiEstimate,
  aiSubtasks,
  aiSummarize,
  invoiceCreate,
} as const;

// ── Helper: parse JSON body with Zod schema ──────────────────

type ParseResult<T> =
  | { ok: true; data: T }
  | { ok: false; error: Response };

export async function parseBody<T>(
  request: Request,
  schema: z.ZodSchema<T>,
): Promise<ParseResult<T>> {
  let raw: unknown;
  try {
    raw = await request.json();
  } catch {
    return {
      ok: false,
      error: new Response(
        JSON.stringify({ error: 'JSON inválido' }),
        { status: 400, headers: { 'Content-Type': 'application/json' } },
      ),
    };
  }

  const result = schema.safeParse(raw);
  if (!result.success) {
    const issues = result.error.issues.map((i) => `${i.path.join('.')}: ${i.message}`);
    return {
      ok: false,
      error: new Response(
        JSON.stringify({ error: 'Datos inválidos', details: issues }),
        { status: 400, headers: { 'Content-Type': 'application/json' } },
      ),
    };
  }

  return { ok: true, data: result.data };
}

/**
 * Parse URL search params against a Zod schema (for GET endpoints).
 */
export function parseQuery<T>(
  url: URL,
  schema: z.ZodSchema<T>,
): ParseResult<T> {
  const raw = Object.fromEntries(url.searchParams.entries());
  const result = schema.safeParse(raw);
  if (!result.success) {
    const issues = result.error.issues.map((i) => `${i.path.join('.')}: ${i.message}`);
    return {
      ok: false,
      error: new Response(
        JSON.stringify({ error: 'Parámetros inválidos', details: issues }),
        { status: 400, headers: { 'Content-Type': 'application/json' } },
      ),
    };
  }
  return { ok: true, data: result.data };
}
