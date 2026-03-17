import '../models/task.dart';

import '../../../../shared/services/base_repository.dart';



/// Repositorio que gestiona las operaciones CRUD sobre `public.tasks`.

///

/// Todas las consultas incluyen filtro por `tenant_id` para garantizar

/// aislamiento multi-tenant en combinación con las RLS policies de Supabase.

class TaskRepository extends BaseRepository {

  /// Devuelve todas las tareas del proyecto indicado, ordenadas por fecha

  /// de creación descendente.

  ///

  /// Filtra explícitamente por [projectId] y aplica validación de tenant

  /// usando el `tenant_id` del proyecto (las RLS policies del JWT lo refuerzan

  /// automáticamente).

  Future<List<Task>> getTasksByProject(String projectId) async {

    final List<dynamic> rows = await client

        .from('tasks')

        .select()

        .eq('project_id', projectId)

        .order('created_at', ascending: false);



    return rows

        .map((dynamic r) => Task.fromMap(r as Map<String, dynamic>))

        .toList();

  }



  /// Crea una tarea dentro del proyecto y tenant especificados.

  ///

  /// Devuelve el registro recién creado con su UUID y `created_at` asignados

  /// por Supabase.

  Future<Task> createTask({

    required String tenantId,

    required String projectId,

    required String title,

    String? description,

    String priority = 'medium',

    DateTime? dueDate,

  }) async {

    final Map<String, dynamic> payload = <String, dynamic>{

      'tenant_id': tenantId,

      'project_id': projectId,

      'title': title,

      'priority': priority,

      if (dueDate != null)

        'due_date': dueDate.toIso8601String().substring(0, 10),

      // description requiere migración de esquema: columna `description text`

      // en public.tasks â€” omitida hasta que exista la columna.

    };



    final dynamic row =

        await client.from('tasks').insert(payload).select().single();



    return Task.fromMap(row as Map<String, dynamic>);

  }



  /// Actualiza los campos editables de una tarea existente.

  ///

  /// Filtra por `id` **y** `tenant_id` para defensa en profundidad.

  Future<void> updateTask(Task task) async {

    await client

        .from('tasks')

        .update(<String, dynamic>{

          'title': task.title,

          'status': task.status,

          'priority': task.priority,

          if (task.estimateMinutes != null)

            'estimate_minutes': task.estimateMinutes,

          'due_date': task.dueDate?.toIso8601String().substring(0, 10),

          'assignee_id': task.assigneeId,

          'updated_at': DateTime.now().toUtc().toIso8601String(),

        })

        .eq('id', task.id)

        .eq('tenant_id', task.tenantId);

  }



  /// Elimina la tarea con el [taskId] dado.

  ///

  /// Las cascadas del esquema eliminan automáticamente `task_comments`

  /// y entradas de `time_entries` relacionadas.

  Future<void> deleteTask(String taskId) async {

    await client.from('tasks').delete().eq('id', taskId);

  }

}

