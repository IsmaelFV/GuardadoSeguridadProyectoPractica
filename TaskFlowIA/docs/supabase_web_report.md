# Supabase Web Integration Report

**Rama:** `fix/web/supabase`  
**Fecha:** 2026-03-18  
**Estado:** ✅ Completo

---

## 1. Resumen

Se implementaron los clientes de Supabase para el frontend web Astro SSR: un **browser client** (anónimo, cookie-based) para componentes client-side, un **server client** que lee/escribe tokens de sesión desde cookies HTTP, y un **service client** (service-role key) para operaciones admin server-only. Se añadieron types alineados con las 20 tablas del esquema y helpers de sesión/usuario.

## 2. Archivos creados

```
web/src/lib/
├── supabase/
│   ├── index.ts         # Barrel — re-exporta todo
│   ├── browser.ts       # createBrowserClient()
│   ├── server.ts        # createServerSupabase(request), createServiceClient()
│   ├── helpers.ts       # getSession(), getUser(), requireUser()
│   ├── types.ts         # Database interface + 20 Row types + enums
│   └── types.test.ts    # Tests de tipos compile-time + runtime
└── http/
    ├── index.ts         # Barrel
    ├── cookies.ts       # parseCookies(), getSetCookieHeaders()
    └── cookies.test.ts  # Tests de parsing de cookies
```

## 3. Estrategia de sesión y cookies

### Flujo de autenticación SSR

```
Browser                    Astro SSR                    Supabase Auth
  │                           │                              │
  │── GET /app ──────────────▶│                              │
  │                           │── Cookie: sb-*-auth-token ──▶│
  │                           │◀── session (JWT decoded) ────│
  │                           │                              │
  │                           │── getUser() ────────────────▶│
  │                           │◀── public.users row ─────────│
  │                           │                              │
  │◀── HTML + Set-Cookie ─────│                              │
```

### Cookie handling con `@supabase/ssr`

- `@supabase/ssr` maneja automáticamente los cookies de sesión de Supabase.
- **`createServerSupabase(request)`** recibe el `Request` de Astro:
  - `getAll()` lee cookies con `parseCookieHeader()` del header `Cookie`.
  - `setAll()` escribe cookies de respuesta vía `serializeCookieHeader()` en un `Headers` compartido.
- El caller recibe `{ supabase, headers }` y debe pasar `headers` a la `Response`.
- Las cookies usan las opciones por defecto de `@supabase/ssr`: `HttpOnly`, `Secure` (en producción), `SameSite=Lax`, `Path=/`.

### Ejemplo de uso en un endpoint Astro

```ts
// src/pages/api/me.ts
import type { APIRoute } from 'astro';
import { createServerSupabase, getUser } from '@lib/supabase';

export const GET: APIRoute = async ({ request }) => {
  const { supabase, headers } = createServerSupabase(request);
  const user = await getUser(supabase);

  if (!user) {
    return new Response(JSON.stringify({ error: 'Unauthorized' }), {
      status: 401,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  return new Response(JSON.stringify(user), {
    status: 200,
    headers: { ...Object.fromEntries(headers), 'Content-Type': 'application/json' },
  });
};
```

## 4. Clientes disponibles

| Función | Ámbito | Key usada | RLS | Uso |
|---|---|---|---|---|
| `createBrowserClient()` | Cliente (browser) | `PUBLIC_SUPABASE_ANON_KEY` | ✅ Sí | Componentes client-side |
| `createServerSupabase(request)` | Servidor (SSR) | `PUBLIC_SUPABASE_ANON_KEY` | ✅ Sí | Pages y API routes |
| `createServiceClient()` | Servidor (admin) | `SUPABASE_SERVICE_ROLE_KEY` | ❌ Bypass | Cron, webhooks, admin ops |

> **Seguridad:** `SUPABASE_SERVICE_ROLE_KEY` nunca tiene prefijo `PUBLIC_` → Astro/Vite lo excluye del bundle del cliente. `createServiceClient()` solo se importa en archivos server-side.

## 5. Helpers de sesión

