# Dashboard Module Report

## Resumen

El módulo Dashboard proporciona una vista general de la actividad dentro del workspace activo. Muestra métricas clave (proyectos, tareas, tiempo registrado, usuarios activos) y un listado de actividad reciente, todo con datos reales obtenidos de Supabase y aislamiento multi-tenant.

## Arquitectura

```
lib/
├── data/repositories/
│   └── dashboard_repository.dart      # Acceso a datos agregados
├── app/providers/
│   └── dashboard_provider.dart        # Providers Riverpod (stats + actividad)
└── features/workspace/
    ├── dashboard_page.dart            # Página principal del dashboard
    └── widgets/
        ├── stats_card.dart            # Tarjeta de métrica individual
        └── recent_activity_list.dart  # Lista de actividad reciente
```

## Capa de datos

### `DashboardRepository` (`lib/data/repositories/dashboard_repository.dart`)

Extiende `BaseRepository` y opera sobre las tablas `projects`, `tasks` y `time_entries`. Todos los métodos filtran por `tenant_id` para garantizar aislamiento multi-tenant.

| Método | Tabla | Descripción |
|--------|-------|-------------|
| `getTotalProjects(tenantId)` | `projects` | Conteo total de proyectos del tenant |
| `getTotalTasks(tenantId)` | `tasks` | Conteo total de tareas del tenant |
| `getCompletedTasks(tenantId)` | `tasks` | Conteo de tareas con status `done` |
| `getTrackedTime(tenantId)` | `time_entries` | Suma total de minutos registrados |
| `getActiveUsers(tenantId)` | `time_entries` | Usuarios únicos con al menos una entrada de tiempo |
| `getRecentActivity(tenantId)` | `time_entries` | Últimas 10 entradas de tiempo (actividad reciente) |

### Modelo `RecentActivity`

Modelo ligero definido en el mismo fichero del repositorio para representar un elemento de actividad reciente:

- `id`, `taskId`, `userId`, `minutes`, `source`, `note`, `createdAt`
- Helpers: `formattedDuration` (ej. `2h 15m`), `sourceLabel` (`Manual` | `Temporizador`)

## Capa de estado (Riverpod)

### `dashboard_provider.dart`

| Provider | Tipo | Descripción |
|----------|------|-------------|
| `dashboardRepositoryProvider` | `Provider<DashboardRepository>` | Instancia singleton del repositorio |
| `dashboardStatsProvider` | `FutureProvider.autoDispose<DashboardStats?>` | Métricas agregadas del workspace activo |
| `recentActivityProvider` | `FutureProvider.autoDispose<List<RecentActivity>>` | Últimas 10 entradas de actividad |

#### `DashboardStats`

Modelo inmutable con las métricas:

- `totalProjects`, `totalTasks`, `completedTasks`, `trackedMinutes`, `activeUsers`
- Computed: `completionRate` (porcentaje 0–100), `formattedTrackedTime` (ej. `12h 30m`)

#### Reactividad

Ambos providers observan `currentTenantProvider`. Cuando el usuario cambia de workspace, los datos se recargan automáticamente. El modificador `autoDispose` libera recursos cuando la UI deja de estar visible.

Las cinco consultas de `dashboardStatsProvider` se ejecutan en paralelo mediante `Future.wait` para minimizar la latencia.

## Capa de presentación

### `DashboardPage` (`features/workspace/dashboard_page.dart`)

`ConsumerWidget` que compone la pantalla completa del dashboard:

1. **Cabecera** — Breadcrumb `WORKSPACE / DASHBOARD`
2. **Sección de métricas** — Grid responsivo de `StatsCard` (5 columnas en desktop, 3 en tablet, 2 en móvil)
3. **Actividad reciente** — `RecentActivityList` con las últimas 10 entradas

Manejo de estados:
- **Loading**: `CircularProgressIndicator` centrado
- **Error**: `_ErrorCard` con mensaje descriptivo
- **Vacío** (sin tenant): `_EmptyState` con icono e instrucción
- **Datos**: Grid de tarjetas + lista de actividad

### `StatsCard` (`widgets/stats_card.dart`)

Widget reutilizable que muestra:
- Icono con fondo coloreado
- Valor numérico destacado
- Etiqueta descriptiva

Acepta `icon`, `label`, `value` y un `color` opcional.

### `RecentActivityList` (`widgets/recent_activity_list.dart`)

Widget que renderiza un panel con:
- Encabezado con icono de historial
- Lista de `_ActivityTile` (icono según source, nota/label, fecha relativa, duración)
- Estado vacío si no hay actividad

Las fechas se muestran en formato relativo: "Ahora", "Hace 5 min", "Hace 3 h", "Hace 2 d", o fecha completa para entradas antiguas.

## Enrutamiento

La ruta `/app/dashboard` está registrada en `app_router.dart` dentro del `ShellRoute` protegido (requiere autenticación):

```dart
GoRoute(
  path: AppRoutes.dashboard,
  builder: (context, state) => const DashboardPage(),
),
```

## Seguridad

- **Multi-tenant**: Todas las consultas del repositorio filtran por `tenant_id`, complementando las RLS policies de Supabase.
- **Autenticación**: La ruta está protegida por el `authRedirect` del GoRouter; usuarios no autenticados son redirigidos al login.
- **autoDispose**: Los providers se liberan automáticamente al salir de la vista, evitando fugas de memoria y datos obsoletos.

## Dependencias

| Paquete | Uso |
|---------|-----|
| `flutter_riverpod` | Estado reactivo y providers |
| `supabase_flutter` | Acceso a base de datos |
| `go_router` | Enrutamiento protegido |
