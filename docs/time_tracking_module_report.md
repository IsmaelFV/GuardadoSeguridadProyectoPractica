# Módulo de Time Tracking — Informe técnico

**Fecha:** 2026-03-13
**Estado:** ✅ Implementado

---

## 1. Visión general

El módulo de Time Tracking permite a los usuarios registrar el tiempo dedicado a cada tarea dentro de un proyecto, ya sea mediante un temporizador en tiempo real o mediante registro manual. Sigue la misma arquitectura en capas que los módulos anteriores:

```
Domain Models  →  Repository               →  Riverpod Providers              →  UI
time_entry.dart   time_tracking_repository.dart  time_tracking_provider.dart  time_tracking_widget.dart
timer.dart                                                                    tasks_page.dart (integrado)
```

Cada registro de tiempo pertenece **a una tarea**, **a un usuario** y **a un tenant**. El aislamiento multi-tenant se garantiza mediante filtros explícitos en las consultas y las RLS policies de Supabase.

---

## 2. Modelos de dominio

### 2.1 TimeEntry

**Archivo:** `lib/domain/models/time_entry.dart`

| Campo | Tipo | Descripción |
|---|---|---|
| `id` | `String` (UUID) | Clave primaria |
| `tenantId` | `String` (UUID) | Workspace al que pertenece |
| `taskId` | `String` (UUID) | Tarea a la que se registra el tiempo |
| `userId` | `String` (UUID) | Usuario que registró el tiempo |
| `date` | `DateTime` | Fecha del registro |
| `minutes` | `int` | Minutos dedicados |
| `source` | `String` | `timer` \| `manual` |
| `note` | `String?` | Nota opcional |
| `createdAt` | `DateTime` | Timestamp de creación |

**Métodos:** `fromMap()`, `toMap()`, `copyWith()`, `sourceLabel`, `formattedDuration`

### 2.2 Timer

**Archivo:** `lib/domain/models/timer.dart`

| Campo | Tipo | Descripción |
|---|---|---|
| `id` | `String` (UUID) | Clave primaria |
| `tenantId` | `String` (UUID) | Workspace al que pertenece |
| `taskId` | `String` (UUID) | Tarea sobre la que se mide el tiempo |
| `userId` | `String` (UUID) | Usuario que inició el temporizador |
| `startedAt` | `DateTime` | Inicio del temporizador |
| `stoppedAt` | `DateTime?` | Parada (null si sigue activo) |

**Métodos:** `fromMap()`, `toMap()`, `copyWith()`, `isRunning`, `elapsed`, `formattedElapsed`

---

## 3. Repositorio

**Archivo:** `lib/data/repositories/time_tracking_repository.dart`

Extiende `BaseRepository` y opera sobre las tablas `time_entries` y `timers`.

| Método | Descripción |
|---|---|
| `getTaskTimeEntries(taskId)` | Lista registros de tiempo de una tarea, ordenados por fecha descendente |
| `createManualEntry({tenantId, taskId, userId, minutes, note?})` | Crea entrada manual con source `manual` |
| `getActiveTimer(userId)` | Obtiene el temporizador activo (`stopped_at IS NULL`) del usuario |
| `startTimer({tenantId, taskId, userId})` | Inicia un nuevo temporizador |
| `stopTimer(timerId)` | Detiene el temporizador, calcula minutos transcurridos y genera un `TimeEntry` con source `timer` |

### Flujo de `stopTimer`

1. Recupera el temporizador por su `id`
2. Actualiza `stopped_at` con la marca de tiempo actual
3. Calcula minutos transcurridos (mínimo 1)
4. Inserta una nueva `TimeEntry` con source `timer`
5. Devuelve la entrada creada

---

## 4. Providers (Riverpod)

**Archivo:** `lib/app/providers/time_tracking_provider.dart`

