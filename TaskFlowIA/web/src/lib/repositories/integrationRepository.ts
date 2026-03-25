import type { SupabaseClient } from '@supabase/supabase-js';
import type {
  Database,
  Integration,
  IntegrationProvider,
  IntegrationStatus,
  Repo,
  RepoEvent,
} from '@lib/supabase/types';
import { z } from 'zod';

type Client = SupabaseClient<Database>;

/* ── Zod schemas ─────────────────────────────────────────── */

export const connectRepoSchema = z.object({
  projectId: z.string().uuid('ID de proyecto inválido'),
  provider: z.enum(['github', 'gitlab'] as const),
  repoUrl: z
    .string()
    .url('URL inválida')
    .max(500),
  repoName: z
    .string()
    .min(1, 'Nombre del repositorio requerido')
    .max(200),
  externalId: z
    .string()
    .min(1, 'ID externo requerido')
    .max(200),
});

export const disconnectRepoSchema = z.object({
  repoId: z.string().uuid('ID de repositorio inválido'),
});

export const toggleIntegrationSchema = z.object({
  integrationId: z.string().uuid('ID de integración inválido'),
  status: z.enum(['active', 'paused'] as const),
});

export type ConnectRepoInput = z.infer<typeof connectRepoSchema>;
export type DisconnectRepoInput = z.infer<typeof disconnectRepoSchema>;
export type ToggleIntegrationInput = z.infer<typeof toggleIntegrationSchema>;

/* ── Labels & helpers ────────────────────────────────────── */

export const PROVIDER_LABELS: Record<IntegrationProvider, string> = {
  github: 'GitHub',
  gitlab: 'GitLab',
  calendar: 'Calendario',
};

export const STATUS_LABELS: Record<IntegrationStatus, string> = {
  active: 'Activa',
  paused: 'Pausada',
  error: 'Error',
};

export const STATUS_COLORS: Record<IntegrationStatus, string> = {
  active: 'var(--color-success, #22c55e)',
  paused: 'var(--color-warning, #eab308)',
  error: 'var(--color-danger, #ef4444)',
};

/* ── Extended types for UI ───────────────────────────────── */

export interface RepoWithEvents extends Repo {
  lastEvent: RepoEvent | null;
  eventCount: number;
}

export interface IntegrationSummary extends Integration {
  repoCount: number;
}

/* ── Queries: Integrations (tenant-level) ────────────────── */

/** List all integrations for the tenant */
export async function listIntegrations(
  supabase: Client,
  tenantId: string,
): Promise<IntegrationSummary[]> {
  const { data: integrations, error } = await supabase
    .from('integrations')
    .select('*')
    .eq('tenant_id', tenantId)
    .order('provider') as unknown as { data: Integration[] | null; error: { message: string } | null };

  if (error) throw new Error(error.message);
  if (!integrations || integrations.length === 0) return [];

  // Count repos per integration (by matching provider + tenant)
  const { data: repos } = await supabase
    .from('repos')
    .select('provider')
    .eq('tenant_id', tenantId) as unknown as { data: { provider: string }[] | null };

  const repoCounts = new Map<string, number>();
  for (const r of repos ?? []) {
    repoCounts.set(r.provider, (repoCounts.get(r.provider) ?? 0) + 1);
  }

  return integrations.map((integ) => ({
    ...integ,
    repoCount: repoCounts.get(integ.provider) ?? 0,
  }));
}

/** Ensure an integration row exists for a provider, or create it */
export async function ensureIntegration(
  supabase: Client,
  tenantId: string,
  provider: 'github' | 'gitlab',
): Promise<Integration> {
  // Try to find existing
  const { data: existing } = await supabase
    .from('integrations')
    .select('*')
    .eq('tenant_id', tenantId)
    .eq('provider', provider)
    .limit(1)
    .single() as unknown as { data: Integration | null };

  if (existing) return existing;

  // Create new
  const { data, error } = await (supabase
    .from('integrations') as ReturnType<Client['from']>)
    .insert({ tenant_id: tenantId, provider, status: 'active', config_json: {} })
    .select('*')
    .single() as unknown as { data: Integration | null; error: { message: string } | null };

  if (error || !data) throw new Error(error?.message ?? 'Error al crear integración');
  return data;
}

