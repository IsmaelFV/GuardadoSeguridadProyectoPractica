import 'package:flutter_riverpod/flutter_riverpod.dart';



import '../../data/repositories/task_repository.dart';

import '../../data/models/task.dart';

import '../../../auth/presentation/providers/tenant_provider.dart';



// ---------------------------------------------------------------------------

// Repositorio

// ---------------------------------------------------------------------------



/// Instancia Ãºnica del repositorio de tareas.

final taskRepositoryProvider = Provider<TaskRepository>(

  (Ref ref) => TaskRepository(),

);



// ---------------------------------------------------------------------------

// Lista de tareas  (reactiva a projectId y tenant activo)

// ---------------------------------------------------------------------------



/// Lista de tareas de un proyecto concreto.

///

/// Acepta [projectId] como parámetro de familia y observa

/// [currentTenantProvider] para invalidarse automáticamente cuando

/// el usuario cambia de workspace.

///

/// El modificador `autoDispose` libera recursos al salir de la pantalla.

final tasksByProjectProvider =

    FutureProvider.autoDispose.family<List<Task>, String>(

  (ref, String projectId) async {

    // Al observar el tenant activo, el provider se invalida si éste cambia.

    final tenant = ref.watch(currentTenantProvider);

    if (tenant == null) return <Task>[];



    return ref

        .read(taskRepositoryProvider)

        .getTasksByProject(projectId);

  },

);



// ---------------------------------------------------------------------------

// Controlador de mutaciones

// ---------------------------------------------------------------------------



/// Controla las operaciones de escritura sobre tareas (crear, editar, borrar).

///

/// El estado es [AsyncValue<void>]: `loading` durante la operación,

/// `data(null)` al completar, `error(...)` si falla.

/// Tras cada mutación exitosa invalida [tasksByProjectProvider] para

/// forzar recarga de la lista.

class TaskController extends StateNotifier<AsyncValue<void>> {

  TaskController(this._ref) : super(const AsyncValue.data(null));



  final Ref _ref;



  /// Crea una nueva tarea en el proyecto y tenant especificados.

  Future<void> createTask({

    required String tenantId,

    required String projectId,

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



  /// Actualiza una tarea existente.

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



  /// Elimina una tarea por su ID.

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



/// Provider del controlador de tareas.

///

/// `autoDispose` limpia el estado de mutación al salir de la pantalla.

final taskControllerProvider =

    StateNotifierProvider.autoDispose<TaskController, AsyncValue<void>>(

  (ref) => TaskController(ref),

);

