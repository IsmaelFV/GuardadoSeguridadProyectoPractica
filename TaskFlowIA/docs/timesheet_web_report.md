# Timesheet (Weekly View) – Web Module Report

**Branch:** `fix/web/timesheet`  
**Fecha:** 2025-06-22  
**Estado:** Completo

---

## Resumen

Página de timesheet personal con vista semanal. Muestra las entradas de tiempo agrupadas por tarea y día (Lun–Dom), con edición inline (minutos + nota) y eliminación. Navegación entre semanas vía query param `?week=YYYY-MM-DD`. RBAC: admin/jefe pueden ver otros usuarios; miembros solo sus propias entradas.

---

## Arquitectura

```
web/src/
├── lib/repositories/timeRepository.ts      ← +4 funciones (listEntriesByDateRange, updateTimeEntry, deleteTimeEntry, userIsAdminOrJefe)
├── pages/api/time/
│   ├── timesheet.ts                        ← GET: entradas por rango de fechas
│   ├── update.ts                           ← PATCH: editar minutos/nota
│   └── delete.ts                           ← DELETE: eliminar entrada
├── components/time/
│   └── TimesheetGrid.astro                 ← Grilla semanal SSR + client JS
└── pages/app/time/
    └── index.astro                         ← Página del timesheet (/app/time)
```

---

## Funciones añadidas a `timeRepository.ts`

| Función                   | Firma                                                                                      | Descripción                                                              |
|---------------------------|--------------------------------------------------------------------------------------------|--------------------------------------------------------------------------|
| `listEntriesByDateRange`  | `(supabase, tenantId, userId, from, to, targetUserId?) → TimesheetEntry[]`                 | Entradas del usuario en rango, enriquecidas con `task_title` y `project_name`. |
| `updateTimeEntry`         | `(supabase, tenantId, entryId, userId, { minutes?, note? }) → TimeEntry`                   | Actualiza minutos y/o nota. Aplica `eq('user_id', userId)` para ownership. |
| `deleteTimeEntry`         | `(supabase, tenantId, entryId, userId) → void`                                             | Elimina entrada. Requiere DELETE RLS (ver gaps).                          |
| `userIsAdminOrJefe`       | `(supabase, tenantId, userId) → boolean`                                                   | Consulta `user_roles` + `roles` para RBAC en la capa web.                |

### Tipos exportados

```ts
export interface TimesheetEntry extends TimeEntry {
  task_title: string;
  project_name: string;
}
```

---

## API Routes

### `GET /api/time/timesheet`

| Parámetro  | Tipo   | Requerido | Descripción                             |
|------------|--------|-----------|-----------------------------------------|
| `from`     | string | ✔         | Fecha inicio `YYYY-MM-DD`               |
| `to`       | string | ✔         | Fecha fin `YYYY-MM-DD`                  |
| `user_id`  | string | ✗         | UUID de otro usuario (solo admin/jefe)  |

**RBAC:** Si `user_id` es distinto al autenticado, se verifica `userIsAdminOrJefe`. Retorna 403 si no tiene permisos.

**Respuesta:** `200 { ok, entries: TimesheetEntry[] }` | `400/403/422 { error }`

### `PATCH /api/time/update`

| Campo      | Tipo           | Requerido | Validación                     |
|------------|----------------|-----------|--------------------------------|
| `entry_id` | string         | ✔         | UUID                           |
| `minutes`  | number         | ✗         | Entero 1–1440                  |
| `note`     | string \| null | ✗         | Texto libre                    |

Al menos un campo debe estar presente. Ownership: `eq('user_id', userId)` + RLS UPDATE policy.

**Respuesta:** `200 { ok, entry }` | `400/422 { error }`

### `DELETE /api/time/delete`

| Campo      | Tipo   | Requerido | Descripción    |
|------------|--------|-----------|----------------|
| `entry_id` | string | ✔         | UUID           |

Ownership: `eq('user_id', userId)` a nivel de app + RLS.

**Respuesta:** `200 { ok }` | `400/422 { error }`

> ⚠️ **Requiere migración:** Actualmente no existe política RLS DELETE en `time_entries`. El delete fallará silenciosamente hasta que se aplique la migración.

---

## Componente: `TimesheetGrid.astro`

### Props

| Prop            | Tipo               | Descripción                      |
|-----------------|--------------------|----------------------------------|
| `weekStart`     | `string`           | Lunes de la semana (YYYY-MM-DD)  |
| `entries`       | `TimesheetEntry[]` | Entradas de la semana            |
| `currentUserId` | `string`           | UUID del usuario logueado        |
| `readOnly`      | `boolean`          | Modo solo lectura (sin edit/del) |

### Funcionalidades

