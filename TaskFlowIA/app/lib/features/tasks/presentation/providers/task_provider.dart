import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/task.dart';
import '../../data/repositories/task_repository.dart';
import '../../../auth/presentation/providers/tenant_provider.dart';

final taskRepositoryProvider = Provider<TaskRepository>(
  (Ref ref) => TaskRepository(),
);

final tasksByProjectProvider =
    FutureProvider.autoDispose.family<List<Task>, String>(
  (ref, String projectId) async {
    final tenant = ref.watch(currentTenantProvider);
    if (tenant == null) return <Task>[];

    return ref.read(taskRepositoryProvider).getTasksByProject(projectId);
  },
);

class TaskController extends StateNotifier<AsyncValue<void>> {
  TaskController(this._ref) : super(const AsyncValue.data(null));

  final Ref _ref;

  Future<void> createTask({
    required String tenantId,
    required String projectId,
    String? parentTaskId,
    required String title,
    String? description,
    String priority = 'medium',
    DateTime? dueDate,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _ref.read(taskRepositoryProvider).createTask(
            tenantId: tenantId,
            projectId: projectId,
            parentTaskId: parentTaskId,
            title: title,
            description: description,
            priority: priority,
            dueDate: dueDate,
          );
      _ref.invalidate(tasksByProjectProvider(projectId));
      state = const AsyncValue.data(null);
    } catch (e, s) {
      state = AsyncValue.error(e, s);
    }
  }

  Future<void> updateTask(Task task) async {
    state = const AsyncValue.loading();
    try {
      await _ref.read(taskRepositoryProvider).updateTask(task);
      _ref.invalidate(tasksByProjectProvider(task.projectId));
      state = const AsyncValue.data(null);
    } catch (e, s) {
      state = AsyncValue.error(e, s);
    }
  }

  Future<void> deleteTask(String taskId, String projectId) async {
    state = const AsyncValue.loading();
    try {
      await _ref.read(taskRepositoryProvider).deleteTask(taskId);
      _ref.invalidate(tasksByProjectProvider(projectId));
      state = const AsyncValue.data(null);
    } catch (e, s) {
      state = AsyncValue.error(e, s);
    }
  }
}

final taskControllerProvider =
    StateNotifierProvider.autoDispose<TaskController, AsyncValue<void>>(
  (ref) => TaskController(ref),
);
