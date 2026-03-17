import '../models/project_report.dart';

import '../models/user_report.dart';

import '../../../../shared/services/base_repository.dart';



/// Repositorio que genera reportes de tiempo agregados.

///

/// Opera sobre las tablas `time_entries`, `tasks`, `projects` y `users`,

/// filtrando siempre por `tenant_id` para aislamiento multi-tenant.

class ReportRepository extends BaseRepository {

  // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  // Reporte por proyecto

  // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€



  /// Devuelve un reporte de tiempo para el proyecto indicado, con desglose

  /// por tarea. Puede filtrarse opcionalmente por rango de fechas.

  Future<ProjectReport> getProjectReport(

    String projectId, {

    required String tenantId,

    DateTime? from,

    DateTime? to,

  }) async {

    // 1. Obtener nombre del proyecto

    final dynamic projectRow = await client

        .from('projects')

        .select('name')

        .eq('id', projectId)

        .eq('tenant_id', tenantId)

        .single();

    final String projectName =

        (projectRow as Map<String, dynamic>)['name'] as String;



    // 2. Obtener tareas del proyecto

    final List<dynamic> taskRows = await client

        .from('tasks')

        .select('id, title, status')

        .eq('project_id', projectId)

        .eq('tenant_id', tenantId);



    final Map<String, Map<String, dynamic>> taskMap = <String, Map<String, dynamic>>{};

    for (final dynamic row in taskRows) {

      final Map<String, dynamic> map = row as Map<String, dynamic>;

      taskMap[map['id'] as String] = map;

    }



    // 3. Obtener entradas de tiempo de esas tareas

    var query = client

        .from('time_entries')

        .select('task_id, minutes')

        .eq('tenant_id', tenantId);



    // Filtrar por tareas del proyecto

    if (taskMap.isNotEmpty) {

      query = query.inFilter('task_id', taskMap.keys.toList());

    } else {

      // Sin tareas â†’ reporte vacío

      return ProjectReport(

        projectId: projectId,

        projectName: projectName,

        totalMinutes: 0,

        totalEntries: 0,

        taskBreakdown: <TaskTimeBreakdown>[],

      );

    }



    if (from != null) {

      query = query.gte('date', from.toIso8601String().substring(0, 10));

    }

    if (to != null) {

      query = query.lte('date', to.toIso8601String().substring(0, 10));

    }



    final List<dynamic> entryRows = await query;



    // 4. Agregar por tarea

    final Map<String, int> minutesByTask = <String, int>{};

    final Map<String, int> countByTask = <String, int>{};

    int totalMinutes = 0;



    for (final dynamic row in entryRows) {

      final Map<String, dynamic> map = row as Map<String, dynamic>;

      final String taskId = map['task_id'] as String;

      final int minutes = map['minutes'] as int;

      minutesByTask[taskId] = (minutesByTask[taskId] ?? 0) + minutes;

      countByTask[taskId] = (countByTask[taskId] ?? 0) + 1;

      totalMinutes += minutes;

    }



    final List<TaskTimeBreakdown> breakdown = minutesByTask.entries

        .map((MapEntry<String, int> entry) {

      final Map<String, dynamic>? task = taskMap[entry.key];

      return TaskTimeBreakdown.fromAggregated(

        taskId: entry.key,

        taskTitle: (task?['title'] as String?) ?? 'Tarea eliminada',

        taskStatus: (task?['status'] as String?) ?? 'unknown',

        totalMinutes: entry.value,

        entryCount: countByTask[entry.key] ?? 0,

      );

    }).toList()

      ..sort((TaskTimeBreakdown a, TaskTimeBreakdown b) =>

          b.totalMinutes.compareTo(a.totalMinutes));



    return ProjectReport(

      projectId: projectId,

      projectName: projectName,

      totalMinutes: totalMinutes,

      totalEntries: entryRows.length,

      taskBreakdown: breakdown,

    );

  }



  // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  // Reporte por usuario

  // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€



  /// Devuelve un reporte de tiempo para el usuario indicado, con desglose

  /// por proyecto. Puede filtrarse opcionalmente por rango de fechas.

