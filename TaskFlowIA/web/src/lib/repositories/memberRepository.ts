import type { SupabaseClient } from '@supabase/supabase-js';
import type { Database, User, Role, UserRole } from '../supabase/types';

type Client = SupabaseClient<Database>;

// ── Types ────────────────────────────────────────────────────

export interface TenantMember {
  id: string;
  name: string;
  email: string;
  status: string;
  role: string;
  created_at: string;
}

/** Roles válidos a nivel de tenant */
export const TENANT_ROLES = ['admin_empresa', 'jefe_proyecto', 'miembro', 'cliente'] as const;
export type TenantRole = (typeof TENANT_ROLES)[number];

export const ROLE_LABELS: Record<string, string> = {
  admin_empresa: 'Administrador',
  jefe_proyecto: 'Jefe de proyecto',
  miembro: 'Miembro',
  cliente: 'Cliente',
};

// ── Queries ──────────────────────────────────────────────────

/**
 * List all tenant members with their assigned role.
 * Joins users → user_roles → roles manually (3 queries).
 */
export async function listMembers(
  supabase: Client,
  tenantId: string,
): Promise<TenantMember[]> {
  // 1. Users
  const { data: users } = await supabase
    .from('users')
    .select('id, name, email, status, created_at')
    .eq('tenant_id', tenantId)
    .order('name', { ascending: true }) as { data: Pick<User, 'id' | 'name' | 'email' | 'status' | 'created_at'>[] | null };

  if (!users || users.length === 0) return [];

  // 2. Roles
  const { data: roles } = await supabase
    .from('roles')
    .select('id, name')
    .eq('tenant_id', tenantId) as { data: Pick<Role, 'id' | 'name'>[] | null };

  const roleMap = new Map((roles ?? []).map((r) => [r.id, r.name]));

  // 3. User→role assignments
  const { data: userRoles } = await supabase
    .from('user_roles')
    .select('user_id, role_id')
    .eq('tenant_id', tenantId) as { data: Pick<UserRole, 'user_id' | 'role_id'>[] | null };

  const userRoleMap = new Map<string, string>();
  for (const ur of userRoles ?? []) {
    userRoleMap.set(ur.user_id, roleMap.get(ur.role_id) ?? 'miembro');
  }

  return users.map((u) => ({
    id: u.id,
    name: u.name,
    email: u.email,
    status: u.status,
    role: userRoleMap.get(u.id) ?? 'miembro',
    created_at: u.created_at,
  }));
}

/**
 * Check if a user holds admin_empresa or jefe_proyecto role within the tenant.
 */
export async function isAdmin(
  supabase: Client,
  tenantId: string,
  userId: string,
): Promise<boolean> {
  const { data } = await supabase
    .from('user_roles')
    .select('role_id')
    .eq('user_id', userId)
    .eq('tenant_id', tenantId) as unknown as { data: { role_id: string }[] | null };

  if (!data || data.length === 0) return false;

  const roleIds = data.map((r) => r.role_id);
  const { data: roles } = await supabase
    .from('roles')
    .select('name')
    .in('id', roleIds)
    .eq('tenant_id', tenantId) as unknown as { data: { name: string }[] | null };

  return (roles ?? []).some((r) => r.name === 'admin_empresa' || r.name === 'jefe_proyecto');
}

// ── Mutations ────────────────────────────────────────────────

/**
 * Invite a new member to the tenant workspace.
 *
 * Uses the Supabase admin API (service_role) to create a new auth user
 * and assign them to the tenant. The auth trigger auto-creates the
 * public.users row. We then ensure the correct role is assigned.
 */
