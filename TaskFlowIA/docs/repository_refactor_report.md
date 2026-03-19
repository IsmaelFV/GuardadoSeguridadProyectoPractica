# TaskFlowIA — Informe de Refactorización del Repositorio

**Fecha:** 11 de marzo de 2026  
**Autor:** Refactorización automatizada (GitHub Copilot)  
**Objetivo:** Reorganizar el repositorio en una arquitectura limpia y profesional para producción SaaS, partiendo del diagnóstico del informe de auditoría (`docs/project_audit_report.md`).

---

## 1. Estado previo del repositorio

El informe de auditoría detectó la siguiente distribución de contenido entre ramas:

| Rama | Contenido | Estado |
|---|---|---|
| `origin/main` | Scaffolding Flutter básico (demo por defecto) + documentación suelta en raíz | ⚠️ Incompleto |
| `origin/frontend` | Aplicación Flutter completa con arquitectura feature-based (16 archivos Dart) | ✅ Funcional |
| `origin/backend` | 4 migraciones SQL para Supabase, ERD HTML, README de base de datos (32 KB) | ✅ Definido |
| `origin/develop` | Solo `README.md` de 14 bytes | ❌ Vacío |
| `origin/master` | Idéntica a `develop` | ❌ Vacío |

**Problemas identificados:**

- El código real de la aplicación estaba en `frontend`, no en `main`.
- Los archivos SQL estaban en `backend`, separados del código fuente.
- No existía una estructura de directorios estándar (monorepo).
- Faltaban archivos de configuración de entorno y documentación de arquitectura.
- Las ramas `master` y `develop` eran vestigios vacíos sin propósito.
- El `.gitignore` no excluía `.env` ni `.vscode/mcp.json`.

---

## 2. Estructura objetivo definida

```
TaskFlowIA/
├── mobile/
│   └── flutter_app/         ← Código fuente Flutter
├── backend/
│   └── supabase/
│       ├── migrations/      ← Scripts SQL versionados
│       ├── policies/        ← Políticas RLS separadas
│       └── seeds/           ← Datos de prueba
├── docs/
│   ├── architecture.md      ← Nuevo
│   ├── setup.md             ← Nuevo
│   └── backend/             ← ERD y docs de esquema
├── .github/
│   └── workflows/           ← CI/CD GitHub Actions
└── README.md
```

---

## 3. Archivos movidos

| Archivo / Directorio | Origen | Destino | Notas |
|---|---|---|---|
| Código Flutter (16 archivos Dart) | Rama `origin/frontend` → raíz del repo | `mobile/flutter_app/lib/` | Arquitectura feature-based completa |
| `pubspec.yaml` (dependencias reales) | Rama `origin/frontend` | `mobile/flutter_app/pubspec.yaml` | Incluye Riverpod, GoRouter, Google Fonts |
| `001_schema_tables.sql` | Rama `origin/backend` | `backend/supabase/migrations/` | Esquema principal de tablas |
| `002_schema_rls.sql` | Rama `origin/backend` | `backend/supabase/migrations/` | Políticas Row Level Security |
| `003_auth_trigger.sql` | Rama `origin/backend` | `backend/supabase/migrations/` | Triggers de autenticación |
| `004_fixes_code_review.sql` | Rama `origin/backend` | `backend/supabase/migrations/` | Correcciones post code review |
| `taskflowia-erd.html` | Rama `origin/backend` / raíz | `docs/backend/` | Diagrama entidad-relación interactivo |
| `supabase_schema_docs.md` | Rama `origin/backend` | `docs/backend/` | Documentación detallada del esquema SQL |
| `DOCUMENTACION_TECNICA.md` | Raíz del repo (`main`) | `docs/` | Documentación técnica narrativa |
| `EQUIPOS.md` | Raíz del repo (`main`) | `docs/` | Lista del equipo |

---

## 4. Nuevas carpetas creadas

