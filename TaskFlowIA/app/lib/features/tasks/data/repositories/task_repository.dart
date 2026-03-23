import '../models/task.dart';
import '../../../../shared/services/base_repository.dart';

class TaskRepository extends BaseRepository {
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

  Future<Task> createTask({
    required String tenantId,
    required String projectId,
    String? parentTaskId,
    required String title,
    String? description,
    String priority = 'medium',
    DateTime? dueDate,
  }) async {
    final Map<String, dynamic> payload = <String, dynamic>{
      'tenant_id': tenantId,
      'project_id': projectId,
      if (parentTaskId != null) 'parent_task_id': parentTaskId,
      'title': title,
      'priority': priority,
      if (dueDate != null)
        'due_date': dueDate.toIso8601String().substring(0, 10),
      // description se mantiene fuera hasta que la columna exista en el schema real.
    };

    final dynamic row =
        await client.from('tasks').insert(payload).select().single();
    return Task.fromMap(row as Map<String, dynamic>);
  }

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

  Future<void> deleteTask(String taskId) async {
    await client.from('tasks').delete().eq('id', taskId);
  }
}
