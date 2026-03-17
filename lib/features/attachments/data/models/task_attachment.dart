/// Modelo de dominio para un archivo adjunto a una tarea.
///
/// Los metadatos se persisten en la tabla `public.task_attachments`
/// y el binario en Supabase Storage (bucket `task-attachments`).
class TaskAttachment {
  const TaskAttachment({
    required this.id,
    required this.tenantId,
    required this.taskId,
    required this.userId,
    required this.fileName,
    required this.fileSize,
    this.mimeType,
    required this.storagePath,
    required this.createdAt,
  });

  /// UUID del adjunto.
  final String id;

  /// UUID del tenant — aislamiento multi-tenant.
  final String tenantId;

  /// UUID de la tarea a la que pertenece.
  final String taskId;

  /// UUID del usuario que subi el archivo.
  final String userId;

  /// Nombre original del archivo (ej. `diseo_v2.pdf`).
  final String fileName;

  /// Tamao en bytes.
  final int fileSize;

  /// Tipo MIME del archivo (ej. `application/pdf`). Nullable.
  final String? mimeType;

  /// Ruta relativa dentro del bucket de Storage.
  final String storagePath;

  /// Fecha de creacin del registro.
  final DateTime createdAt;

  // ── Helpers de presentacin ───────────────────────────────────────────────

  /// Tamao formateado para mostrar en la UI.
  String get fileSizeLabel {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// Extensin del archivo en minúsculas (sin punto).
  String get extension {
    final int dot = fileName.lastIndexOf('.');
    return dot == -1 ? '' : fileName.substring(dot + 1).toLowerCase();
  }

  /// Construye un [TaskAttachment] desde el mapa devuelto por Supabase.
  factory TaskAttachment.fromMap(Map<String, dynamic> map) {
    return TaskAttachment(
      id: map['id'] as String,
      tenantId: map['tenant_id'] as String,
      taskId: map['task_id'] as String,
      userId: map['user_id'] as String,
      fileName: map['file_name'] as String,
      fileSize: map['file_size'] as int,
      mimeType: map['mime_type'] as String?,
      storagePath: map['storage_path'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Serializa los campos para INSERT en Supabase.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'tenant_id': tenantId,
      'task_id': taskId,
      'user_id': userId,
      'file_name': fileName,
      'file_size': fileSize,
      if (mimeType != null) 'mime_type': mimeType,
      'storage_path': storagePath,
    };
  }
}