/** Toggle integration status between active/paused */
export async function toggleIntegration(
  supabase: Client,
  tenantId: string,
  integrationId: string,
  status: 'active' | 'paused',
): Promise<void> {
  const { error } = await (supabase
    .from('integrations') as ReturnType<Client['from']>)
    .update({ status })
    .eq('id', integrationId)
    .eq('tenant_id', tenantId) as unknown as { error: { message: string } | null };

  if (error) throw new Error(error.message);
}

/* ── Queries: Repos (project-level) ──────────────────────── */

/** List repos linked to a project with latest event */
export async function listProjectRepos(
  supabase: Client,
  projectId: string,
): Promise<RepoWithEvents[]> {
  const { data: repos, error } = await supabase
    .from('repos')
    .select('*')
    .eq('project_id', projectId)
    .order('name') as unknown as { data: Repo[] | null; error: { message: string } | null };

  if (error) throw new Error(error.message);
  if (!repos || repos.length === 0) return [];

  // For each repo, fetch last event + count
  const result: RepoWithEvents[] = [];
  for (const repo of repos) {
    const { data: events, count } = await supabase
      .from('repo_events')
      .select('*', { count: 'exact', head: false })
      .eq('repo_id', repo.id)
      .order('received_at', { ascending: false })
      .limit(1) as unknown as { data: RepoEvent[] | null; count: number | null };

    result.push({
      ...repo,
      lastEvent: events?.[0] ?? null,
      eventCount: count ?? 0,
    });
  }

  return result;
}

/** Connect a repo to a project */
export async function connectRepo(
  supabase: Client,
  tenantId: string,
  input: ConnectRepoInput,
): Promise<Repo> {
  // Ensure the integration exists
  await ensureIntegration(supabase, tenantId, input.provider);

  const { data, error } = await (supabase
    .from('repos') as ReturnType<Client['from']>)
    .insert({
      tenant_id: tenantId,
      project_id: input.projectId,
      provider: input.provider,
      external_id: input.externalId,
      name: input.repoName,
      url: input.repoUrl,
    })
    .select('*')
    .single() as unknown as { data: Repo | null; error: { message: string } | null };

  if (error) {
    if (error.message.includes('uq_repos_provider_external')) {
      throw new Error('Este repositorio ya está vinculado');
    }
    throw new Error(error.message);
  }
  if (!data) throw new Error('Error al vincular repositorio');
  return data;
}

/** Disconnect (remove) a repo */
export async function disconnectRepo(
  supabase: Client,
  tenantId: string,
  repoId: string,
): Promise<void> {
  const { error } = await supabase
    .from('repos')
    .delete()
    .eq('id', repoId)
    .eq('tenant_id', tenantId) as unknown as { error: { message: string } | null };

  if (error) throw new Error(error.message);
}

/** Get recent events for a repo */
export async function listRepoEvents(
  supabase: Client,
  repoId: string,
  limit = 20,
): Promise<RepoEvent[]> {
  const { data, error } = await supabase
    .from('repo_events')
    .select('*')
    .eq('repo_id', repoId)
    .order('received_at', { ascending: false })
    .limit(limit) as unknown as { data: RepoEvent[] | null; error: { message: string } | null };

  if (error) throw new Error(error.message);
  return data ?? [];
}

/* ── RBAC helper ─────────────────────────────────────────── */

/** Check if user is admin_empresa or jefe_proyecto (required for integration management) */
export async function canManageIntegrations(
  supabase: Client,
  tenantId: string,
  userId: string,
): Promise<boolean> {
  const { data } = await supabase
    .from('user_roles')
    .select('role_id')
    .eq('user_id', userId)
    .eq('tenant_id', tenantId) as unknown as { data: { role_id: string }[] | null };

  if (!data?.length) return false;

  const roleIds = data.map((r) => r.role_id);
  const { data: roles } = await supabase
    .from('roles')
    .select('name')
    .in('id', roleIds)
    .eq('tenant_id', tenantId) as unknown as { data: { name: string }[] | null };

  return (roles ?? []).some((r) => r.name === 'admin_empresa' || r.name === 'jefe_proyecto');
}
