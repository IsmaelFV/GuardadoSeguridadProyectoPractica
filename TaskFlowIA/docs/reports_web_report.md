# Reports Module — Web Report

## Estado: Completo

### Resumen

Módulo de reportes de tiempo con filtros, tablas desglosadas y exportación CSV
server-side. Replica las funcionalidades del módulo Flutter adaptándolas al
stack Astro SSR.

---

## Archivos creados

| Archivo | Tipo | Descripción |
|---------|------|-------------|
| `web/src/lib/repositories/reportRepository.ts` | **Nuevo** | Queries de agregación + generación CSV + helpers para filtros |
| `web/src/pages/app/reports/index.astro` | **Nuevo** | Página principal con filtros, summary, tablas y enlace a CSV |
| `web/src/pages/api/reports/export-csv.ts` | **Nuevo** | GET endpoint que genera y descarga CSV server-side |

---

## Arquitectura

### Flujo de datos

```
Browser → /app/reports?project=X&user=Y&from=Z&to=W
  → Astro SSR: auth + RBAC
  → reportRepository.getReport(supabase, tenantId, filters)
    → 4 queries paralelas: time_entries → tasks → projects → users
    → Agregación en memoria: byTask → byProject → byUser
  → Renderiza HTML con tablas
```

### Filtros

| Filtro | Tipo | Disponible para |
|--------|------|-----------------|
| Proyecto | `<select>` desplegable | Todos |
| Usuario | `<select>` desplegable | Solo Admin / Jefe |
| Desde | `<input type="date">` | Todos |
| Hasta | `<input type="date">` | Todos |

**RBAC en filtro de usuario:** El miembro no ve el selector de usuario y sus
queries siempre se filtran por su propio `user_id`. El admin/jefe puede
seleccionar "Todos" o un usuario específico.

### CSV Export

- Endpoint: `GET /api/reports/export-csv?project=X&user=Y&from=Z&to=W`
- Valida sesión + tenant vía `requireUser(supabase)`
- Mismos filtros que la página HTML
- Content-Type: `text/csv; charset=utf-8`
- Content-Disposition: `attachment; filename="reporte-tiempo-YYYY-MM-DD.csv"`
- RLS de Supabase se aplica automáticamente

### Secciones del CSV

1. **Encabezado** — Total tiempo real + estimado + registros
2. **Por Proyecto** — Proyecto, Presupuesto, Real, Estimado, Tareas, Registros
3. **Detalle por Tarea** — Proyecto, Tarea, Estado, Estimado, Real, Registros
4. **Por Usuario** — Usuario, Email, Tiempo, Registros

---

## Campos clave del modelo

| Campo | Tabla | Tipo | Uso en reportes |
|-------|-------|------|-----------------|
| `estimate_minutes` | `tasks` | INTEGER nullable | Estimación por tarea (minutos) |
| `budget_hours` | `projects` | NUMERIC(10,2) nullable | Presupuesto total del proyecto (horas) |
| `minutes` | `time_entries` | INTEGER (>0) | Tiempo real registrado (minutos) |

**Conversiones:**
- Estimado tarea: `estimate_minutes / 60` → horas
- Real tarea: `SUM(time_entries.minutes) / 60` → horas
- Presupuesto proyecto: `budget_hours` ya en horas

---

## RBAC aplicado

| Rol | Filtro usuario | Visibilidad |
|-----|---------------|-------------|
| `admin_empresa` | Sí (todos o específico) | Todos los datos del tenant |
| `jefe_proyecto` | Sí (todos o específico) | Todos los datos del tenant |
| `miembro` | No (forzado a propio) | Solo sus propios registros + proyectos asignados |
| `cliente` | No | Solo proyectos asignados (vía RLS) |

La tabla "Por Usuario" solo se muestra a admin/jefe.

---

## Repository: `reportRepository.ts`

### Funciones exportadas

| Función | Parámetros | Retorno |
|---------|-----------|---------|
| `getReport` | `supabase, tenantId, filters` | `ReportData` |
| `reportToCsv` | `data: ReportData` | `string` (CSV) |
| `listProjectsForFilter` | `supabase, tenantId` | `{ id, name }[]` |
| `listUsersForFilter` | `supabase, tenantId` | `{ id, name, email }[]` |

### Tipos exportados

| Tipo | Campos principales |
|------|-------------------|
| `ReportFilters` | `projectId?, userId?, from?, to?` |
| `ReportData` | `projects[], users[], totalMinutes, totalEntries, totalEstimateMinutes` |
| `ProjectReportRow` | `project_id, project_name, budget_hours, total_minutes, entry_count, task_count, tasks[]` |
| `TaskTimeRow` | `task_id, task_title, task_status, estimate_minutes, total_minutes, entry_count` |
| `UserReportRow` | `user_id, user_name, user_email, total_minutes, entry_count` |

---

## Validación

```
tsc --noEmit  → 0 errors
npm run build → Complete!
```

---

## Consideraciones

- La agregación es en memoria (no hay VIEWs ni funciones SQL personalizadas)
- Para datasets muy grandes podría necesitarse paginación o queries con GROUP BY
- El CSV se genera server-side y se descarga como archivo, no como clipboard
- Los filtros se envían como query params del `<form method="get">`
