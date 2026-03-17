import '../../../../shared/services/base_repository.dart';



/// Repositorio que proporciona datos agregados para el dashboard del workspace.

///

/// Opera sobre varias tablas (`projects`, `tasks`, `time_entries`) y aplica

/// filtro por `tenant_id` para garantizar aislamiento multi-tenant.

class DashboardRepository extends BaseRepository {

  /// Devuelve el nÃºmero total de proyectos del tenant.

  Future<int> getTotalProjects(String tenantId) async {

    final List<dynamic> rows = await client

        .from('projects')

        .select('id')

        .eq('tenant_id', tenantId);



    return rows.length;

  }



  /// Devuelve el nÃºmero total de tareas del tenant.

  Future<int> getTotalTasks(String tenantId) async {

    final List<dynamic> rows = await client

        .from('tasks')

        .select('id')

        .eq('tenant_id', tenantId);



    return rows.length;

  }



  /// Devuelve el nÃºmero de tareas completadas (status = 'done') del tenant.

  Future<int> getCompletedTasks(String tenantId) async {

    final List<dynamic> rows = await client

        .from('tasks')

        .select('id')

        .eq('tenant_id', tenantId)

        .eq('status', 'done');



    return rows.length;

  }



  /// Devuelve el total de minutos registrados en el tenant.

  Future<int> getTrackedTime(String tenantId) async {

    final List<dynamic> rows = await client

        .from('time_entries')

        .select('minutes')

        .eq('tenant_id', tenantId);



    int total = 0;

    for (final dynamic row in rows) {

      total += (row as Map<String, dynamic>)['minutes'] as int;

    }

    return total;

  }



  /// Devuelve los IDs Ãºnicos de usuarios que tienen al menos una entrada

  /// de tiempo o tarea asignada en el tenant.

  Future<int> getActiveUsers(String tenantId) async {

    final List<dynamic> rows = await client

        .from('time_entries')

        .select('user_id')

        .eq('tenant_id', tenantId);



    final Set<String> userIds = <String>{};

    for (final dynamic row in rows) {

      userIds.add((row as Map<String, dynamic>)['user_id'] as String);

    }

    return userIds.length;

  }



  /// Devuelve las Ãºltimas entradas de tiempo del tenant para la sección

  /// de actividad reciente.

  Future<List<RecentActivity>> getRecentActivity(String tenantId) async {

    final List<dynamic> rows = await client

        .from('time_entries')

        .select('id, task_id, user_id, minutes, source, note, created_at')

        .eq('tenant_id', tenantId)

        .order('created_at', ascending: false)

        .limit(10);



    return rows

        .map((dynamic r) =>

            RecentActivity.fromMap(r as Map<String, dynamic>))

        .toList();

  }

}



/// Modelo ligero para un elemento de actividad reciente en el dashboard.

class RecentActivity {

  const RecentActivity({

    required this.id,

    required this.taskId,

    required this.userId,

    required this.minutes,

    required this.source,

    this.note,

    required this.createdAt,

  });



  final String id;

  final String taskId;

  final String userId;

  final int minutes;

  final String source;

  final String? note;

  final DateTime createdAt;



  factory RecentActivity.fromMap(Map<String, dynamic> map) {

    return RecentActivity(

      id: map['id'] as String,

      taskId: map['task_id'] as String,

      userId: map['user_id'] as String,

      minutes: map['minutes'] as int,

      source: (map['source'] as String?) ?? 'manual',

      note: map['note'] as String?,

      createdAt: DateTime.parse(map['created_at'] as String),

    );

  }



  String get formattedDuration {

    final int h = minutes ~/ 60;

    final int m = minutes % 60;

    if (h == 0) return '${m}m';

    if (m == 0) return '${h}h';

    return '${h}h ${m}m';

  }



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

}

