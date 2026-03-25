# Security Hardening — Web Frontend Report

**Rama:** `fix/web/security`  
**Fecha:** 2025-06-12  
**Alcance:** `web/` — Astro SSR (46 API routes, middleware, repositorios)

---

## Resumen ejecutivo

Se implementó una línea base de seguridad para producción sobre la capa web (Astro SSR).
Los cambios cubren: cabeceras de seguridad HTTP, protección CSRF/Origin, validación centralizada
con Zod, corrección de uso innecesario de service client, y un middleware global que aplica
todas las protecciones automáticamente.

---

## 1. Cabeceras de seguridad (`web/src/lib/security/headers.ts`)

Se creó un módulo con las cabeceras HTTP de seguridad que se aplican a **toda** respuesta SSR:

| Cabecera | Valor | Propósito |
|---|---|---|
| `X-Frame-Options` | `DENY` | Previene clickjacking |
| `X-Content-Type-Options` | `nosniff` | Evita MIME-type sniffing |
| `Referrer-Policy` | `strict-origin-when-cross-origin` | Limita información en Referer |
| `X-XSS-Protection` | `0` | Desactiva filtro legado (puede causar problemas) |
| `Strict-Transport-Security` | `max-age=63072000; includeSubDomains; preload` | HSTS 2 años |
| `Content-Security-Policy` | `default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' data: https:; connect-src 'self' https://*.supabase.co; frame-ancestors 'none'` | CSP restrictiva |
| `Permissions-Policy` | `camera=(), microphone=(), geolocation=()` | Desactiva APIs sensibles |

> **Nota:** El archivo `web/public/_headers` ya cubría CDN/edge (Netlify/Cloudflare). Ahora las respuestas SSR también incluyen estas cabeceras.

---

## 2. Protección CSRF / Origin (`web/src/lib/security/csrf.ts`)

Se implementó validación de `Origin` header para todas las peticiones de mutación (`POST`, `PUT`, `PATCH`, `DELETE`) hacia `/api/*`:

- Compara `Origin` contra `SITE_ORIGIN` (derivado de `import.meta.env.SITE`)
- Fallback a `Referer` header si `Origin` no está presente
- Permite `localhost` / `127.0.0.1` en desarrollo
- Excluye `/api/health` (health check)
- Retorna `403 Forbidden` si la validación falla

---

## 3. Validación centralizada con Zod (`web/src/lib/security/validate.ts`)

Se creó un módulo centralizado con **27 esquemas Zod** que cubren todos los endpoints de la API:

### Esquemas por dominio

| Dominio | Esquemas |
|---|---|
| Tasks | `taskCreate`, `taskUpdate`, `taskAssign`, `taskStatus` |
| Time | `timeStart`, `timeStop`, `timeManual`, `timeUpdate`, `timeDelete`, `timeApprovalAction` |
| Comments | `commentCreate`, `commentDelete`, `commentList` |
| Members | `memberInvite`, `memberRole`, `memberRemove` |
| Projects | `projectCreate`, `projectUpdate` |
| Project Members | `projectMemberAdd`, `projectMemberRole`, `projectMemberRemove` |
| Notifications | `notificationRead` |
| Attachments | `attachmentDelete` |
| AI | `aiEstimate`, `aiSubtasks`, `aiSummarize` |
| Invoices | `invoiceCreate` |

### Helpers

- `parseBody<T>(request, schema)` — Parsea JSON body + valida con Zod. Retorna `{ ok: true, data }` o `{ ok: false, error: Response(400) }`.
- `parseQuery<T>(url, schema)` — Equivalente para query params en endpoints GET.

### Enums validados

- **TaskStatus:** `todo`, `in_progress`, `done`, `blocked`, `cancelled`
- **TaskPriority:** `low`, `medium`, `high`, `urgent`
- **TenantRole:** `admin_empresa`, `jefe_proyecto`, `miembro`
- **ProjectRole:** `owner`, `manager`, `member`, `viewer`
- **ProjectStatus:** `active`, `paused`, `completed`, `archived`

### Rutas migradas a Zod (26/26 endpoints mutación)

