/**
 * Centralized RBAC permission system.
 *
 * Roles (tenant-level):
 *   admin_empresa   – Full admin
 *   jefe_proyecto    – Project manager
 *   miembro          – Team member
 *   cliente          – Read-only client
 *
 * This module provides:
 *   - getUserRole()  → resolve tenant role from user_roles + roles tables
 *   - Permission matrix constants
 *   - Guard helpers for pages (can*, has*)
 *   - Sidebar filtering by role
 */

import type { SupabaseClient } from '@supabase/supabase-js';
import type { Database } from '../supabase/types';

type Client = SupabaseClient<Database>;

// ── Role types ───────────────────────────────────────────────

export const TENANT_ROLES = ['admin_empresa', 'jefe_proyecto', 'miembro', 'cliente'] as const;
export type TenantRole = (typeof TENANT_ROLES)[number];

export const ROLE_LABELS: Record<TenantRole, string> = {
  admin_empresa: 'Administrador',
  jefe_proyecto: 'Jefe de Proyecto',
  miembro: 'Miembro',
  cliente: 'Cliente',
};

// ── Permission matrix ────────────────────────────────────────

/** Defines what each role CAN do. */
const PERMISSION_MATRIX: Record<TenantRole, Set<string>> = {
  admin_empresa: new Set([
    'manage_company',        // Gestión de empresa (plan/branding/usuarios)
    'create_edit_projects',  // Crear/editar proyectos
    'view_all_projects',     // Ver todos los proyectos del tenant
    'access_assigned_projects', // Acceder a proyectos asignados
    'create_edit_tasks',     // Crear/editar tareas
    'log_time',              // Registrar tiempo
    'approve_hours',         // Aprobar horas
    'view_advanced_reports', // Ver reportes avanzados
    'manage_integrations',   // Gestionar integraciones Git/Calendar
    'configure_notifications', // Configurar notificaciones
    'manage_members',        // Gestión de equipo
    'view_invoices',         // Ver facturas
    'manage_subscriptions',  // Gestionar suscripciones
  ]),
  jefe_proyecto: new Set([
    'create_edit_projects',
    'view_all_projects',     // con flag especial: por defecto solo asignados
    'access_assigned_projects',
    'create_edit_tasks',
    'log_time',
    'approve_hours',
    'view_advanced_reports',
    'manage_integrations',
    'configure_notifications', // por proyecto
    'view_invoices',
  ]),
  miembro: new Set([
    'access_assigned_projects',
    'create_edit_tasks',     // solo en proyectos asignados
    'log_time',
    'view_own_reports',      // reportes propios
    'configure_own_notifications', // preferencias personales
  ]),
  cliente: new Set([
    'access_assigned_projects', // limitado, solo lectura
    'view_summary_reports',     // resumen
  ]),
};

// ── Role resolution ──────────────────────────────────────────

/**
 * Resolve the tenant role for a user.
 * Joins user_roles → roles to get the role name.
 * Falls back to 'miembro' if no role is assigned.
 */
export async function getUserRole(
  supabase: Client,
  tenantId: string,
  userId: string,
): Promise<TenantRole> {
  const { data: userRoles } = await supabase
    .from('user_roles')
    .select('role_id')
    .eq('user_id', userId)
    .eq('tenant_id', tenantId) as unknown as { data: { role_id: string }[] | null };

  if (!userRoles || userRoles.length === 0) return 'miembro';

  const roleIds = userRoles.map((r) => r.role_id);
  const { data: roles } = await supabase
    .from('roles')
    .select('name')
    .in('id', roleIds)
    .eq('tenant_id', tenantId) as unknown as { data: { name: string }[] | null };

  if (!roles || roles.length === 0) return 'miembro';

  // Priority: admin > jefe > miembro > cliente
  const names = roles.map((r) => r.name);
  if (names.includes('admin_empresa')) return 'admin_empresa';
  if (names.includes('jefe_proyecto')) return 'jefe_proyecto';
  if (names.includes('cliente')) return 'cliente';
  return 'miembro';
}

// ── Permission checks ────────────────────────────────────────

