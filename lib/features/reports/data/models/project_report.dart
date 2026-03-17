/// Modelo de dominio para el reporte de tiempo de un proyecto.
///
/// Agrupa las entradas de tiempo por tarea, proporcionando un resumen
/// de minutos totales, número de entradas y desglose por tarea.
class ProjectReport {
  const ProjectReport({
    required this.projectId,
    required this.projectName,
    required this.totalMinutes,
    required this.totalEntries,
    required this.taskBreakdown,
  });

  /// UUID del proyecto.
  final String projectId;

  /// Nombre del proyecto.
  final String projectName;

  /// Minutos totales registrados en el proyecto.
  final int totalMinutes;

  /// Número total de entradas de tiempo.
  final int totalEntries;

  /// Desglose de tiempo por tarea.
  final List<TaskTimeBreakdown> taskBreakdown;

  /// Horas totales con formato legible.
  String get formattedTotalTime {
    final int h = totalMinutes ~/ 60;
    final int m = totalMinutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }
}

/// Desglose de tiempo registrado en una tarea concreta.
class TaskTimeBreakdown {
  const TaskTimeBreakdown({
    required this.taskId,
    required this.taskTitle,
    required this.taskStatus,
    required this.totalMinutes,
    required this.entryCount,
  });

  final String taskId;
  final String taskTitle;
  final String taskStatus;
  final int totalMinutes;
  final int entryCount;

  String get formattedTime {
    final int h = totalMinutes ~/ 60;
    final int m = totalMinutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  /// Construye un [TaskTimeBreakdown] desde un mapa con joins de Supabase.
  factory TaskTimeBreakdown.fromAggregated({
    required String taskId,
    required String taskTitle,
    required String taskStatus,
    required int totalMinutes,
    required int entryCount,
  }) {
    return TaskTimeBreakdown(
      taskId: taskId,
      taskTitle: taskTitle,
      taskStatus: taskStatus,
      totalMinutes: totalMinutes,
      entryCount: entryCount,
    );
  }
}