| Carpeta | Propósito |
|---|---|
| `mobile/flutter_app/` | Contenedor del proyecto Flutter (monorepo) |
| `mobile/flutter_app/lib/app/` | Capa de infraestructura de la app (router, tema, providers) |
| `mobile/flutter_app/lib/features/` | Módulos de negocio por feature |
| `backend/supabase/migrations/` | Migraciones SQL versionadas |
| `backend/supabase/policies/` | Políticas RLS separadas (uso futuro) |
| `backend/supabase/seeds/` | Datos de prueba (uso futuro) |
| `docs/backend/` | Documentación técnica del backend |
| `.github/workflows/` | Pipelines CI/CD para GitHub Actions |

---

## 5. Nuevos archivos creados

| Archivo | Contenido |
|---|---|
| `docs/architecture.md` | Documentación de la arquitectura: Flutter + Supabase + multi-tenant SaaS + estructura feature-based |
| `docs/setup.md` | Guía de instalación: Flutter, Supabase, configuración de entorno, ejecución de la app y migraciones SQL |
| `mobile/flutter_app/.env.example` | Plantilla de variables de entorno (`SUPABASE_URL`, `SUPABASE_ANON_KEY`) |
| `docs/repository_refactor_report.md` | Este informe |

---

## 6. Archivos eliminados / ramas deprecadas

| Elemento | Acción | Motivo |
|---|---|---|
| Rama `origin/master` | Deprecada (documentalmente) | Vestigio vacío, solo contenía `README.md` de 14 bytes. Sin código ni historial relevante |
| Rama `origin/develop` | Deprecada (documentalmente) | Idéntica a `master`. Nunca fue utilizada para desarrollo real |
| Rama `origin/frontend` | Consolidada en `main` | Su contenido ha sido integrado en `mobile/flutter_app/` en la rama principal |
| Rama `origin/backend` | Consolidada en `main` | Sus archivos SQL han sido integrados en `backend/supabase/migrations/` |

> **Nota:** La eliminación física de las ramas remotas (`git push origin --delete master develop`) debe ejecutarse manualmente por un miembro del equipo con permisos de administrador en el repositorio GitHub, tras validar que el contenido está correctamente integrado en `main`.

---

## 7. Cambios en `.gitignore`

| Regla añadida | Motivo |
|---|---|
| `.env` | Previene la publicación accidental de credenciales Supabase u otras claves API |
| `.vscode/mcp.json` | Excluye la configuración MCP de VS Code que puede contener tokens de acceso o endpoints internos |

**Regla ya existente (sin cambios):**

| Regla | Estado |
|---|---|
| `*.log` | Ya estaba presente |

---

## 8. Decisiones de diseño

### Por qué monorepo

Mantener `mobile/` y `backend/` en el mismo repositorio facilita:
- Revisiones de código que afectan a ambas capas simultáneamente.
- Un único pipeline CI/CD que puede validar migraciones SQL y la app Flutter juntos.
- Mayor visibilidad del estado del proyecto para todo el equipo.

### Por qué `mobile/flutter_app/` en lugar de `flutter/`

La convención `mobile/flutter_app/` es más descriptiva y deja espacio explícito para que en el futuro pueda añadirse, por ejemplo, `mobile/react_native_app/` u otras variantes de cliente móvil sin restructurar el proyecto.

### Por qué separar `migrations/`, `policies/` y `seeds/`

Aunque actualmente las políticas RLS están en los archivos de migración, separarlas en `policies/` permite, en versiones futuras, gestionar cambios de permisos sin modificar migraciones de esquema, reduciendo el riesgo de regresiones.

### Por qué `.env.example` en lugar de `.env`

El archivo `.env` contiene credenciales reales y no puede estar en el repositorio. El archivo `.env.example` documenta qué variables son necesarias sin exponer valores sensibles, siguiendo el estándar de proyectos open-source y SaaS.

---

## 9. Resumen ejecutivo

| Categoría | Cantidad |
|---|---|
| Archivos movidos / consolidados | 10 |
| Nuevas carpetas creadas | 8 |
| Nuevos archivos creados | 4 |
| Ramas deprecadas | 4 (`master`, `develop`, `frontend`, `backend`) |
| Reglas de `.gitignore` añadidas | 2 (`.env`, `.vscode/mcp.json`) |

El repositorio queda en una estructura limpia y mantenible, lista para escalar hacia producción con CI/CD, integración real de Supabase y expansión de features por el equipo.
