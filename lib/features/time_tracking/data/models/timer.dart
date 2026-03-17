/// Modelo de dominio para un temporizador activo sobre una tarea.
///
/// Refleja la tabla `public.timers` de Supabase.
/// Un temporizador representa una sesin de trabajo en curso o finalizada.
/// Al detenerse, genera automticamente un [TimeEntry] con source 'timer'.
class Timer {
  const Timer({
    required this.id,
    required this.tenantId,
    required this.taskId,
    required this.userId,
    required this.startedAt,
    this.stoppedAt,
  });

  /// UUID del temporizador.
  final String id;

  /// UUID del tenant propietario — aislamiento multi-tenant.
  final String tenantId;

  /// UUID de la tarea sobre la que se mide el tiempo.
  final String taskId;

  /// UUID del usuario que inici el temporizador.
  final String userId;

  /// Marca de tiempo de inicio del temporizador.
  final DateTime startedAt;

  /// Marca de tiempo de parada. Null si el temporizador sigue activo.
  final DateTime? stoppedAt;

  // ── Helpers de presentacin ───────────────────────────────────────────────

  /// `true` si el temporizador sigue corriendo.
  bool get isRunning => stoppedAt == null;

  /// Duracin transcurrida desde el inicio hasta ahora (o hasta la parada).
  Duration get elapsed {
    final DateTime end = stoppedAt ?? DateTime.now().toUtc();
    return end.difference(startedAt);
  }

  /// Formato legible del tiempo transcurrido (ej. "01:23:45").
  String get formattedElapsed {
    final Duration d = elapsed;
    final String hh = d.inHours.toString().padLeft(2, '0');
    final String mm = (d.inMinutes % 60).toString().padLeft(2, '0');
    final String ss = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }

  /// Construye un [Timer] desde el mapa devuelto por Supabase.
  factory Timer.fromMap(Map<String, dynamic> map) {
    return Timer(
      id: map['id'] as String,
      tenantId: map['tenant_id'] as String,
      taskId: map['task_id'] as String,
      userId: map['user_id'] as String,
      startedAt: DateTime.parse(map['started_at'] as String),
      stoppedAt: map['stopped_at'] != null
          ? DateTime.parse(map['stopped_at'] as String)
          : null,
    );
  }

  /// Serializa los campos editables para operaciones INSERT/UPDATE en Supabase.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'tenant_id': tenantId,
      'task_id': taskId,
      'user_id': userId,
      'started_at': startedAt.toUtc().toIso8601String(),
      if (stoppedAt != null)
        'stopped_at': stoppedAt!.toUtc().toIso8601String(),
    };
  }

  /// Copia inmutable con campos opcionales sobreescritos.
  Timer copyWith({
    String? id,
    String? tenantId,
    String? taskId,
    String? userId,
    DateTime? startedAt,
    DateTime? stoppedAt,
    bool clearStoppedAt = false,
  }) {
    return Timer(
      id: id ?? this.id,
      tenantId: tenantId ?? this.tenantId,
      taskId: taskId ?? this.taskId,
      userId: userId ?? this.userId,
      startedAt: startedAt ?? this.startedAt,
      stoppedAt:
          clearStoppedAt ? null : (stoppedAt ?? this.stoppedAt),
    );
  }

  @override
  String toString() =>
      'Timer(id: $id, taskId: $taskId, running: $isRunning)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Timer && other.id == id);

  @override
  int get hashCode => id.hashCode;
}
