import type { SupabaseClient } from '@supabase/supabase-js';
import type { Database, ProjectMember, ProjectRole, User } from '../supabase/types';

type Client = SupabaseClient<Database>;

// ── Return types ─────────────────────────────────────────────

export interface MemberWithUser extends ProjectMember {
  user_name: string;
  user_email: string;
}

// ── Queries ──────────────────────────────────────────────────

/**
 * List project members with user name & email.
 * Joins project_members → users via two queries (Supabase hand-written types
 * don't support nested select generics reliably).
 */
export async function getMembersWithUsers(
  supabase: Client,
  tenantId: string,
  projectId: string,
): Promise<MemberWithUser[]> {
  const { data: members } = await supabase
    .from('project_members')
    .select('*')
    .eq('project_id', projectId)
    .eq('tenant_id', tenantId)
    .order('created_at', { ascending: true }) as { data: ProjectMember[] | null };

  if (!members || members.length === 0) return [];

  const userIds = members.map((m) => m.user_id);
  const { data: users } = await supabase
    .from('users')
    .select('*')
    .in('id', userIds) as { data: User[] | null };

  const userMap = new Map((users ?? []).map((u) => [u.id, u]));

  return members.map((m) => {
    const u = userMap.get(m.user_id);
    return {
      ...m,
      user_name: u?.name ?? 'Desconocido',
      user_email: u?.email ?? '',
    };
  });
}

/**
 * List tenant users that are NOT already members of the given project.
 */
export async function getAvailableUsers(
  supabase: Client,
  tenantId: string,
  projectId: string,
): Promise<Pick<User, 'id' | 'name' | 'email'>[]> {
  // Get current member IDs
  const { data: members } = await supabase
    .from('project_members')
    .select('user_id')
    .eq('project_id', projectId)
    .eq('tenant_id', tenantId) as { data: { user_id: string }[] | null };

  const memberIds = new Set((members ?? []).map((m) => m.user_id));

  // Get all active tenant users
  const { data: users } = await supabase
    .from('users')
    .select('id, name, email')
    .eq('tenant_id', tenantId)
    .eq('status', 'active')
    .order('name', { ascending: true }) as { data: Pick<User, 'id' | 'name' | 'email'>[] | null };

  return (users ?? []).filter((u) => !memberIds.has(u.id));
}

// ── Mutations ────────────────────────────────────────────────

/**
 * Add a user to a project with the given role.
 * RLS INSERT on project_members requires admin_empresa / jefe_proyecto.
 */
export async function addMember(
  supabase: Client,
  tenantId: string,
  projectId: string,
  userId: string,
  role: ProjectRole = 'member',
): Promise<ProjectMember> {
  const { data, error } = await (supabase
    .from('project_members') as ReturnType<Client['from']>)
    .insert({
      project_id: projectId,
      user_id: userId,
      tenant_id: tenantId,
      project_role: role,
    })
    .select('*')
    .single() as unknown as { data: ProjectMember | null; error: { message: string } | null };

  if (error || !data) {
    throw new Error(error?.message ?? 'Error al agregar miembro');
  }
  return data;
}

/**
 * Remove a user from a project.
 * RLS DELETE on project_members requires admin_empresa / jefe_proyecto.
 */
export async function removeMember(
  supabase: Client,
  tenantId: string,
  projectId: string,
  userId: string,
): Promise<void> {
  const { error } = await (supabase
    .from('project_members') as ReturnType<Client['from']>)
    .delete()
    .eq('project_id', projectId)
    .eq('user_id', userId)
    .eq('tenant_id', tenantId) as unknown as { error: { message: string } | null };

  if (error) {
    throw new Error(error.message ?? 'Error al eliminar miembro');
  }
}

/**
 * Change the project role of an existing member.
 * RLS UPDATE on project_members requires admin_empresa / jefe_proyecto.
 */
export async function changeMemberRole(
  supabase: Client,
  tenantId: string,
  projectId: string,
  userId: string,
  newRole: ProjectRole,
): Promise<ProjectMember> {
  const { data, error } = await (supabase
    .from('project_members') as ReturnType<Client['from']>)
    .update({ project_role: newRole })
    .eq('project_id', projectId)
    .eq('user_id', userId)
    .eq('tenant_id', tenantId)
    .select('*')
    .single() as unknown as { data: ProjectMember | null; error: { message: string } | null };

  if (error || !data) {
    throw new Error(error?.message ?? 'Error al cambiar rol');
  }
  return data;
}
