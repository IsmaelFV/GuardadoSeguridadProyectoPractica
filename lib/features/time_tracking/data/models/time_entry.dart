/// Modelo de dominio para un registro de tiempo sobre una tarea.
///
/// Refleja la tabla `public.time_entries` de Supabase.
/// Cada entrada representa un bloque de tiempo dedicado a una tarea,
/// ya sea registrado manualmente o mediante un temporizador.
class TimeEntry {
  const TimeEntry({
    required this.id,
    required this.tenantId,
    required this.taskId,
    required this.userId,
    required this.date,
    required this.minutes,
    required this.source,
    this.note,
    required this.createdAt,
  });

  /// UUID del registro de tiempo.
  final String id;

  /// UUID del tenant propietario — aislamiento multi-tenant.
  final String tenantId;

  /// UUID de la tarea a la que pertenece este registro.
  final String taskId;

  /// UUID del usuario que registr el tiempo.
  final String userId;

  /// Fecha a la que corresponde el registro de tiempo.
  final DateTime date;

  /// Minutos dedicados a la tarea.
  final int minutes;

  /// Origen del registro: 'timer' | 'manual'.
  final String source;

  /// Nota opcional del usuario sobre el trabajo realizado.
  final String? note;

  /// Fecha de creacin del registro.
  final DateTime createdAt;

  // ── Helpers de presentacin ───────────────────────────────────────────────

  /// Etiqueta localizada para el origen.
  String get sourceLabel {
    switch (source) {
      case 'timer':
        return 'Temporizador';
      case 'manual':
        return 'Manual';
      default:
        return source;
    }
  }

  /// Formato legible de los minutos (ej. "1h 30m").
  String get formattedDuration {
    final int h = minutes ~/ 60;
    final int m = minutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  /// Construye un [TimeEntry] desde el mapa devuelto por Supabase.
  factory TimeEntry.fromMap(Map<String, dynamic> map) {
    return TimeEntry(
      id: map['id'] as String,
      tenantId: map['tenant_id'] as String,
      taskId: map['task_id'] as String,
      userId: map['user_id'] as String,
      date: DateTime.parse(map['date'] as String),
      minutes: map['minutes'] as int,
      source: (map['source'] as String?) ?? 'manual',
      note: map['note'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Serializa los campos editables para operaciones INSERT/UPDATE en Supabase.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'tenant_id': tenantId,
      'task_id': taskId,
      'user_id': userId,
      'date': date.toIso8601String().substring(0, 10),
      'minutes': minutes,
      'source': source,
      if (note != null) 'note': note,
    };
  }

  /// Copia inmutable con campos opcionales sobreescritos.
  TimeEntry copyWith({
    String? id,
    String? tenantId,
    String? taskId,
    String? userId,
    DateTime? date,
    int? minutes,
    String? source,
    String? note,
    bool clearNote = false,
    DateTime? createdAt,
  }) {
    return TimeEntry(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      taskId: taskId ?? this.taskId,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      minutes: minutes ?? this.minutes,
      source: source ?? this.source,
      note: clearNote ? null : (note ?? this.note),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() =>
      'TimeEntry(id: $id, taskId: $taskId, minutes: $minutes, source: $source)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is TimeEntry && other.id == id);

  @override
  int get hashCode => id.hashCode;
}