| Helper | Retorno | Comportamiento sin sesión |
|---|---|---|
| `getSession(supabase)` | `Session \| null` | Retorna `null` |
| `getUser(supabase)` | `User \| null` | Retorna `null` |
| `requireUser(supabase)` | `User` | Lanza `Response(401)` |

## 6. Types alineados con el esquema

### Tablas mapeadas (20/20)

| Tabla SQL | Tipo TS | Notas |
|---|---|---|
| `tenants` | `Tenant` | Enums: `TenantPlan`, `TenantStatus` |
| `users` | `User` | `id = auth.uid()`, enum `UserStatus` |
| `roles` | `Role` | Per-tenant |
| `permissions` | `Permission` | Global (sin `tenant_id`) |
| `user_roles` | `UserRole` | PK compuesta `(tenant_id, user_id, role_id)` |
| `role_permissions` | `RolePermission` | PK compuesta |
| `projects` | `Project` | Enum `ProjectStatus` |
| `project_members` | `ProjectMember` | Enum `ProjectRole` |
| `milestones` | `Milestone` | Enum `MilestoneStatus` |
| `tasks` | `Task` | Enums: `TaskStatus`, `TaskPriority`, self-ref `parent_task_id` |
| `task_comments` | `TaskComment` | — |
| `time_entries` | `TimeEntry` | Enum `TimeEntrySource` |
| `timers` | `Timer` | Unique constraint: 1 activo por user |
| `notifications` | `Notification` | `payload_json: Record<string, unknown>` |
| `integrations` | `Integration` | Enums: `IntegrationProvider`, `IntegrationStatus` |
| `repos` | `Repo` | — |
| `repo_events` | `RepoEvent` | Unique `(repo_id, external_id)` |
| `invoices` | `Invoice` | — |
| `invoice_lines` | `InvoiceLine` | — |
| `task_attachments` | `TaskAttachment` | Storage bucket `task-attachments` |

### Funciones RLS mapeadas

| Función SQL | Tipo TS |
|---|---|
| `get_my_tenant_id()` | `{ Args: Record<string, never>; Returns: string }` |
| `user_has_role(role_name)` | `{ Args: { role_name: string }; Returns: boolean }` |
| `is_project_member(p_project_id)` | `{ Args: { p_project_id: string }; Returns: boolean }` |

## 7. Notas sobre tenant/RLS

- **Aislamiento:** Todas las tablas de negocio tienen `tenant_id`. Las policies RLS usan `get_my_tenant_id()` que resuelve el tenant del usuario autenticado.
- **JWT → tenant_id:** El token de sesión contiene `auth.uid()`. El helper `get_my_tenant_id()` busca `users.tenant_id WHERE id = auth.uid()`.
- **No hay tenant_id en el JWT custom claims** (aún). Si se necesita evitar el lookup en cada request, se puede añadir como custom claim en el futuro.
- **Service client** bypasea RLS completo — solo para operaciones confiables server-side.

## 8. Tablas/endpoints faltantes (del análisis)

### Tabla `audit_logs` referenciada en `004_fixes_code_review.sql` pero no definida en `001_schema_tables.sql`

La migración 004 modifica `audit_logs` (hace `user_id` nullable, recrea FK). Sin embargo, no hay `CREATE TABLE audit_logs` en ninguna migración. **Falta la migración de creación de `audit_logs`.**

### Endpoints backend no implementados

| Endpoint | Tipo | Estado |
|---|---|---|
| `POST /api/invoices/{id}/generate-pdf` | Laravel (Dompdf) | No implementado |
| `POST /api/tasks/{id}/estimate` | Laravel (OpenAI) | No implementado |
| `POST /webhooks/github` | Laravel (webhook) | No implementado |
| `POST /api/notifications/send-push` | Laravel (FCM) | No implementado |
| `POST /api/calendar/sync-milestones` | Edge Fn / Laravel | No implementado |

## 9. Validación

```
✅ npm run lint       — 0 errores (1 warning esperado en env.d.ts)
✅ npm run typecheck  — 0 errores, 0 warnings
✅ npm run test       — 13 tests passed (3 suites)
✅ npm run build      — Server build completo
```
