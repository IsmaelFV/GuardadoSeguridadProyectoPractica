# Módulo de Notificaciones — Informe de Implementación

## Resumen

Se implementó el sistema de notificaciones de TaskFlowIA que permite a los usuarios recibir avisos cuando ocurren eventos importantes en su workspace. El módulo incluye modelo de dominio, repositorio con soporte multi-tenant, providers reactivos con Riverpod, un widget de campana con badge y dropdown integrado en la barra superior, y una página completa de notificaciones.

## Arquitectura

```
domain/models/notification.dart          → Modelo AppNotification
data/repositories/notification_repository.dart → Queries Supabase
app/providers/notification_provider.dart → Providers + Controller
features/workspace/widgets/notification_bell.dart → Widget campana + overlay
features/workspace/notifications_page.dart → Página completa
```

### Flujo de datos

```
Supabase (notifications table)
  ↓
NotificationRepository (filtrado tenant_id + user_id)
  ↓
notificationsProvider / unreadNotificationCountProvider (FutureProvider.autoDispose)
  ↓
NotificationBell (badge + dropdown) | NotificationsPage (lista completa)
  ↓
NotificationController (markAsRead / markAllAsRead → invalidate providers)
```

## Tabla de base de datos

La tabla `public.notifications` ya existía en el esquema:

| Columna | Tipo | Descripción |
|---------|------|-------------|
| `id` | uuid PK | Identificador único |
| `tenant_id` | uuid FK | Aislamiento multi-tenant |
| `user_id` | uuid FK | Usuario destinatario |
| `type` | text | Tipo de evento (task_assigned, comment_added, etc.) |
| `payload_json` | jsonb | Contiene `title` y `message` |
| `read_at` | timestamptz | NULL = no leída, timestamp = leída |
| `created_at` | timestamptz | Fecha de creación |

## Archivos creados

### 1. `lib/domain/models/notification.dart`

Modelo `AppNotification` con:
- Mapeo de `payload_json` → `title` / `message`
- Derivación de `isRead` a partir de `read_at != null`
- Helpers de presentación: `typeLabel`, `iconName`
- Factory `fromMap()` y método `toMap()`

### 2. `lib/data/repositories/notification_repository.dart`

Extiende `BaseRepository`:
- `getNotifications(tenantId, userId)` — Lista ordenada desc por fecha
- `getUnreadCount(tenantId, userId)` — Filtra `read_at IS NULL`
- `markAsRead(notificationId)` — Actualiza `read_at`
- `markAllAsRead(tenantId, userId)` — Actualiza masivamente

### 3. `lib/app/providers/notification_provider.dart`

- `notificationRepositoryProvider` — Singleton del repo
- `notificationsProvider` — `FutureProvider.autoDispose` reactivo a tenant y user
- `unreadNotificationCountProvider` — Conteo de no leídas
- `NotificationController` — Mutaciones con invalidación automática de providers

### 4. `lib/features/workspace/widgets/notification_bell.dart`

Widget `NotificationBell` (ConsumerStatefulWidget):
- Icono con `Badge` que muestra conteo de no leídas
- Color accent cuando hay pendientes, textMuted cuando todas leídas
- Overlay dropdown con `CompositedTransformFollower` para posicionamiento
- Dropdown incluye: header con "Marcar todas leídas", lista scrollable, footer "Ver todas"
- Cierre al tocar fuera del dropdown

### 5. `lib/features/workspace/notifications_page.dart`

Página `NotificationsPage` (ConsumerWidget):
- Header con título e icono + botón "Marcar todas leídas"
- Lista completa con `ListView.separated`
- Items con icono por tipo, título, mensaje, fecha relativa, badge de no leída
- Estados: loading, error, vacío, con datos

## Archivos modificados

### `lib/app/ui/app_shell.dart`

- Añadido import de `NotificationBell`
- Reemplazado `IconButton` estático por `const NotificationBell()` en `_TopBar`

### `lib/app/router/app_router.dart`

- Añadido import de `NotificationsPage`
- Ruta `AppRoutes.notifications` ahora apunta a `NotificationsPage` en vez de placeholder

## Tipos de notificación soportados

| Tipo | Etiqueta | Icono |
|------|----------|-------|
| `task_assigned` | Tarea asignada | assignment |
| `comment_added` | Nuevo comentario | comment |
| `milestone_reached` | Hito alcanzado | flag |
| `project_update` | Actualización de proyecto | folder |
| `time_reminder` | Recordatorio de tiempo | schedule |

## Convenciones seguidas

- **Multi-tenant**: Todas las queries filtran por `tenant_id`
- **autoDispose**: Todos los `FutureProvider` usan `.autoDispose`
- **Design tokens**: `AppColorTokens`, `AppSpacing`, `AppRadius` consistentes
- **Riverpod patterns**: `Provider` para repos, `FutureProvider.autoDispose` para datos, `Provider` para controllers con invalidación
- **Sin dependencias externas**: Implementación con paquetes existentes del proyecto

## Estado

- ✅ Modelo de dominio (`AppNotification`)
- ✅ Repositorio con CRUD de lectura/marcado
- ✅ Providers reactivos al tenant y usuario
- ✅ Widget campana con badge y dropdown overlay
- ✅ Página completa de notificaciones
- ✅ Integración en barra superior (AppWorkspaceShell)
- ✅ Ruta conectada en GoRouter
- ✅ Compilación sin errores