  Future<UserReport> getUserReport(

    String userId, {

    required String tenantId,

    DateTime? from,

    DateTime? to,

  }) async {

    // 1. Obtener email del usuario

    final dynamic userRow = await client

        .from('users')

        .select('email')

        .eq('id', userId)

        .eq('tenant_id', tenantId)

        .single();

    final String userEmail =

        (userRow as Map<String, dynamic>)['email'] as String;



    // 2. Obtener entradas de tiempo del usuario

    var query = client

        .from('time_entries')

        .select('task_id, minutes')

        .eq('tenant_id', tenantId)

        .eq('user_id', userId);



    if (from != null) {

      query = query.gte('date', from.toIso8601String().substring(0, 10));

    }

    if (to != null) {

      query = query.lte('date', to.toIso8601String().substring(0, 10));

    }



    final List<dynamic> entryRows = await query;



    // 3. Obtener task_id â†’ project_id mapping

    final Set<String> taskIds = <String>{};

    for (final dynamic row in entryRows) {

      taskIds.add((row as Map<String, dynamic>)['task_id'] as String);

    }



    final Map<String, String> taskToProject = <String, String>{};

    if (taskIds.isNotEmpty) {

      final List<dynamic> taskRows = await client

          .from('tasks')

          .select('id, project_id')

          .inFilter('id', taskIds.toList());



      for (final dynamic row in taskRows) {

        final Map<String, dynamic> map = row as Map<String, dynamic>;

        taskToProject[map['id'] as String] = map['project_id'] as String;

      }

    }



    // 4. Obtener nombres de proyectos

    final Set<String> projectIds = taskToProject.values.toSet();

    final Map<String, String> projectNames = <String, String>{};

    if (projectIds.isNotEmpty) {

      final List<dynamic> projectRows = await client

          .from('projects')

          .select('id, name')

          .inFilter('id', projectIds.toList());



      for (final dynamic row in projectRows) {

        final Map<String, dynamic> map = row as Map<String, dynamic>;

        projectNames[map['id'] as String] = map['name'] as String;

      }

    }



    // 5. Agregar por proyecto

    final Map<String, int> minutesByProject = <String, int>{};

    final Map<String, int> countByProject = <String, int>{};

    int totalMinutes = 0;



    for (final dynamic row in entryRows) {

      final Map<String, dynamic> map = row as Map<String, dynamic>;

      final String taskId = map['task_id'] as String;

      final int minutes = map['minutes'] as int;

      final String projectId =

          taskToProject[taskId] ?? 'unknown';

      minutesByProject[projectId] =

          (minutesByProject[projectId] ?? 0) + minutes;

      countByProject[projectId] =

          (countByProject[projectId] ?? 0) + 1;

      totalMinutes += minutes;

    }



    final List<ProjectTimeBreakdown> breakdown = minutesByProject.entries

        .map((MapEntry<String, int> entry) {

      return ProjectTimeBreakdown(

        projectId: entry.key,

        projectName: projectNames[entry.key] ?? 'Proyecto eliminado',

        totalMinutes: entry.value,

        entryCount: countByProject[entry.key] ?? 0,

      );

    }).toList()

      ..sort((ProjectTimeBreakdown a, ProjectTimeBreakdown b) =>

          b.totalMinutes.compareTo(a.totalMinutes));



    return UserReport(

      userId: userId,

      userEmail: userEmail,

      totalMinutes: totalMinutes,

      totalEntries: entryRows.length,

      projectBreakdown: breakdown,

    );

  }



  // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  // Listados auxiliares para filtros

  // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€



  /// Devuelve la lista de usuarios del tenant (para el selector de filtro).

  Future<List<ReportUser>> getTenantUsers(String tenantId) async {

    final List<dynamic> rows = await client

        .from('users')

        .select('id, email, name')

        .eq('tenant_id', tenantId)

        .order('name');



    return rows

        .map((dynamic r) => ReportUser.fromMap(r as Map<String, dynamic>))

        .toList();

  }

}



/// Modelo ligero de usuario para los filtros del módulo de reportes.

class ReportUser {

  const ReportUser({

    required this.id,

    required this.email,

    this.name,

  });



  final String id;

  final String email;

  final String? name;



  /// Nombre a mostrar en el dropdown (nombre o email como fallback).

  String get displayName => (name != null && name!.isNotEmpty) ? name! : email;



  factory ReportUser.fromMap(Map<String, dynamic> map) {

    return ReportUser(

      id: map['id'] as String,

      email: map['email'] as String,

      name: map['name'] as String?,

    );

  }

}

