# Calendar Module (Deadlines + Milestones) — Web Report

## Resumen

Módulo de calendario para la web de TaskFlowAI. Agrega tareas con `due_date`, hitos (`milestones`) y fechas de proyectos (`start_date`, `end_date_est`) en una vista de calendario mensual con vista alternativa de lista. Incluye gestión CRUD de hitos para admin/jefe.

## Archivos creados

| Archivo | Descripción |
|---------|-------------|
| `web/src/lib/repositories/calendarRepository.ts` | Repositorio: queries, Zod schemas, tipos CalendarEvent, CRUD milestones, RBAC |
| `web/src/pages/api/calendar/events.ts` | API POST — obtener eventos en rango de fechas |
| `web/src/pages/api/calendar/milestones.ts` | API POST — CRUD de hitos (create/update/delete) con Zod |
| `web/src/components/calendar/CalendarGrid.astro` | Componente: grilla mensual Lun-Dom con puntos de color por tipo |
| `web/src/components/calendar/EventList.astro` | Componente: lista agrupada por fecha con badges y enlaces |
| `web/src/components/calendar/MilestonePanel.astro` | Componente: panel lateral de hitos con form de creación y gestión |
| `web/src/pages/app/calendar/index.astro` | Página principal: navegación mensual, vista mes/lista, sidebar hitos |

## Archivo modificado

| Archivo | Cambio |
|---------|--------|
| `web/src/components/common/Header.astro` | Icono calendario agregado antes del icono de configuración |

## Arquitectura

### Fuentes de datos (tablas existentes)

| Tabla | Campos usados | Tipo de evento |
|-------|--------------|----------------|
| `tasks` | `due_date`, title, status, priority, assignee_id | `task` |
| `milestones` | `due_date`, title, status, project_id | `milestone` |
| `projects` | `start_date`, `end_date_est`, name | `project_start` / `project_end` |

### CalendarEvent (tipo unificado)

```typescript
interface CalendarEvent {
  id: string;        // "task-{uuid}" | "milestone-{uuid}" | "project-start-{uuid}" | "project-end-{uuid}"
  date: string;      // YYYY-MM-DD
  title: string;
  kind: 'task' | 'milestone' | 'project_start' | 'project_end';
  projectId: string;
  projectName: string;
  status?: TaskStatus;           // solo tareas
  priority?: TaskPriority;       // solo tareas
  assigneeName?: string | null;  // solo tareas
  milestoneStatus?: MilestoneStatus; // solo hitos
}
```

### RBAC

- **Lectura de calendario**: cualquier usuario autenticado del tenant (RLS por `tasks_select`, `milestones_select`, `projects_select`)
- **Gestión de hitos**: solo `admin_empresa` o `jefe_proyecto` (verificado server-side por `canManageCalendar()`)
- La grilla y lista muestran solo datos que el RLS permite ver (project members ven sus proyectos)

### Schemas Zod

| Schema | Campos |
|--------|--------|
| `dateRangeSchema` | from (YYYY-MM-DD), to (YYYY-MM-DD) |
| `milestoneCreateSchema` | project_id (uuid), title (1-200), due_date? (date), status? |
| `milestoneUpdateSchema` | id (uuid), title?, due_date?, status? |
| `milestoneDeleteSchema` | id (uuid) |

### Flujo de la página

```
1. Usuario navega a /app/calendar (o con ?year=2026&month=3)
2. Server calcula rango del mes → listCalendarEvents() en paralelo:
   - tasks con due_date en rango
   - milestones con due_date en rango
   - projects con start_date o end_date_est en rango
3. Enrichment: project names + assignee names vía lookups paralelos
4. Render:
   - Vista MES: CalendarGrid con dots coloreados por tipo
   - Vista LISTA: EventList agrupada por fecha
   - Sidebar: MilestonePanel con CRUD (si admin/jefe)
5. Client JS: crear/actualizar/eliminar hitos → POST /api/calendar/milestones → reload
```

### Código de colores

| Tipo | Color |
|------|-------|
| Tarea | `--color-primary` (azul) |
| Hito | `--color-warning` (amarillo) |
| Inicio proyecto | `--color-success` (verde) |
| Fin proyecto | `--color-danger` (rojo) |

### UI

**Página `/app/calendar`**:
- Navegación mensual: flechas prev/next, botón "Hoy", etiqueta del mes
- Toggle vista: Mes / Lista
- Contadores resumen: X tareas, Y hitos, Z proyectos
- Leyenda de colores
- Grilla calendario (Lun-Dom) con puntos coloreados y highlight del día actual
- Sidebar: panel de hitos con estado, proyecto, fecha; formulario de creación; selector de estado; botón eliminar

## Variables de entorno

No se requieren variables adicionales. El módulo opera sobre tablas existentes con RLS.

## Backend gaps documentados

| Prioridad | Gap | Impacto |
|-----------|-----|---------|
| **P2** | No hay tabla dedicada `calendar_events` para eventos personalizados | Solo se muestran deadlines derivados de tasks/milestones/projects — no se pueden crear "eventos de calendario" independientes |
| **P2** | La integración `provider='calendar'` existe en la tabla `integrations` pero no hay sync con Google Calendar / Outlook | `config_json` puede almacenar OAuth tokens pero no hay Edge Function que sincronice |
| **P3** | No hay notificaciones/rappels de fechas próximas | Sería útil alertar cuando un deadline está a X días |

## Validación

- ✅ `npm run build` — Build completo sin errores
- ✅ `npx astro check` — 0 errores, 0 warnings (solo hints de deprecación zod v4 pre-existentes)
- ✅ `npm run lint` — 0 errores nuevos (1 error pre-existente en `approvals.astro`, 11 warnings pre-existentes)
