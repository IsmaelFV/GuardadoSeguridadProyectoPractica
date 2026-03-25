# AI Module — Web Report

## Resumen

Módulo de inteligencia artificial integrado en el frontend web (Astro SSR).
Proporciona tres capacidades principales a través de endpoints server-side
que llaman a la API de OpenAI:

| Acción | Endpoint | Descripción |
|--------|----------|-------------|
| Estimar tiempo | `POST /api/ai/estimate` | Sugiere `estimate_minutes` para una tarea |
| Generar subtareas | `POST /api/ai/subtasks` | Descompone una tarea en 3-7 subtareas |
| Resumir proyecto | `POST /api/ai/summarize` | Resumen ejecutivo con logros y riesgos |

## Archivos creados

| Archivo | Propósito |
|---------|-----------|
| `web/src/lib/services/aiService.ts` | Servicio OpenAI: prompts, parsing, validación |
| `web/src/pages/api/ai/estimate.ts` | Endpoint estimación (POST) |
| `web/src/pages/api/ai/subtasks.ts` | Endpoint subtareas (POST) |
| `web/src/pages/api/ai/summarize.ts` | Endpoint resumen proyecto (POST) |
| `web/src/components/ai/AiActionButton.astro` | Botón reutilizable con loading state |
| `web/src/components/ai/AiResultPanel.astro` | Panel desplegable para resultados IA |
| `web/src/pages/app/ai/index.astro` | Hub IA con documentación de capacidades |

## Archivos modificados

| Archivo | Cambio |
|---------|--------|
| `web/src/pages/app/tasks/[id].astro` | Sección "Acciones IA" con botones estimar/subtareas |
| `web/src/pages/app/projects/[id]/index.astro` | Botón "Resumen IA" en header-actions |
| `web/src/components/common/Header.astro` | Icono estrella → enlace `/app/ai` |

## Arquitectura

```
Browser                      Astro Server (SSR)               OpenAI
───────                      ──────────────────               ──────
  │                                │                            │
  │ POST /api/ai/estimate         │                            │
  │ ──────────────────────────>   │                            │
  │                               │  1. Auth (cookie → getUser)│
  │                               │  2. RLS verify (getTask)   │
  │                               │  3. Build prompt           │
  │                               │  ────────────────────────> │
  │                               │  4. Parse JSON response    │
  │ <──────────────────────────   │  5. Return structured data │
  │                                                             │
```

- **Modelo**: `gpt-4o-mini` (balance costo/calidad)
- **Temperatura**: 0.3 (respuestas consistentes)
- **response_format**: `{ type: 'json_object' }` (salida estructurada garantizada)
- **Max tokens**: 1024

## Configuración requerida

Variable de entorno (solo servidor):

```env
OPENAI_API_KEY=sk-...
```

No se expone al navegador. Solo se accede desde `import.meta.env.OPENAI_API_KEY`
en las rutas SSR de Astro.

## Seguridad

- **Autenticación**: Todas las rutas requieren `requireUser()` (cookie auth)
- **Autorización**: Las queries a tasks/projects usan RLS con `tenant_id`
- **API Key**: Server-only, nunca en cliente
- **Datos enviados a OpenAI**: Solo títulos, estados, prioridades y metadatos.
  Nunca archivos adjuntos, comentarios ni datos personales

## Funcionalidad "Aplicar"

Los endpoints de estimación y subtareas aceptan `{ apply: true }`:
- **Estimación**: Actualiza `tasks.estimate_minutes` via `updateTask()`
- **Subtareas**: Crea tareas hijas via `createTask()` con `parent_task_id`

El usuario primero ve la sugerencia y decide si aplicarla.

## Gaps conocidos (backend)

| Item | Estado |
|------|--------|
| Edge Functions `ai-estimate`, `ai-plan`, `ai-summary` | Planificadas en README, no implementadas |
| Tabla `ai_logs` para auditoría de llamadas IA | Sin migración SQL |
| Rate limiting por tenant | No implementado (considerar para producción) |
| Caché de resultados | No implementado |

## Costos estimados (GPT-4o-mini)

- ~$0.15 / 1M tokens input, ~$0.60 / 1M tokens output
- Estimación promedio: ~300 tokens input + 100 output ≈ $0.0001/llamada
- Subtareas: ~400 tokens input + 300 output ≈ $0.0002/llamada
- Resumen: ~800 tokens input + 400 output ≈ $0.0004/llamada

## Validación

- ✅ TypeScript: 0 errors (astro check)
- ✅ Build: Complete
- ✅ Lint: 0 new errors
