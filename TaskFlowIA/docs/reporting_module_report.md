# Reporting Module Report

## Resumen

El módulo de reportes permite generar y exportar informes de tiempo por proyecto y por usuario dentro del workspace activo. Incluye filtros por rango de fechas, proyecto y usuario, con exportación a CSV mediante copia al portapapeles.

## Arquitectura

```
lib/
├── core/utils/
│   └── csv_exporter.dart              # Utilidad de exportación CSV
├── data/repositories/
│   └── report_repository.dart         # Acceso a datos agregados para reportes
├── domain/models/
│   ├── project_report.dart            # Modelo de reporte por proyecto
│   └── user_report.dart               # Modelo de reporte por usuario
├── app/providers/
│   └── report_provider.dart           # Providers Riverpod (filtros, reportes, listas)
└── features/workspace/
    └── reports_page.dart              # Página completa de reportes con filtros
```

## Capa de datos

### `ReportRepository` (`lib/data/repositories/report_repository.dart`)

Extiende `BaseRepository`. Opera sobre `time_entries`, `tasks`, `projects` y `users` con aislamiento multi-tenant.

| Método | Descripción |
|--------|-------------|
| `getProjectReport(projectId, tenantId, from?, to?)` | Genera reporte de tiempo de un proyecto con desglose por tarea |
| `getUserReport(userId, tenantId, from?, to?)` | Genera reporte de tiempo de un usuario con desglose por proyecto |
| `getTenantUsers(tenantId)` | Lista usuarios del tenant para el selector de filtro |

Ambos métodos de reporte aceptan filtros opcionales `from` y `to` para acotar el rango de fechas.

### Modelo auxiliar `ReportUser`

Modelo ligero para los dropdowns de filtro: `id`, `email`, `name`, `displayName`.

## Modelos de dominio

### `ProjectReport` (`lib/domain/models/project_report.dart`)

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `projectId` | `String` | UUID del proyecto |
| `projectName` | `String` | Nombre del proyecto |
| `totalMinutes` | `int` | Minutos totales registrados |
| `totalEntries` | `int` | Número de entradas de tiempo |
| `taskBreakdown` | `List<TaskTimeBreakdown>` | Desglose por tarea |

Computed: `formattedTotalTime` (ej. `12h 30m`).

#### `TaskTimeBreakdown`

Desglose por tarea: `taskId`, `taskTitle`, `taskStatus`, `totalMinutes`, `entryCount`, `formattedTime`.

### `UserReport` (`lib/domain/models/user_report.dart`)

| Campo | Tipo | Descripción |
|-------|------|-------------|
| `userId` | `String` | UUID del usuario |
| `userEmail` | `String` | Email del usuario |
| `totalMinutes` | `int` | Minutos totales registrados |
| `totalEntries` | `int` | Número de entradas de tiempo |
| `projectBreakdown` | `List<ProjectTimeBreakdown>` | Desglose por proyecto |

#### `ProjectTimeBreakdown`

Desglose por proyecto: `projectId`, `projectName`, `totalMinutes`, `entryCount`, `formattedTime`.

## Capa de estado (Riverpod)

### `report_provider.dart`

| Provider | Tipo | Descripción |
|----------|------|-------------|
| `reportRepositoryProvider` | `Provider<ReportRepository>` | Singleton del repositorio |
| `reportFiltersProvider` | `StateNotifierProvider<ReportFiltersNotifier, ReportFilters>` | Estado de filtros activos |
| `projectReportProvider` | `FutureProvider.autoDispose<ProjectReport?>` | Reporte del proyecto seleccionado |
| `userReportProvider` | `FutureProvider.autoDispose<UserReport?>` | Reporte del usuario seleccionado |
| `reportProjectsProvider` | `FutureProvider.autoDispose<List<Project>>` | Lista de proyectos para filtro |
| `reportUsersProvider` | `FutureProvider.autoDispose<List<ReportUser>>` | Lista de usuarios para filtro |

### `ReportFilters`