export async function inviteMember(
  serviceClient: Client,
  tenantId: string,
  email: string,
  role: TenantRole = 'miembro',
): Promise<{ userId: string; message: string }> {
  // 1. Create auth user with service_role (bypasses email confirmation)
  const { data: created, error: createError } = await serviceClient.auth.admin.createUser({
    email,
    email_confirm: true,
    user_metadata: {
      name: email.split('@')[0],
      tenant_id: tenantId,
    },
  });

  if (createError) {
    // Handle "user already exists" gracefully
    if (createError.message?.includes('already been registered') ||
        createError.message?.includes('already exists')) {
      throw new Error(`El email ${email} ya está registrado`);
    }
    throw new Error(createError.message ?? 'Error al crear usuario');
  }

  const newUserId = created.user.id;

  // 2. The auth trigger should create public.users + assign default role.
  //    But we need to ensure the CORRECT role is assigned (not just default).
  //    Wait a moment for the trigger to execute, then fix the role.
  //    Insert user row manually as fallback (trigger might not fire on admin.createUser).
  const { error: upsertError } = await (serviceClient
    .from('users') as ReturnType<Client['from']>)
    .upsert({
      id: newUserId,
      tenant_id: tenantId,
      name: email.split('@')[0],
      email,
      status: 'active',
    }, { onConflict: 'id' }) as unknown as { error: { message: string } | null };

  if (upsertError) {
    throw new Error(`Usuario auth creado pero error al crear perfil: ${upsertError.message}`);
  }

  // 3. Assign the requested role (reuse changeRole logic)
  await changeRole(serviceClient, tenantId, newUserId, role);

  return { userId: newUserId, message: `Miembro ${email} añadido como ${ROLE_LABELS[role]}` };
}

/**
 * Remove a member from the tenant.
 * Uses service-role client to bypass RLS for deletion.
 * 1. Delete user_roles
 * 2. Delete user row
 */
export async function removeMember(
  serviceClient: Client,
  tenantId: string,
  userId: string,
): Promise<void> {
  // Delete role assignments first
  const { error: roleError } = await (serviceClient
    .from('user_roles') as ReturnType<Client['from']>)
    .delete()
    .eq('tenant_id', tenantId)
    .eq('user_id', userId) as unknown as { error: { message: string } | null };

  if (roleError) throw new Error(roleError.message);

  // Delete user row
  const { error: userError } = await (serviceClient
    .from('users') as ReturnType<Client['from']>)
    .delete()
    .eq('id', userId)
    .eq('tenant_id', tenantId) as unknown as { error: { message: string } | null };

  if (userError) throw new Error(userError.message);
}

/**
 * Change a member's tenant-level role.
 * Uses service-role client to bypass RLS for user_roles writes.
 * 1. Find or create role row
 * 2. Delete existing assignments
 * 3. Insert new assignment
 */
export async function changeRole(
  serviceClient: Client,
  tenantId: string,
  userId: string,
  newRole: TenantRole,
): Promise<void> {
  // Find role ID by name
  const { data: roleRows } = await serviceClient
    .from('roles')
    .select('id')
    .eq('tenant_id', tenantId)
    .eq('name', newRole)
    .limit(1) as unknown as { data: { id: string }[] | null };

  let roleId: string;

  if (roleRows && roleRows.length > 0) {
    roleId = roleRows[0].id;
  } else {
    // Create role if it doesn't exist
    const { data: inserted, error: insertErr } = await (serviceClient
      .from('roles') as ReturnType<Client['from']>)
      .insert({ tenant_id: tenantId, name: newRole })
      .select('id')
      .single() as unknown as { data: { id: string } | null; error: { message: string } | null };

    if (insertErr || !inserted) throw new Error(insertErr?.message ?? 'Error al crear rol');
    roleId = inserted.id;
  }

  // Delete existing user_roles
  const { error: delErr } = await (serviceClient
    .from('user_roles') as ReturnType<Client['from']>)
    .delete()
    .eq('tenant_id', tenantId)
    .eq('user_id', userId) as unknown as { error: { message: string } | null };

  if (delErr) throw new Error(delErr.message);

  // Insert new assignment
  const { error: insErr } = await (serviceClient
    .from('user_roles') as ReturnType<Client['from']>)
    .insert({ user_id: userId, role_id: roleId, tenant_id: tenantId }) as unknown as { error: { message: string } | null };

  if (insErr) throw new Error(insErr.message);
}
