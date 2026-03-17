import 'package:flutter_riverpod/flutter_riverpod.dart';



import '../../data/repositories/report_repository.dart';

import '../../../projects/data/models/project.dart';

import '../../data/models/project_report.dart';

import '../../data/models/user_report.dart';

import '../../../projects/presentation/providers/project_provider.dart';

import '../../../auth/presentation/providers/tenant_provider.dart';



// ---------------------------------------------------------------------------

// Repositorio

// ---------------------------------------------------------------------------



/// Instancia Ãºnica del repositorio de reportes.

final reportRepositoryProvider = Provider<ReportRepository>(

  (Ref ref) => ReportRepository(),

);



// ---------------------------------------------------------------------------

// Estado de filtros

// ---------------------------------------------------------------------------



/// Filtros activos del módulo de reportes.

class ReportFilters {

  const ReportFilters({

    this.projectId,

    this.userId,

    this.from,

    this.to,

  });



  final String? projectId;

  final String? userId;

  final DateTime? from;

  final DateTime? to;



  ReportFilters copyWith({

    String? projectId,

    bool clearProject = false,

    String? userId,

    bool clearUser = false,

    DateTime? from,

    bool clearFrom = false,

    DateTime? to,

    bool clearTo = false,

  }) {

    return ReportFilters(

      projectId: clearProject ? null : (projectId ?? this.projectId),

      userId: clearUser ? null : (userId ?? this.userId),

      from: clearFrom ? null : (from ?? this.from),

      to: clearTo ? null : (to ?? this.to),

    );

  }

}



/// Notifier que gestiona los filtros del módulo de reportes.

class ReportFiltersNotifier extends StateNotifier<ReportFilters> {

  ReportFiltersNotifier() : super(const ReportFilters());



  void setProject(String? projectId) {

    state = state.copyWith(

      projectId: projectId,

      clearProject: projectId == null,

    );

  }



  void setUser(String? userId) {

    state = state.copyWith(

      userId: userId,

      clearUser: userId == null,

    );

  }



  void setDateRange(DateTime? from, DateTime? to) {

    state = state.copyWith(

      from: from,

      clearFrom: from == null,

      to: to,

      clearTo: to == null,

    );

  }



  void reset() {

    state = const ReportFilters();

  }

}



final reportFiltersProvider =

    StateNotifierProvider.autoDispose<ReportFiltersNotifier, ReportFilters>(

  (ref) => ReportFiltersNotifier(),

);



// ---------------------------------------------------------------------------

// Reporte por proyecto

// ---------------------------------------------------------------------------



/// Reporte de tiempo del proyecto seleccionado en los filtros.

///

/// Devuelve `null` si no hay proyecto seleccionado.

final projectReportProvider =

    FutureProvider.autoDispose<ProjectReport?>((ref) async {

  final tenant = ref.watch(currentTenantProvider);

  final filters = ref.watch(reportFiltersProvider);



  if (tenant == null || filters.projectId == null) return null;



  return ref.read(reportRepositoryProvider).getProjectReport(

        filters.projectId!,

        tenantId: tenant.id,

        from: filters.from,

        to: filters.to,

      );

});



// ---------------------------------------------------------------------------

// Reporte por usuario

// ---------------------------------------------------------------------------



/// Reporte de tiempo del usuario seleccionado en los filtros.

///

/// Devuelve `null` si no hay usuario seleccionado.

final userReportProvider =

    FutureProvider.autoDispose<UserReport?>((ref) async {

  final tenant = ref.watch(currentTenantProvider);

  final filters = ref.watch(reportFiltersProvider);



  if (tenant == null || filters.userId == null) return null;



  return ref.read(reportRepositoryProvider).getUserReport(

        filters.userId!,

        tenantId: tenant.id,

        from: filters.from,

        to: filters.to,

      );

});



// ---------------------------------------------------------------------------

// Datos auxiliares para filtros

// ---------------------------------------------------------------------------



/// Lista de proyectos del tenant para el selector de filtro.

///

/// Reutiliza [projectsProvider] que ya existe.

final reportProjectsProvider =

    FutureProvider.autoDispose<List<Project>>((ref) async {

  final projects = await ref.watch(projectsProvider.future);

  return projects;

});



/// Lista de usuarios del tenant para el selector de filtro.

final reportUsersProvider =

    FutureProvider.autoDispose<List<ReportUser>>((ref) async {

  final tenant = ref.watch(currentTenantProvider);

  if (tenant == null) return <ReportUser>[];



  return ref.read(reportRepositoryProvider).getTenantUsers(tenant.id);

});

