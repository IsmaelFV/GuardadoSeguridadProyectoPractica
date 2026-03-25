# Módulo de Miembros e Invitaciones — Web

## Resumen

Se implementó la gestión de miembros a nivel de tenant (workspace) para la plataforma web:

- **Listado de miembros** con nombre, email, estado y rol.
- **Invitar por email** — llama a la Edge Function `invite-member` (service_role).
- **Cambiar rol** — admin_empresa, jefe_proyecto, miembro.
- **Eliminar miembro** — elimina user_roles + users row.
- **RBAC estricto** — solo admin_empresa/jefe_proyecto acceden a la página y endpoints.

## Arquitectura

### Backend (existente)

| Tabla | Columnas clave |
|---|---|
| `users` | id, tenant_id, name, email, status, created_at |
| `roles` | id, tenant_id, name — unique(tenant_id, name) |
| `user_roles` | user_id, role_id, tenant_id — PK compuesto |

| RLS Policy | Tabla | Condición |
|---|---|---|
| SELECT | users | tenant_id = get_my_tenant_id() |
| UPDATE | users | self OR admin_empresa |
| INSERT | users | admin_empresa |
| SELECT | user_roles | tenant_id = get_my_tenant_id() |
| ALL | user_roles | admin_empresa |

**Edge Function `invite-member`**: recibe `{ email, role, tenantId }` + Authorization header. Verifica permisos del caller, luego usa `adminClient.auth.admin.inviteUserByEmail()` con service_role para crear auth.user y enviar email de invitación. El auth trigger (`handle_new_auth_user`) crea el row en `public.users` y asigna rol automáticamente.

### Repositorio

**`web/src/lib/repositories/memberRepository.ts`**

| Función | Cliente | Descripción |
|---|---|---|
| `listMembers(supabase, tenantId)` | Normal (RLS) | 3 queries: users + roles + user_roles. Devuelve `TenantMember[]` |
| `isAdmin(supabase, tenantId, userId)` | Normal (RLS) | Verifica si el usuario tiene rol admin_empresa o jefe_proyecto |
| `inviteMember(supabase, tenantId, email, role)` | Normal → Edge Fn | Obtiene access_token de sesión, llama Edge Function `/functions/v1/invite-member` |
| `removeMember(serviceClient, tenantId, userId)` | Service role | Elimina user_roles + users. Requiere bypass RLS |
| `changeRole(serviceClient, tenantId, userId, role)` | Service role | Busca/crea rol, elimina asignaciones antiguas, inserta nueva |

**Tipos exportados:**
- `TenantMember` — id, name, email, status, role, created_at
- `TenantRole` — `'admin_empresa' | 'jefe_proyecto' | 'miembro'`
- `TENANT_ROLES` — array constante de roles válidos
- `ROLE_LABELS` — mapeo rol → etiqueta en español

### API Routes

| Ruta | Método | Auth | Service Role | Descripción |
|---|---|---|---|---|
| `/api/members/invite` | POST | Cookie + RBAC | No (Edge Fn usa su propio) | Invita usuario por email |
| `/api/members/remove` | POST | Cookie + RBAC | Sí | Elimina miembro del tenant |
| `/api/members/role` | POST | Cookie + RBAC | Sí | Cambia rol del miembro |

**Validaciones comunes:**
- `requireUser()` — 401 si no hay sesión.
- `isAdmin()` — 403 si no es admin_empresa/jefe_proyecto.
- Validación de inputs (email regex, rol en whitelist, user_id no vacío).
- `/api/members/remove` impide auto-eliminación.

### Página

**`web/src/pages/app/members/index.astro`**

- SSR: carga miembros via `listMembers()`, verifica RBAC server-side.
- Si no es admin → redirect a `/app`.
- **Invitar**: modal/dialog con email + selector de rol → POST `/api/members/invite`.
- **Cambiar rol**: select inline por miembro (excepto el usuario actual) → POST `/api/members/role`.
- **Eliminar**: botón con confirmación → POST `/api/members/remove`.
- Avatar con inicial, estado badge (active/inactive/suspended), tag "(tú)" para el usuario actual.

## Uso del Service Role Key

| Operación | Razón |
|---|---|
| `removeMember` | RLS de `users` no tiene policy DELETE explícita. Requiere bypass para eliminar rows. |
| `changeRole` | RLS de `user_roles` permite ALL solo para admin_empresa, pero el contexto de auth puede fallar en operaciones cascada (delete + insert). Service role garantiza atomicidad. |
| `inviteMember` | No usa service role directamente — delega a la Edge Function que tiene su propia key. |

**Configuración requerida:** `SUPABASE_SERVICE_ROLE_KEY` en `.env` (server-only, nunca expuesto al cliente). Ya configurado en `createServiceClient()` de `server.ts`.

## Gaps del Backend Identificados

### P1 — Tabla de invitaciones pendiente

Actualmente NO existe tabla `invitations`. El flujo de invitación:
1. Edge Function llama `auth.admin.inviteUserByEmail(email, { data: { tenant_id, role } })`.
2. Supabase crea `auth.users` con `user_metadata.tenant_id`.
3. Al confirmar email, el trigger `handle_new_auth_user` crea `public.users` y `user_roles`.

**Riesgo:** El `tenant_id` se pasa vía user_metadata → si un atacante intercepta o manipula el flujo de signup podría cambiar el tenant_id. Se recomienda crear tabla `invitations(token, tenant_id, email, role, expires_at)` para validación criptográfica.

### P2 — No existe DELETE policy en `users`

La tabla `users` tiene policies para SELECT, UPDATE e INSERT, pero no para DELETE. Las eliminaciones requieren service_role. Se recomienda agregar:

```sql
CREATE POLICY "admin_empresa can delete users"
ON users FOR DELETE
USING (tenant_id = get_my_tenant_id() AND user_has_role('admin_empresa'));
```

### P3 — No hay desactivación de auth.users

`removeMember` elimina el row de `public.users` pero no desactiva el `auth.users`. El usuario podría seguir con sesión activa. Solución futura: usar `adminClient.auth.admin.deleteUser(userId)` en la Edge Function o un endpoint dedicado.

## Archivos creados/modificados

| Archivo | Acción |
|---|---|
| `web/src/lib/repositories/memberRepository.ts` | Creado |
| `web/src/pages/api/members/invite.ts` | Creado |
| `web/src/pages/api/members/remove.ts` | Creado |
| `web/src/pages/api/members/role.ts` | Creado |
| `web/src/pages/app/members/index.astro` | Creado |
| `docs/members_web_report.md` | Creado |