export function hasPermission(role: TenantRole, permission: string): boolean {
  return PERMISSION_MATRIX[role]?.has(permission) ?? false;
}

export function canManageCompany(role: TenantRole): boolean {
  return hasPermission(role, 'manage_company');
}

export function canCreateProjects(role: TenantRole): boolean {
  return hasPermission(role, 'create_edit_projects');
}

export function canViewAllProjects(role: TenantRole): boolean {
  return hasPermission(role, 'view_all_projects');
}

export function canCreateTasks(role: TenantRole): boolean {
  return hasPermission(role, 'create_edit_tasks');
}

export function canLogTime(role: TenantRole): boolean {
  return hasPermission(role, 'log_time');
}

export function canApproveHours(role: TenantRole): boolean {
  return hasPermission(role, 'approve_hours');
}

export function canViewAdvancedReports(role: TenantRole): boolean {
  return hasPermission(role, 'view_advanced_reports');
}

export function canManageIntegrations(role: TenantRole): boolean {
  return hasPermission(role, 'manage_integrations');
}

export function canManageMembers(role: TenantRole): boolean {
  return hasPermission(role, 'manage_members');
}

export function canViewInvoices(role: TenantRole): boolean {
  return hasPermission(role, 'view_invoices');
}

export function canManageSubscriptions(role: TenantRole): boolean {
  return hasPermission(role, 'manage_subscriptions');
}

// ── Sidebar configuration ────────────────────────────────────

export interface NavItem {
  href: string;
  label: string;
  icon: string;
}

export interface NavSection {
  title: string;
  items: NavItem[];
}

/**
 * Returns the sidebar navigation sections filtered by role.
 */
export function getNavSectionsForRole(role: TenantRole): NavSection[] {
  const sections: NavSection[] = [];

  // WORKSPACE section — always present
  const workspace: NavItem[] = [
    { href: '/app', label: 'Dashboard', icon: 'dashboard' },
  ];

  // Proyectos — all roles can see (admin/jefe all, miembro/cliente only assigned)
  workspace.push({ href: '/app/projects', label: 'Proyectos', icon: 'projects' });

  // Tareas — admin, jefe, miembro (no cliente)
  if (role !== 'cliente') {
    workspace.push({ href: '/app/tasks', label: 'Tareas', icon: 'tasks' });
  }

  // Tiempo — admin, jefe, miembro (no cliente)
  if (canLogTime(role)) {
    workspace.push({ href: '/app/time', label: 'Tiempo', icon: 'time' });
  }

  // Reportes — todos con variaciones
  workspace.push({ href: '/app/reports', label: 'Reportes', icon: 'reports' });

  // Gestión de equipo — solo admin
  if (canManageMembers(role)) {
    workspace.push({ href: '/app/members', label: 'Gestión de Equipo', icon: 'members' });
  }

  sections.push({ title: 'WORKSPACE', items: workspace });

  // ENTREGA section — admin and jefe
  if (role === 'admin_empresa' || role === 'jefe_proyecto') {
    const entrega: NavItem[] = [
      { href: '/app/ai', label: 'Asistente IA', icon: 'ai' },
    ];

    if (canManageIntegrations(role)) {
      entrega.push({ href: '/app/integrations', label: 'Integraciones', icon: 'integrations' });
    }

    if (canViewInvoices(role)) {
      entrega.push({ href: '/app/invoices', label: 'Facturas', icon: 'invoices' });
    }

    if (canManageSubscriptions(role)) {
      entrega.push({ href: '/app/suscripciones', label: 'Suscripciones', icon: 'subscriptions' });
    }

    sections.push({ title: 'ENTREGA', items: entrega });
  }

  // CONTROL section
  const control: NavItem[] = [
    { href: '/app/notifications', label: 'Notificaciones', icon: 'notifications' },
  ];

  // Settings — admin always, jefe per project, miembro own preferences
  if (role !== 'cliente') {
    control.push({ href: '/app/settings', label: 'Ajustes', icon: 'settings' });
  }

  sections.push({ title: 'CONTROL', items: control });

  return sections;
}