Modelo inmutable con `copyWith`:
- `projectId` — proyecto seleccionado (nullable)
- `userId` — usuario seleccionado (nullable)
- `from` / `to` — rango de fechas (nullable)

### `ReportFiltersNotifier`

Métodos: `setProject(id?)`, `setUser(id?)`, `setDateRange(from?, to?)`, `reset()`.

### Reactividad

- `projectReportProvider` y `userReportProvider` observan `currentTenantProvider` y `reportFiltersProvider`.
- Cambios en filtros o en el tenant activo disparan automáticamente una recarga del reporte.
- `autoDispose` garantiza limpieza al salir de la vista.

## Exportación CSV

### `CsvExporter` (`lib/core/utils/csv_exporter.dart`)

Utilidad estática sin dependencias externas que genera cadenas CSV válidas (RFC 4180):

| Método | Descripción |
|--------|-------------|
| `exportProjectReport(report)` | CSV con resumen de proyecto + desglose por tarea |
| `exportUserReport(report)` | CSV con resumen de usuario + desglose por proyecto |

Los valores con comas, comillas o saltos de línea se escapan correctamente. La exportación se realiza copiando al portapapeles del sistema mediante `Clipboard.setData`.

## Capa de presentación

### `ReportsPage` (`features/workspace/reports_page.dart`)

`ConsumerWidget` con tres secciones:

1. **Panel de filtros** (`_FiltersPanel`)
   - Dropdown de proyecto (carga desde `reportProjectsProvider`)
   - Dropdown de usuario (carga desde `reportUsersProvider`)
   - Selector de rango de fechas (`showDateRangePicker`)
   - Botón "Limpiar filtros"
   - Layout responsivo: horizontal en desktop, vertical en móvil

2. **Reporte por proyecto** (`_ProjectReportSection`)
   - Muestra hint si no hay proyecto seleccionado
   - Tarjeta con resumen (total, entradas, tareas) + desglose tabulado
   - Botón "Exportar CSV" que copia al portapapeles

3. **Reporte por usuario** (`_UserReportSection`)
   - Muestra hint si no hay usuario seleccionado
   - Tarjeta con resumen (total, entradas, proyectos) + desglose tabulado
   - Botón "Exportar CSV" que copia al portapapeles

### Widgets internos

| Widget | Propósito |
|--------|-----------|
| `_DropdownFilter<T>` | Selector dropdown genérico con `DropdownButtonFormField` |
| `_DateRangeFilter` | Botón que abre `showDateRangePicker`, muestra rango seleccionado |
| `_FilterPlaceholder` | Input deshabilitado con spinner de carga |
| `_ExportButton` | Botón accent con icono de copiar |
| `_MetricChip` | Badge compacto con etiqueta y valor coloreado |
| `_BreakdownRow` | Fila de desglose con título, subtítulo, valor y badge de conteo |
| `_SectionLoading` | Estado de carga con spinner |
| `_SectionError` | Estado de error con borde rojo |
| `_SectionHint` | Estado vacío con instrucción de acción |

## Enrutamiento

La ruta `/app/reports` está registrada en `app_router.dart` dentro del `ShellRoute` protegido:

```dart
GoRoute(
  path: AppRoutes.reports,
  builder: (context, state) => const ReportsPage(),
),
```

## Seguridad

- **Multi-tenant**: Todas las consultas filtran por `tenant_id`, complementando las RLS policies.
- **Autenticación**: Ruta protegida por `authRedirect` de GoRouter.
- **CSV seguro**: Los valores se escapan según RFC 4180 para prevenir inyección de fórmulas en hojas de cálculo.
- **autoDispose**: Providers y filtros se liberan al salir de la vista.

## Dependencias

No se añadieron dependencias externas. El módulo usa únicamente:

| Paquete | Uso |
|---------|-----|
| `flutter_riverpod` | Estado reactivo |
| `supabase_flutter` | Acceso a datos |
| `go_router` | Enrutamiento |
| `flutter/services` | `Clipboard` para exportar CSV |
