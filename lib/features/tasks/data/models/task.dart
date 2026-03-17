/// Modelo de dominio para una tarea dentro de un proyecto.
///
/// Refleja la tabla `public.tasks` de Supabase.
/// El campo [description] es una extensin opcional; se introducir
/// en el esquema mediante una migracin futura que aada la columna
/// `description text` a `public.tasks`.
class Task {
  const Task({
    required this.id,
    required this.tenantId,
    required this.projectId,
    this.parentTaskId,
    required this.title,
    this.description,
    required this.status,
    required this.priority,
    this.estimateMinutes,
    this.dueDate,
    this.assigneeId,
    required this.createdAt,
  });

  /// UUID de la tarea.
  final String id;

  /// UUID del tenant propietario — aislamiento multi-tenant.
  final String tenantId;

  /// UUID del proyecto al que pertenece la tarea.
  final String projectId;

  /// UUID de la tarea padre, si es una sub-tarea. Nullable.
  final String? parentTaskId;

  /// Ttulo corto de la tarea.
  final String title;

  /// Descripcin larga opcional.
  /// Requiere columna `description` en `public.tasks` (migracin pendiente).
  final String? description;

  /// Estado: 'todo' | 'in_progress' | 'done' | 'blocked' | 'cancelled'.
  final String status;

  /// Prioridad: 'low' | 'medium' | 'high' | 'urgent'.
  final String priority;

  /// Estimacin en minutos.
  final int? estimateMinutes;

  /// Fecha lmite de la tarea.
  final DateTime? dueDate;

  /// UUID del usuario asignado. Nullable.
  final String? assigneeId;

  /// Fecha de creacin del registro.
  final DateTime createdAt;

  // ── Helpers de presentacin ───────────────────────────────────────────────

  /// Etiqueta localizada para el estado.
  String get statusLabel {
    switch (status) {
      case 'todo':
        return 'Pendiente';
      case 'in_progress':
        return 'En progreso';
      case 'done':
        return 'Hecho';
      case 'blocked':
        return 'Bloqueado';
      case 'cancelled':
        return 'Cancelado';
      default:
        return status;
    }
  }

  /// Etiqueta localizada para la prioridad.
  String get priorityLabel {
    switch (priority) {
      case 'low':
        return 'Baja';
      case 'medium':
        return 'Media';
      case 'high':
        return 'Alta';
      case 'urgent':
        return 'Urgente';
      default:
        return priority;
    }
  }

  /// Construye un [Task] desde el mapa devuelto por Supabase.
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as String,
      tenantId: map['tenant_id'] as String,
      projectId: map['project_id'] as String,
      parentTaskId: map['parent_task_id'] as String?,
      title: map['title'] as String,
      description: map['description'] as String?,
      status: (map['status'] as String?) ?? 'todo',
      priority: (map['priority'] as String?) ?? 'medium',
      estimateMinutes: map['estimate_minutes'] as int?,
      dueDate: map['due_date'] != null
          ? DateTime.parse(map['due_date'] as String)
          : null,
      assigneeId: map['assignee_id'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Serializa los campos editables para operaciones INSERT/UPDATE en Supabase.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'tenant_id': tenantId,
      'project_id': projectId,
      if (parentTaskId != null) 'parent_task_id': parentTaskId,
      'title': title,
      'status': status,
      'priority': priority,
      if (estimateMinutes != null) 'estimate_minutes': estimateMinutes,
      if (dueDate != null)
        'due_date': dueDate!.toIso8601String().substring(0, 10),
      if (assigneeId != null) 'assignee_id': assigneeId,
    };
  }

  /// Copia inmutable con campos opcionales sobreescritos.
  Task copyWith({
    String? id,
    String? tenantId,
    String? projectId,
    String? parentTaskId,
    bool clearParentTaskId = false,
    String? title,
    String? description,
    bool clearDescription = false,
    String? status,
    String? priority,
    int? estimateMinutes,
    bool clearEstimate = false,
    DateTime? dueDate,
    bool clearDueDate = false,
    String? assigneeId,
    bool clearAssigneeId = false,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      projectId: projectId ?? this.projectId,
      parentTaskId:
          clearParentTaskId ? null : (parentTaskId ?? this.parentTaskId),
      title: title ?? this.title,
      description:
          clearDescription ? null : (description ?? this.description),
      status: status ?? this.status,
      priority: priority ?? this.priority,
      estimateMinutes:
          clearEstimate ? null : (estimateMinutes ?? this.estimateMinutes),
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      assigneeId:
          clearAssigneeId ? null : (assigneeId ?? this.assigneeId),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'Task(id: $id, title: $title, status: $status)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Task && other.id == id);

  @override
  int get hashCode => id.hashCode;
}