| Provider | Tipo | Descripción |
|---|---|---|
| `timeTrackingRepositoryProvider` | `Provider<TimeTrackingRepository>` | Instancia singleton del repositorio |
| `taskTimeEntriesProvider` | `FutureProvider.autoDispose.family<List<TimeEntry>, String>` | Entradas de tiempo de una tarea (re-eval con tenant) |
| `activeTimerProvider` | `FutureProvider.autoDispose<Timer?>` | Temporizador activo del usuario actual |
| `timerControllerProvider` | `StateNotifierProvider.autoDispose<TimerController, AsyncValue<void>>` | Controlador de mutaciones |

### TimerController — Operaciones

| Método | Comportamiento |
|---|---|
| `createManualEntry(...)` | Crea entrada manual e invalida `taskTimeEntriesProvider` |
| `startTimer(...)` | Detiene timer previo si existe, inicia uno nuevo, invalida `activeTimerProvider` |
| `stopTimer(timerId, taskId)` | Detiene timer, invalida `activeTimerProvider` y `taskTimeEntriesProvider` |

---

## 5. UI

### 5.1 TimeTrackingWidget

**Archivo:** `lib/features/workspace/time_tracking_widget.dart`

Widget compacto que se integra en cada fila de tarea (`_TaskRow`):

- **Estado sin temporizador:** Muestra botón play (icono verde)
- **Temporizador activo en esta tarea:** Muestra badge con tiempo transcurrido (HH:MM:SS) actualizado cada segundo, y botón de stop
- **Temporizador activo en otra tarea:** Muestra botón play (al iniciar, detiene automáticamente el anterior)

Usa un `dart:async` `Timer.periodic` para actualizar el display cada segundo mientras hay un timer corriendo.

### 5.2 ManualTimeEntryDialog

Widget modal para registro manual de tiempo:

- Campos: Horas, Minutos, Nota (opcional)
- Validación: El tiempo total debe ser > 0
- Al enviar, crea una entrada via `timerControllerProvider`

### 5.3 Integración en TasksPage

**Archivo:** `lib/features/workspace/tasks_page.dart`

Cambios realizados:

1. **Cada fila de tarea** ahora incluye `TimeTrackingWidget` y un botón "Registrar tiempo manual"
2. **Sección de tiempo registrado** (`_TimeEntriesSection`) debajo de la lista de tareas:
   - Cabecera con el tiempo total acumulado de todas las tareas del proyecto
   - Lista de las últimas 20 entradas con: nombre de tarea, nota, fecha y duración

---

## 6. Tablas Supabase requeridas

### `time_entries`

```sql
CREATE TABLE public.time_entries (
  id          UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  tenant_id   UUID NOT NULL REFERENCES public.tenants(id),
  task_id     UUID NOT NULL REFERENCES public.tasks(id) ON DELETE CASCADE,
  user_id     UUID NOT NULL REFERENCES auth.users(id),
  date        DATE NOT NULL DEFAULT CURRENT_DATE,
  minutes     INTEGER NOT NULL CHECK (minutes > 0),
  source      TEXT NOT NULL DEFAULT 'manual' CHECK (source IN ('timer', 'manual')),
  note        TEXT,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
```

### `timers`

```sql
CREATE TABLE public.timers (
  id          UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  tenant_id   UUID NOT NULL REFERENCES public.tenants(id),
  task_id     UUID NOT NULL REFERENCES public.tasks(id) ON DELETE CASCADE,
  user_id     UUID NOT NULL REFERENCES auth.users(id),
  started_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  stopped_at  TIMESTAMPTZ
);
```

---

## 7. Archivos creados/modificados

| Archivo | Acción |
|---|---|
| `lib/domain/models/time_entry.dart` | Creado |
| `lib/domain/models/timer.dart` | Creado |
| `lib/data/repositories/time_tracking_repository.dart` | Creado |
| `lib/app/providers/time_tracking_provider.dart` | Creado |
| `lib/features/workspace/time_tracking_widget.dart` | Creado |
| `lib/features/workspace/tasks_page.dart` | Modificado (imports, timer en filas, sección de entradas) |
