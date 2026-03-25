# Attachments Module — Web Report

## Resumen

Módulo de adjuntos de tareas para la plataforma web de TaskFlowIA. Permite subir, listar, descargar y eliminar archivos asociados a tareas, utilizando **Supabase Storage** (bucket privado) para almacenamiento y la tabla `task_attachments` para metadatos.

## Arquitectura

```
┌─────────────────────────────────────────────────────────────┐
│  TaskAttachments.astro (componente)                         │
│  • SSR inicial + hydration JS (upload/delete/download)      │
│  • Drag & drop + file input                                 │
│  • Barra de progreso + validación client-side               │
├─────────────────────────────────────────────────────────────┤
│  API Routes                                                 │
│  POST /api/attachments/upload      → multipart upload       │
│  POST /api/attachments/delete      → borrar adjunto         │
│  GET  /api/attachments/signed-url  → URL firmada descarga   │
├─────────────────────────────────────────────────────────────┤
│  attachmentRepository.ts (capa de datos)                    │
│  • listAttachments   → SELECT + enrich user names           │
│  • uploadAttachment  → Storage upload + INSERT metadata     │
│  • deleteAttachment  → DELETE metadata + Storage remove     │
│  • getSignedUrl      → createSignedUrl (1 hora)             │
├─────────────────────────────────────────────────────────────┤
│  Supabase Storage · bucket "task-attachments" (privado)     │
│  Path: <tenant_id>/<task_id>/<timestamp>_<filename>         │
│  RLS: INSERT/SELECT/DELETE por tenant (storage.foldername)  │
├─────────────────────────────────────────────────────────────┤
│  task_attachments table (metadata)                          │
│  RLS: SELECT (tenant), INSERT (tenant + user), DELETE (author│ or admin)                                                    │
└─────────────────────────────────────────────────────────────┘
```

## Archivos creados / modificados

| Archivo | Acción |
|---------|--------|
| `web/src/lib/repositories/attachmentRepository.ts` | **Creado** — repositorio con CRUD + signed URLs |
| `web/src/pages/api/attachments/upload.ts` | **Creado** — upload multipart con validaciones |
| `web/src/pages/api/attachments/delete.ts` | **Creado** — borrar adjunto + storage |
| `web/src/pages/api/attachments/signed-url.ts` | **Creado** — generar URL firmada para descarga |
| `web/src/components/attachments/TaskAttachments.astro` | **Creado** — componente con SSR + hydration |
| `web/src/pages/app/tasks/[id].astro` | **Modificado** — integración de adjuntos |

## Validaciones

### Server-side (API route `/api/attachments/upload`)
- **Tamaño máximo:** 10 MB (`MAX_FILE_SIZE`)
- **Tipos permitidos:** imágenes (JPEG, PNG, GIF, WebP), PDF, texto (plain, CSV), documentos Office (Word, Excel), archivos comprimidos (ZIP, 7z), JSON
- **Autenticación:** `requireUser()` — 401 si no hay sesión
- **Tenant isolation:** RLS de Supabase + validación implícita vía `user.tenant_id`

### Client-side (componente)
- Validación de tamaño y tipo MIME antes de enviar al servidor
- Feedback visual inmediato si el archivo no cumple requisitos

## Seguridad

- **Bucket privado:** `public: false` — no hay URLs públicas, solo signed URLs
- **Signed URLs:** expiración de 1 hora (3600s)
- **Storage RLS:** 3 policies que validan `auth.role() = 'authenticated'` + tenant isolation via `storage.foldername(name)[1]`
- **DB RLS:** SELECT por tenant, INSERT por tenant + `user_id = auth.uid()`, DELETE por autor o rol admin
- **Filename sanitization:** caracteres no alfanuméricos reemplazados por `_`
- **Rollback on failure:** si el INSERT de metadata falla, se elimina el archivo de Storage

## Flujo de operaciones

### Upload
1. Usuario selecciona archivo (file input o drag & drop)
2. Client valida tamaño y tipo MIME
3. `POST /api/attachments/upload` con `FormData`
4. Server valida autenticación, tamaño y tipo
5. `supabase.storage.upload()` al bucket
6. `INSERT` en `task_attachments` con metadatos
7. Si INSERT falla → rollback: `storage.remove()`
8. Respuesta con el registro creado → client actualiza lista

### Download
1. Click en nombre de archivo o botón ↓
2. `GET /api/attachments/signed-url?id=<attachment_id>`
3. Server verifica ownership (tenant) y genera signed URL
4. Client abre URL en nueva pestaña

### Delete
1. Click en botón ✕ (solo visible para el autor)
2. Confirmación via `confirm()`
3. `POST /api/attachments/delete` con `attachment_id`
4. Server: fetch `storage_path` → DELETE row → `storage.remove()`
5. Client actualiza lista

## Infraestructura backend requerida

Todo está cubierto por la migración `005_task_attachments.sql`:
- ✅ Tabla `task_attachments` con RLS
- ✅ Bucket `task-attachments` (privado)
- ✅ Storage policies (INSERT/SELECT/DELETE)
- ✅ Índices en `task_id` y `tenant_id`
