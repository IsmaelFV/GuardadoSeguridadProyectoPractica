# Integrations Module (GitHub + GitLab) — Web Report

## Resumen

Módulo de integraciones Git para la web de TaskFlowAI. Permite a administradores y jefes de proyecto vincular repositorios GitHub/GitLab a proyectos, ver el estado de sincronización, los últimos eventos webhook recibidos, y pausar/activar integraciones a nivel de tenant.

## Archivos creados

| Archivo | Descripción |
|---------|-------------|
| `web/src/lib/repositories/integrationRepository.ts` | Repositorio: queries, Zod schemas, RBAC, CRUD de integraciones y repos |
| `web/src/pages/api/integrations/connect.ts` | API POST — vincular repo a un proyecto (crea integración si no existe) |
| `web/src/pages/api/integrations/disconnect.ts` | API POST — desvincular repo (elimina repo + cascada de eventos) |
| `web/src/pages/api/integrations/status.ts` | API POST — pausar/activar una integración |
| `web/src/pages/app/integrations/index.astro` | Página tenant-level: tarjetas GitHub/GitLab con estado y conteo de repos |
| `web/src/pages/app/projects/[id]/integrations.astro` | Página project-level: repos vinculados, último evento, dialog para conectar |

## Arquitectura

### Tablas utilizadas (ya existentes en el esquema)

| Tabla | Uso |
|-------|-----|
| `integrations` | Configuración de proveedor a nivel tenant (github/gitlab/calendar), estado, config_json |
| `repos` | Repositorios vinculados a proyectos, con provider, external_id, name, url |
| `repo_events` | Eventos webhook recibidos (push, PR, merge, etc.) con payload y timestamp |

### RBAC

- **Lectura** (`integrations_select` RLS): `admin_empresa` o `jefe_proyecto`
- **Gestión** (`integrations_manage_admin` RLS + `repos_manage` RLS): `admin_empresa` o `jefe_proyecto`
- **Eventos** (`repo_events_select` RLS): miembros del proyecto pueden ver eventos de sus repos
- La función `canManageIntegrations()` verifica roles server-side antes de cada mutación

### Flujo de conexión de repo

```
1. Admin abre /app/projects/:id/integrations
2. Clic "Vincular repositorio" → dialog con provider, nombre, URL, external_id
3. POST /api/integrations/connect
   → RBAC check (admin/jefe)
   → Zod validation
   → ensureIntegration() (crea row en integrations si no existe para el provider)
   → INSERT en repos (unique constraint previene duplicados)
4. Repo aparece en la lista con badge de proveedor
```

### Schemas Zod

| Schema | Campos |
|--------|--------|
| `connectRepoSchema` | projectId (uuid), provider (github\|gitlab), repoUrl (url), repoName (1-200), externalId (1-200) |
| `disconnectRepoSchema` | repoId (uuid) |
| `toggleIntegrationSchema` | integrationId (uuid), status (active\|paused) |

### UI

**Página `/app/integrations`** (tenant-level):
- Tarjetas para GitHub y GitLab con icono, descripción, estado (badge) y conteo de repos
- Botón pausar/activar por proveedor
- Info box indicando cómo vincular repos desde proyectos
- Callout warning sobre webhooks pendientes

**Página `/app/projects/:id/integrations`** (project-level):
- Lista de repos con badge de proveedor, nombre (enlace externo), conteo de eventos
- Último evento webhook con tipo y "hace X min/h/d"
- Dialog modal para vincular nuevo repo
- Botón desvincular con confirmación
- Empty state cuando no hay repos

## Variables de entorno

**No se requieren variables adicionales.** El módulo actual no implementa OAuth flow ni verifica signatures webhook — los repos se vinculan manualmente. Cuando se implementen las Edge Functions de webhook, se necesitarán:

| Variable | Cuándo | Descripción |
|----------|--------|-------------|
| `GITHUB_WEBHOOK_SECRET` | Backend (Edge Fn) | HMAC secret para verificar X-Hub-Signature-256 |
| `GITLAB_WEBHOOK_TOKEN` | Backend (Edge Fn) | Token secreto para verificar X-Gitlab-Token |
| `GITHUB_CLIENT_ID` / `GITHUB_CLIENT_SECRET` | Si se implementa OAuth | Para GitHub App OAuth flow |
| `GITLAB_APP_ID` / `GITLAB_APP_SECRET` | Si se implementa OAuth | Para GitLab OAuth flow |

## Backend gaps documentados

| Prioridad | Gap | Impacto |
|-----------|-----|---------|
| **P1** | No existen Edge Functions `webhooks/github` ni `webhooks/gitlab` | Los eventos no se procesan automáticamente — `repo_events` permanecerá vacía |
| **P1** | No hay verificación de firma HMAC para webhooks entrantes | Seguridad: cualquier POST podría insertar eventos falsos |
| **P2** | No hay normalización de payload entre providers | Cada provider almacena su payload raw en `payload_json` |
| **P2** | La RLS policy `repos_manage` tiene typo: `jefe_projeto` (falta la 'c') | Los jefes de proyecto pueden no poder gestionar repos vía RLS directo |
| **P3** | No hay OAuth flow implementado — los repos se vinculan manualmente con datos | UX limitada: el usuario debe conocer el ID externo del repo |
| **P3** | No hay webhook URL visible al usuario para configurar en GitHub/GitLab | El usuario no sabe qué URL poner en el webhook settings del repo |

## Validación

- ✅ `npx astro check` — 0 errores (solo warnings de deprecación de zod v4)
- ✅ `npm run build` — Build completo sin errores
