# Módulo de Archivos Adjuntos — Informe técnico

## Resumen

Implementación del sistema de archivos adjuntos para tareas, utilizando **Supabase Storage** para almacenamiento de binarios y una tabla de metadatos `task_attachments` para indexación y consultas.

---

## Arquitectura

```
┌──────────────────────────┐
│     TaskFilesWidget      │  UI — lista de adjuntos + subida + eliminación
├──────────────────────────┤
│   AttachmentController   │  Riverpod StateNotifier — mutaciones
│  taskAttachmentsProvider │  FutureProvider.autoDispose.family<List, taskId>
├──────────────────────────┤
│  AttachmentRepository    │  Supabase Storage + tabla task_attachments
├──────────────────────────┤
│     TaskAttachment       │  Modelo de dominio (fromMap / toMap)
└──────────────────────────┘
```

## Archivos creados / modificados

| Archivo | Tipo | Descripción |
|---------|------|-------------|
| `lib/domain/models/task_attachment.dart` | **Nuevo** | Modelo inmutable con campos: id, tenantId, taskId, userId, fileName, fileSize, mimeType, storagePath, createdAt. Helpers: `fileSizeLabel`, `extension`. |
| `lib/data/repositories/attachment_repository.dart` | **Nuevo** | Repositorio con métodos `getTaskAttachments`, `uploadFile`, `deleteAttachment`, `getDownloadUrl`. Integra Storage + tabla de metadatos. |
| `lib/app/providers/attachment_provider.dart` | **Nuevo** | `attachmentRepositoryProvider` (singleton), `taskAttachmentsProvider` (FutureProvider.family por taskId), `AttachmentController` (upload/delete). |
| `lib/features/workspace/widgets/task_files_widget.dart` | **Nuevo** | Widget completo con: encabezado, botón de subida con `file_picker`, lista de adjuntos con icono por tipo, botón eliminar con confirmación. |
| `lib/features/workspace/tasks_page.dart` | **Modificado** | Añadido icono de clip (📎) en `_TaskRow` que abre diálogo con `TaskFilesWidget`. |
| `pubspec.yaml` | **Modificado** | Añadida dependencia `file_picker: ^8.3.7`. |
| `backend/supabase/migrations/005_task_attachments.sql` | **Nuevo** | Tabla `task_attachments`, índices, RLS policies, bucket Storage + policies. |

## Modelo de datos

### Tabla `public.task_attachments`

| Columna | Tipo | Descripción |
|---------|------|-------------|
| `id` | `uuid` PK | Identificador único |
| `tenant_id` | `uuid` FK → tenants | Aislamiento multi-tenant |
| `task_id` | `uuid` FK → tasks | Tarea padre (CASCADE) |
| `user_id` | `uuid` FK → users | Usuario que subió el archivo |
| `file_name` | `text` | Nombre original del archivo |
| `file_size` | `integer` | Tamaño en bytes (> 0) |
| `mime_type` | `text` | Tipo MIME (nullable) |
| `storage_path` | `text` | Ruta relativa en el bucket |
| `created_at` | `timestamptz` | Fecha de creación |

### Bucket de Storage

- **Nombre**: `task-attachments`
- **Acceso**: Privado (URLs firmadas de 1 hora)
- **Estructura de rutas**: `<tenant_id>/<task_id>/<timestamp>_<filename>`
- **Políticas**: INSERT / SELECT / DELETE filtradas por tenant del usuario autenticado

## Seguridad

- **RLS en tabla**: SELECT/INSERT restringidos al tenant del usuario. DELETE solo por el autor o admin.
- **RLS en Storage**: Las 3 operaciones (insert/select/delete) validan que la primera carpeta de la ruta sea el `tenant_id` del usuario autenticado.
- **URLs firmadas**: Los archivos no son públicos; se generan URLs temporales de 1 hora vía `createSignedUrl`.
- **Aislamiento multi-tenant**: Doble barrera — RLS de Supabase + ruta de Storage con tenant_id como prefijo.

## Flujo de uso

1. El usuario hace clic en el icono 📎 de cualquier tarea en la lista.
2. Se abre un diálogo con la lista de archivos adjuntos existentes.
3. El botón «Subir archivo» abre el selector nativo del SO (`file_picker`).
4. El archivo seleccionado se sube a Storage y se registra en la tabla.
5. La lista se refresca automáticamente (invalidación del provider).
6. Para eliminar, clic en ✕ → confirmación → se elimina de Storage y tabla.

## Dependencias añadidas

- `file_picker: ^8.3.7` — Selector de archivos multiplataforma (Windows, macOS, Linux, Android, iOS, Web).

## Estado

✅ Cero errores de compilación / lint.
✅ `flutter pub get` ejecutado correctamente.
