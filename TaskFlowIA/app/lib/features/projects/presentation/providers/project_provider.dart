import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/project_repository.dart';
import '../../data/models/project.dart';
import '../../../auth/presentation/providers/tenant_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

final projectRepositoryProvider = Provider<ProjectRepository>(
  (Ref ref) => ProjectRepository(),
);

final projectsProvider = FutureProvider.autoDispose<List<Project>>((ref) async {
  final tenant = ref.watch(currentTenantProvider);
  if (tenant == null) {
    return <Project>[];
  }
  return ref.read(projectRepositoryProvider).getProjects(tenant.id);
});

final projectUsersProvider =
    FutureProvider.autoDispose<List<ProjectUserOption>>((ref) async {
  final tenant = ref.watch(currentTenantProvider);
  if (tenant == null) {
    return <ProjectUserOption>[];
  }
  return ref.read(projectRepositoryProvider).getTenantUsers(tenant.id);
});

class ProjectController extends StateNotifier<AsyncValue<void>> {
  ProjectController(this._ref) : super(const AsyncValue.data(null));

  final Ref _ref;

  Future<void> createProject({
    required String name,
    String? description,
    String status = 'active',
    double? budgetHours,
    List<ProjectMemberInput> members = const <ProjectMemberInput>[],
  }) async {
    final tenant = _ref.read(currentTenantProvider);
    final currentUser = _ref.read(currentAuthUserProvider);
    if (tenant == null || currentUser == null) {
      return;
    }

    state = const AsyncValue.loading();
    try {
      final Project created =
          await _ref.read(projectRepositoryProvider).createProject(
                tenantId: tenant.id,
                name: name,
                description: description,
                status: status,
                budgetHours: budgetHours,
              );
      await _ref.read(projectRepositoryProvider).replaceProjectMembers(
            projectId: created.id,
            tenantId: tenant.id,
            members: members,
            currentUserId: currentUser.id,
          );
      _ref.invalidate(projectsProvider);
      state = const AsyncValue.data(null);
    } catch (e, s) {
      state = AsyncValue.error(e, s);
    }
  }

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

  Future<void> closeProject(String projectId) async {
    final tenant = _ref.read(currentTenantProvider);
    if (tenant == null) {
      return;
    }
    state = const AsyncValue.loading();
    try {
      await _ref.read(projectRepositoryProvider).updateProjectStatus(
            projectId: projectId,
            tenantId: tenant.id,
            status: 'completed',
          );
      _ref.invalidate(projectsProvider);
      state = const AsyncValue.data(null);
    } catch (e, s) {
      state = AsyncValue.error(e, s);
    }
  }

  Future<void> replaceMembers({
    required String projectId,
    required List<ProjectMemberInput> members,
  }) async {
    final tenant = _ref.read(currentTenantProvider);
    final currentUser = _ref.read(currentAuthUserProvider);
    if (tenant == null || currentUser == null) {
      return;
    }

    state = const AsyncValue.loading();
    try {
      await _ref.read(projectRepositoryProvider).replaceProjectMembers(
            projectId: projectId,
            tenantId: tenant.id,
            members: members,
            currentUserId: currentUser.id,
          );
      _ref.invalidate(projectsProvider);
      state = const AsyncValue.data(null);
    } catch (e, s) {
      state = AsyncValue.error(e, s);
    }
  }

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

final projectControllerProvider =
    StateNotifierProvider.autoDispose<ProjectController, AsyncValue<void>>(
  (ref) => ProjectController(ref),
);
