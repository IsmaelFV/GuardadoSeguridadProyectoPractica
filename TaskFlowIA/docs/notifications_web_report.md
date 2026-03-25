# Módulo de Notificaciones — Web

## Resumen

Se implementó el sistema de notificaciones in-app para la plataforma web, que incluye:

- **Campana con badge** en el Header global (dropdown con las 5 últimas).
- **Página completa** `/app/notifications` con la lista extendida.
- **Marcar como leída** individual y masiva.
- **Polling** cada 60 s para mantener el badge actualizado.

## Arquitectura

### Backend (existente)

| Elemento | Detalle |
|---|---|
| Tabla | `notifications` — `id`, `tenant_id`, `user_id`, `type`, `payload_json`, `read_at`, `created_at` |
| RLS | SELECT / UPDATE propios (tenant + user). INSERT solo `service_role`. |
| Índices | `idx_notifications_user`, `idx_notifications_unread` (parcial `WHERE read_at IS NULL`) |

### Repositorio

**`web/src/lib/repositories/notificationRepository.ts`**

| Función | Descripción |
|---|---|
| `listNotifications(supabase, tenantId, userId, limit?)` | Últimas N notificaciones ordenadas por `created_at` desc |
| `getUnreadCount(supabase, tenantId, userId)` | Conteo de no leídas (`read_at IS NULL`) usando `count({ count: 'exact', head: true })` |
| `markAsRead(supabase, tenantId, userId, notificationId)` | Marca una notificación como leída (`read_at = now()`) |
| `markAllAsRead(supabase, tenantId, userId)` | Marca todas las no leídas como leídas; retorna cantidad afectada |

- Tipo `NotificationItem` extiende `Notification` con campos `title` y `message` extraídos de `payload_json`.

### API Routes

| Ruta | Método | Descripción |
|---|---|---|
| `/api/notifications/list` | GET | Lista notificaciones + `unreadCount`. Param `?limit=N` (1-100). |
| `/api/notifications/read` | POST | Marca una notificación como leída. Body: `{ id }`. |
| `/api/notifications/read-all` | POST | Marca todas como leídas. Retorna `{ ok, marked }`. |

Todas las rutas requieren autenticación vía cookie de Supabase (`requireUser`).

### Componentes

**`web/src/components/notifications/NotificationBell.astro`**

- Icono SVG de campana con badge numérico (rojo).
- Dropdown con las últimas 5 notificaciones.
- Click en ítem no leído → marca como leído via API.
- Botón "Marcar todas leídas".
- Enlace "Ver todas" → `/app/notifications`.
- Se oculta automáticamente si el usuario no está autenticado (fetch retorna 401).
- Polling cada 60 s para actualizar badge.
- Responsive: dropdown ocupa ancho completo en móvil (< 480px).

**Integración en Header.astro**  
Se creó contenedor `.header-actions` (flex) que agrupa `<Nav />` + `<NotificationBell />`.

### Página

**`web/src/pages/app/notifications/index.astro`**

- SSR: carga 100 notificaciones via `listNotifications`.
- Breadcrumb: Dashboard / Notificaciones.
- Botón "Marcar todas como leídas" (client-side fetch a `/api/notifications/read-all`).
- Cada ítem muestra título, mensaje, tiempo relativo y botón "Marcar leída".
- Estado vacío: icono + mensaje.

## Seguridad

- Las consultas pasan por RLS de Supabase (tenant + user).
- `requireUser` / `getUser` valida la sesión en cada request.
- No se exponen datos de otros usuarios/tenants.
- XSS prevenido: `escapeHtml()` en el dropdown client-side, Astro escapa por defecto en SSR.

## Realtime (futuro)

El esquema actual usa **polling** (60 s), igual que la app Flutter. Para realtime:

1. Suscribirse al canal `realtime:public:notifications` con filtro `user_id=eq.{uid}`.
2. On `INSERT` → actualizar badge + prepend al dropdown.
3. Requiere habilitar Realtime en la tabla `notifications` en Supabase Dashboard.

## Archivos creados/modificados

| Archivo | Acción |
|---|---|
| `web/src/lib/repositories/notificationRepository.ts` | Creado |
| `web/src/pages/api/notifications/list.ts` | Creado |
| `web/src/pages/api/notifications/read.ts` | Creado |
| `web/src/pages/api/notifications/read-all.ts` | Creado |
| `web/src/components/notifications/NotificationBell.astro` | Creado |
| `web/src/pages/app/notifications/index.astro` | Creado |
| `web/src/components/common/Header.astro` | Modificado — integra NotificationBell |
| `docs/notifications_web_report.md` | Creado |
