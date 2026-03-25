# Time Tracking – Web Module Report

**Branch:** `fix/web/time-core`  
**Fecha:** 2025-06-22  
**Estado:** Completo

---

## Resumen

Módulo de time tracking para la tarea individual. Permite iniciar/detener un temporizador en vivo y registrar tiempo manual. Integrado en la página de detalle de tarea (`/app/tasks/[id]`).

---

## Arquitectura

```
web/src/
├── lib/repositories/timeRepository.ts   ← Capa de datos (6 funciones)
├── pages/api/time/
│   ├── start.ts                         ← POST: iniciar timer
│   ├── stop.ts                          ← POST: detener timer → crea time_entry
│   ├── manual.ts                        ← POST: entrada manual de tiempo
│   └── list-task.ts                     ← GET: listar entradas + total
├── components/time/
│   └── TimerWidget.astro                ← Widget SSR + client hydration
└── pages/app/tasks/[id].astro           ← Integración del widget
```

---

## Repository: `timeRepository.ts`

| Función              | Firma                                                                 | Descripción                                                                |
|----------------------|-----------------------------------------------------------------------|----------------------------------------------------------------------------|
| `getActiveTimer`     | `(supabase, tenantId, userId) → Timer \| null`                        | Timer activo del usuario (sin `stopped_at`).                               |
| `startTimer`         | `(supabase, tenantId, taskId, userId) → Timer`                        | INSERT en `timers`. Captura violación de unique constraint (1 timer activo).|
| `stopTimer`          | `(supabase, tenantId, timerId, userId) → TimeEntry`                   | Fetch timer → calcula minutos (min 1) → UPDATE stopped_at → INSERT entry.  |
| `listTimeEntries`    | `(supabase, tenantId, taskId) → TimeEntryWithUser[]`                  | Entradas enriquecidas con nombre de usuario, orden `date DESC`.            |
| `getTaskTotalMinutes`| `(supabase, tenantId, taskId) → number`                               | Suma de minutos registrados en la tarea.                                   |
| `createManualEntry`  | `(supabase, tenantId, taskId, userId, date, minutes, note) → TimeEntry`| INSERT con `source='manual'`.                                              |

### Tipo exportado

```ts
export interface TimeEntryWithUser extends TimeEntry {
  user_name: string;
}
```

---

## API Routes

### `POST /api/time/start`

| Campo     | Tipo   | Requerido | Descripción          |
|-----------|--------|-----------|----------------------|
| `task_id` | string | ✔         | UUID de la tarea     |

**Respuesta:** `201 { timer }` | `400/500 { error }`

### `POST /api/time/stop`

| Campo      | Tipo   | Requerido | Descripción          |
|------------|--------|-----------|----------------------|
| `timer_id` | string | ✔         | UUID del timer       |

**Respuesta:** `200 { entry }` | `400/500 { error }`

### `POST /api/time/manual`

| Campo     | Tipo   | Requerido | Validación                    |
|-----------|--------|-----------|-------------------------------|
| `task_id` | string | ✔         | UUID                          |
| `date`    | string | ✔         | Formato `YYYY-MM-DD`          |
| `minutes` | number | ✔         | Entero entre 1 y 1440         |
| `note`    | string | ✗         | Texto libre (nullable)        |

**Respuesta:** `201 { entry }` | `400/500 { error }`

### `GET /api/time/list-task?task_id=<uuid>`

**Respuesta:** `200 { entries: TimeEntryWithUser[], totalMinutes: number }`

---

## Componente: `TimerWidget.astro`

### Props

| Prop              | Tipo                    | Descripción                           |
|-------------------|-------------------------|---------------------------------------|
| `taskId`          | `string`                | UUID de la tarea                      |
| `currentUserId`   | `string`                | UUID del usuario logueado             |
| `currentUserName` | `string`                | Nombre del usuario (para UI)          |
| `activeTimer`     | `Timer \| null`         | Timer activo (SSR)                    |
| `initialEntries`  | `TimeEntryWithUser[]`   | Entradas iniciales (SSR)              |
| `totalMinutes`    | `number`                | Total acumulado (SSR)                 |
| `estimateMinutes` | `number \| null`        | Estimación de la tarea (opcional)     |

### Funcionalidades

1. **Reloj en vivo** – `setInterval` de 1s muestra `HH:MM:SS` transcurrido cuando el timer está activo, con animación pulse verde.
2. **Botones start/stop** – Llamadas fetch a `/api/time/start` y `/api/time/stop`.
3. **Barra de progreso** – Muestra porcentaje tracked vs estimado (solo si existe estimación).
4. **Formulario de entrada manual** – `<details>` colapsable con selector de fecha, horas, minutos y nota opcional.
5. **Lista de entradas** – Icono diferenciado para timer (⏱) vs manual (✏️), fecha, minutos y nota.
6. **Toast feedback** – Reutiliza patrón de toast global (success/error).

### Hidratación

- SSR renderiza estado inicial (timer activo, entradas, total).
- Client JS lee `data-*` attributes del `<section>` y rehidrata el estado interactivo.
- No hay framework JS — vanilla TypeScript en `<script>`.

---

## Integración en `[id].astro`

Se añade entre la sección de Auditoría y la de Attachments:

```astro
<TimerWidget
  taskId={task.id}
  currentUserId={user.id}
  currentUserName={user.name}
  activeTimer={activeTimer}
  initialEntries={timeEntries}
  totalMinutes={trackedMinutes}
  estimateMinutes={task.estimate_minutes ?? null}
/>
```

Datos cargados en paralelo con comentarios y attachments vía `Promise.all`.

---

## Gaps de esquema identificados

| Severidad | Tabla          | Problema                                                                                     |
|-----------|----------------|----------------------------------------------------------------------------------------------|
| 🔴 P1     | `time_entries` | No existe política RLS de DELETE. Los usuarios no pueden eliminar entradas erróneas.          |
| 🔴 P1     | `timers`       | No existe política RLS de DELETE. Los timers huérfanos no se pueden limpiar.                  |
| 🟡 P2     | `timers`       | No hay CHECK constraint `stopped_at > started_at`. Es posible insertar tiempos negativos.    |
| 🟡 P2     | `timers`       | El índice `uq_active_timer_per_user` es global (`user_id WHERE stopped_at IS NULL`). Debería incluir `tenant_id` para aislar tenants. |

> Estos gaps no bloquean el módulo web actual pero deben resolverse en una migración futura.

---

## Validación

| Verificación | Resultado |
|--------------|-----------|
| `npm run lint` | 0 errores, 2 warnings (pre-existentes) |
| `npx astro check` | 0 errores |
| `npx tsc --noEmit` | 0 errores |
| `npm run build` | Complete (EXIT 0) |

---

## Archivos creados/modificados

| Archivo | Acción |
|---------|--------|
| `web/src/lib/repositories/timeRepository.ts` | Creado |
| `web/src/pages/api/time/start.ts` | Creado |
| `web/src/pages/api/time/stop.ts` | Creado |
| `web/src/pages/api/time/manual.ts` | Creado |
| `web/src/pages/api/time/list-task.ts` | Creado |
| `web/src/components/time/TimerWidget.astro` | Creado |
| `web/src/pages/app/tasks/[id].astro` | Modificado |
| `docs/time_tracking_web_report.md` | Creado |