1. **Grilla semanal** – Tabla con columna de tarea/proyecto + 7 columnas de días (Lun–Dom) + total por fila.
2. **Agrupación por tarea** – Cada fila = una tarea; cada celda = entradas de ese día para esa tarea.
3. **Subtotales** – Si hay múltiples entradas en una celda, muestra subtotal. Fila de totales diarios en el footer.
4. **Iconos de fuente** – ⏱ (timer) / ✏️ (manual) junto a cada entrada.
5. **Edición inline** – Botón ✎ abre `<dialog>` con formulario (horas, minutos, nota). Fetch PATCH al API.
6. **Eliminación** – Botón ✕ con confirmación `confirm()`. Fetch DELETE al API.
7. **Recálculo DOM** – Tras editar/eliminar, `recalcTotals()` actualiza subtotales, totales de fila y footer sin recarga.
8. **Navegación semanal** – Links `← Anterior` / `Siguiente →` con query param `?week=`.

---

## Página: `/app/time/index.astro`

- **Ruta:** `/app/time` (enlazada desde el dashboard stat card "Tiempo registrado")
- **Auth:** `getUser()` → redirect si no autenticado
- **Semana:** Determinada por query param `?week=YYYY-MM-DD`; por defecto la semana actual (lunes)
- **Datos:** `listEntriesByDateRange(supabase, tenantId, userId, weekStart, weekEnd)`
- **Summary cards:** Total de tiempo, número de tareas, número de registros
- **Breadcrumb:** Dashboard → Timesheet

---

## Manejo de fechas

| Aspecto              | Implementación                                                            |
|----------------------|---------------------------------------------------------------------------|
| Formato de fecha     | `YYYY-MM-DD` (tipo `DATE` en Supabase)                                   |
| Inicio de semana     | Lunes (ISO 8601)                                                          |
| Cálculo del lunes    | `getMonday()`: `d.setDate(d.getDate() - ((d.getDay() + 6) % 7))`         |
| Zona horaria         | Sin conversión explícita; fechas tratadas como locales                    |
| Rango de consulta    | `gte('date', from).lte('date', to)` — inclusive ambos extremos            |
| Navegación           | `?week=` acepta cualquier fecha; se normaliza al lunes de esa semana      |
| Validación API       | Regex `^\d{4}-\d{2}-\d{2}$` en parámetros `from` y `to`                  |

---

## RBAC

| Rol              | Ver propio | Ver otros | Editar propio | Eliminar propio |
|------------------|------------|-----------|---------------|-----------------|
| `miembro`        | ✔          | ✘ (403)   | ✔             | ✔ (†)           |
| `jefe_proyecto`  | ✔          | ✔         | ✔             | ✔ (†)           |
| `admin_empresa`  | ✔          | ✔         | ✔             | ✔ (†)           |

(†) Requiere DELETE RLS policy — ver gaps.

**Implementación:**
- API `/api/time/timesheet` acepta `?user_id=` para ver otro usuario; verifica `userIsAdminOrJefe()` antes de permitir.
- `updateTimeEntry` y `deleteTimeEntry` aplican `eq('user_id', userId)` en app layer + RLS en DB layer.

---

## Gaps y dependencias

| Severidad | Item                                    | Impacto                                              |
|-----------|-----------------------------------------|------------------------------------------------------|
| 🔴 P1     | No existe RLS DELETE en `time_entries`  | El endpoint DELETE fallará hasta aplicar migración.   |
| 🔴 P1     | No existe RLS DELETE en `timers`        | No afecta este módulo pero sigue pendiente.           |
| 🟡 P2     | Sin sidebar/nav en `/app/*`             | No hay enlace de navegación directo al timesheet.     |
| ℹ️ Info   | Dashboard ya enlaza `/app/time`         | StatCard "Tiempo registrado" apunta a esta página.    |

### Migración sugerida para DELETE RLS

```sql
-- time_entries: permitir eliminar las propias
CREATE POLICY "time_entries_delete_own"
  ON public.time_entries FOR DELETE
  USING (
    tenant_id = public.get_my_tenant_id()
    AND user_id = auth.uid()
  );

-- timers: permitir eliminar los propios
CREATE POLICY "timers_delete_own"
  ON public.timers FOR DELETE
  USING (
    tenant_id = public.get_my_tenant_id()
    AND user_id = auth.uid()
  );
```

---

## Validación

| Verificación       | Resultado                          |
|--------------------|------------------------------------|
| `npm run lint`     | 0 errores, 2 warnings (existentes) |
| `npx astro check`  | 0 errores                          |
| `npx tsc --noEmit` | 0 errores (EXIT 0)                 |
| `npm run build`    | Complete (EXIT 0)                  |

---

## Archivos creados/modificados

| Archivo                                        | Acción     |
|------------------------------------------------|------------|
| `web/src/lib/repositories/timeRepository.ts`   | Modificado (+4 funciones, +1 tipo) |
| `web/src/pages/api/time/timesheet.ts`          | Creado     |
| `web/src/pages/api/time/update.ts`             | Creado     |
| `web/src/pages/api/time/delete.ts`             | Creado     |
| `web/src/components/time/TimesheetGrid.astro`  | Creado     |
| `web/src/pages/app/time/index.astro`           | Creado     |
| `docs/timesheet_web_report.md`                 | Creado     |
