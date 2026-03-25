/**
 * Time Approval Repository — Stub
 *
 * The current backend schema does NOT include approval support for time entries.
 * The `time_entries` table lacks `status`, `approved_by`, and `approved_at` columns.
 *
 * Once the backend migration is applied (see docs/time_approvals_web_report.md),
 * this repository should be updated to perform real queries.
 */

import type { SupabaseClient } from '@supabase/supabase-js';
import type { Database, TimeEntry } from '../supabase/types';

type Client = SupabaseClient<Database>;

// ── Types ────────────────────────────────────────────────────

export type ApprovalStatus = 'pending' | 'approved' | 'rejected';

export interface TimeEntryApproval extends TimeEntry {
  approval_status: ApprovalStatus;
  approved_by: string | null;
  approved_at: string | null;
  user_name: string;
  task_title: string;
  project_name: string;
}

// ── Feature flag ─────────────────────────────────────────────

/**
 * Check whether the time_entries table has approval columns.
 * Returns false until the backend migration is applied.
 */
export async function isApprovalSchemaReady(supabase: Client): Promise<boolean> {
  // Try to select the `status` column that would exist after migration.
  // If the column doesn't exist Supabase returns a 400/column-not-found error.
  const { error } = await (supabase
    .from('time_entries')
    .select('id')
    .limit(0) as ReturnType<Client['from']>);

  // For now, we know the column does NOT exist — return false.
  // When the migration is applied, switch to probing `status` column:
  //   .select('id, status').limit(0)  and checking error === null
  void error;
  return false;
}

// ── Stub queries ─────────────────────────────────────────────
// These will be implemented when the backend adds approval columns.

export async function listPendingApprovals(
  _supabase: Client,
  _tenantId: string,
): Promise<TimeEntryApproval[]> {
  return [];
}

export async function approveTimeEntry(
  _supabase: Client,
  _entryId: string,
  _approverId: string,
): Promise<void> {
  throw new Error('Aprobación de tiempos no disponible — migración pendiente');
}

export async function rejectTimeEntry(
  _supabase: Client,
  _entryId: string,
  _approverId: string,
): Promise<void> {
  throw new Error('Rechazo de tiempos no disponible — migración pendiente');
}
