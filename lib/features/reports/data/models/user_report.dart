/// Modelo de dominio para el reporte de tiempo de un usuario.
///
/// Resume todo el tiempo registrado por un usuario dentro del tenant,
/// con desglose por proyecto.
class UserReport {
  const UserReport({
    required this.userId,
    required this.userEmail,
    required this.totalMinutes,
    required this.totalEntries,
    required this.projectBreakdown,
  });

  /// UUID del usuario.
  final String userId;

  /// Email del usuario.
  final String userEmail;

  /// Minutos totales registrados por el usuario.
  final int totalMinutes;

  /// Número total de entradas de tiempo.
  final int totalEntries;

  /// Desglose de tiempo por proyecto.
  final List<ProjectTimeBreakdown> projectBreakdown;

  /// Horas totales con formato legible.
  String get formattedTotalTime {
    final int h = totalMinutes ~/ 60;
    final int m = totalMinutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }
}

/// Desglose de tiempo registrado por un usuario en un proyecto.
class ProjectTimeBreakdown {
  const ProjectTimeBreakdown({
    required this.projectId,
    required this.projectName,
    required this.totalMinutes,
    required this.entryCount,
  });

  final String projectId;
  final String projectName;
  final int totalMinutes;
  final int entryCount;

  String get formattedTime {
    final int h = totalMinutes ~/ 60;
    final int m = totalMinutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }
}