Todos los endpoints POST/PUT/PATCH/DELETE ahora usan `parseBody()` o `parseQuery()`:

- `api/tasks/create.ts`, `api/tasks/update.ts`, `api/tasks/status.ts`, `api/tasks/assign.ts`
- `api/time/start.ts`, `api/time/stop.ts`, `api/time/manual.ts`, `api/time/update.ts`, `api/time/delete.ts`
- `api/comments/create.ts`, `api/comments/delete.ts`, `api/comments/list.ts`
- `api/notifications/read.ts`
- `api/attachments/delete.ts`
- `api/members/invite.ts`, `api/members/role.ts`, `api/members/remove.ts`
- `api/projects/create.ts`, `api/projects/update.ts`
- `api/projects/members/add.ts`, `api/projects/members/role.ts`, `api/projects/members/remove.ts`
- `api/ai/estimate.ts`, `api/ai/subtasks.ts`, `api/ai/summarize.ts`
- `api/invoices/create.ts`

> **Nota:** Las rutas de `calendar/`, `settings/`, `integrations/` ya usaban Zod desde su creación.

---

## 4. Middleware global (`web/src/middleware.ts`)

Se creó el middleware Astro que se ejecuta en **toda** petición SSR:

1. **CSRF check** → `validateOrigin(request)` → 403 si falla
2. **Continuar a handler** → `await next()`
3. **Security headers** → `applySecurityHeaders(response)` → cabeceras en toda respuesta

---

## 5. Corrección de service client innecesario

**Archivo:** `web/src/lib/repositories/billingRepository.ts` (línea ~101)

- **Antes:** Usaba `createServiceClient()` para leer `invoice_lines` (bypass RLS)
- **Después:** Usa el `supabase` client del usuario (RLS SELECT policy `invoice_lines_select` ya permite lectura para admin/jefe)
- **Justificación:** El service client solo debe usarse cuando no existe política RLS para la operación. `invoice_lines` tiene policy SELECT para `admin_empresa` y `jefe_proyecto`.

> El `createInvoice()` sigue usando service client correctamente para INSERT (no hay INSERT policy en `invoices`).

---

## 6. Auditoría de seguridad existente

### ✅ Controles que ya estaban bien

| Control | Estado |
|---|---|
| Autenticación (requireUser) | 39/46 rutas — correcto |
| Filtrado por tenant_id en todos los repos | ✅ Confirmado en 11+ repositorios |
| RBAC en rutas sensibles | members/* (isAdmin), invoices/create (userIsAdminOrJefe), calendar (canManageCalendar), integrations (canManageIntegrations) |
| RLS en Supabase | Todas las tablas con policies por tenant |

### 🟡 Áreas de mejora futura

| Área | Detalle | Prioridad |
|---|---|---|
| Rate limiting | No hay rate limiting en API routes | Media |
| RBAC en tasks/time | Las rutas de tareas y tiempo dependen solo de RLS, no verifican rol del usuario | Baja (RLS lo cubre) |
| Logging de seguridad | No hay log de intentos de acceso fallidos | Baja |
| Input sanitization (HTML) | Los comentarios aceptan texto plano → si se renderiza como HTML en el futuro, necesita sanitización | Baja (actualmente text-only) |

---

## 7. Archivos creados/modificados

### Nuevos (4)

| Archivo | Propósito |
|---|---|
| `web/src/lib/security/headers.ts` | Cabeceras de seguridad HTTP |
| `web/src/lib/security/csrf.ts` | Validación CSRF/Origin |
| `web/src/lib/security/validate.ts` | Esquemas Zod + helpers parseBody/parseQuery |
| `web/src/middleware.ts` | Middleware global (headers + CSRF) |

### Modificados (27)

- `web/src/lib/repositories/billingRepository.ts` — Eliminado service client innecesario para lectura
- 26 rutas API migradas de validación manual a Zod (`parseBody` / `parseQuery`)

---

## 8. Validación

```
astro check  → 0 errors, 0 warnings, 17 hints (pre-existentes)
tsc --noEmit → 0 errors
eslint       → 0 errors en archivos modificados
astro build  → ✓ Complete
```
