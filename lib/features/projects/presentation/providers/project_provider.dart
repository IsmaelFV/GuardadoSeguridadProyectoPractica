import 'package:flutter_riverpod/flutter_riverpod.dart';



import '../../data/repositories/project_repository.dart';

import '../../data/models/project.dart';

import '../../../auth/presentation/providers/tenant_provider.dart';



// ---------------------------------------------------------------------------

// Repositorio

// ---------------------------------------------------------------------------



/// Instancia Ãºnica del repositorio de proyectos.

final projectRepositoryProvider = Provider<ProjectRepository>(

  (Ref ref) => ProjectRepository(),

);



// ---------------------------------------------------------------------------

// Lista de proyectos  (reactiva al tenant activo)

// ---------------------------------------------------------------------------



/// Lista de proyectos del tenant activo.

///

/// Se recalcula **automáticamente** cada vez que [currentTenantProvider]

/// cambia (nuevo tenant seleccionado o cierre de sesión).

/// El modificador `autoDispose` libera los recursos cuando la UI

/// deja de observar el provider.

final projectsProvider = FutureProvider.autoDispose<List<Project>>((ref) async {

  final tenant = ref.watch(currentTenantProvider);

  if (tenant == null) return <Project>[];



  return ref.read(projectRepositoryProvider).getProjects(tenant.id);

});



// ---------------------------------------------------------------------------

// Controlador de mutaciones

// ---------------------------------------------------------------------------



/// Controla las operaciones de escritura sobre proyectos (crear, editar, borrar).

///

/// El estado es [AsyncValue<void>]: `loading` durante la operación,

/// `data(null)` al completar con éxito, `error(...)` si falla.

/// Tras cada mutación exitosa se invalida [projectsProvider] para

/// forzar una recarga de la lista.

class ProjectController extends StateNotifier<AsyncValue<void>> {

  ProjectController(this._ref) : super(const AsyncValue.data(null));



  final Ref _ref;



  /// Crea un nuevo proyecto en el tenant activo.

  Future<void> createProject({

    required String name,

    String? description,

  }) async {

    final tenant = _ref.read(currentTenantProvider);

    if (tenant == null) return;



    state = const AsyncValue.loading();

    try {

      await _ref.read(projectRepositoryProvider).createProject(

            tenantId: tenant.id,

            name: name,

            description: description,

          );

      _ref.invalidate(projectsProvider);

      state = const AsyncValue.data(null);

    } catch (e, s) {

      state = AsyncValue.error(e, s);

    }

  }



  /// Actualiza un proyecto existente.

  Future<void> updateProject(Project project) async {

    state = const AsyncValue.loading();

    try {

      await _ref.read(projectRepositoryProvider).updateProject(project);

      _ref.invalidate(projectsProvider);

      state = const AsyncValue.data(null);

    } catch (e, s) {

      state = AsyncValue.error(e, s);

    }

  }



  /// Elimina un proyecto por su ID.

  Future<void> deleteProject(String projectId) async {

    state = const AsyncValue.loading();

    try {

      await _ref.read(projectRepositoryProvider).deleteProject(projectId);

      _ref.invalidate(projectsProvider);

      state = const AsyncValue.data(null);

    } catch (e, s) {

      state = AsyncValue.error(e, s);

    }

  }

}



/// Provider del controlador de proyectos.

///

/// `autoDispose` garantiza que el estado de mutación se limpia

/// cuando la pantalla de proyectos deja de estar activa.

final projectControllerProvider =

    StateNotifierProvider.autoDispose<ProjectController, AsyncValue<void>>(

  (ref) => ProjectController(ref),

);

