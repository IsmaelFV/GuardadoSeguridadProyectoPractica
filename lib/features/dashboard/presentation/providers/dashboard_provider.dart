import 'package:flutter_riverpod/flutter_riverpod.dart';



import '../../data/repositories/dashboard_repository.dart';

import '../../../auth/presentation/providers/tenant_provider.dart';



// ---------------------------------------------------------------------------

// Repositorio

// ---------------------------------------------------------------------------



/// Instancia Ãºnica del repositorio de dashboard.

final dashboardRepositoryProvider = Provider<DashboardRepository>(

  (Ref ref) => DashboardRepository(),

);



// ---------------------------------------------------------------------------

// Modelo de datos del dashboard

// ---------------------------------------------------------------------------



/// Snapshot con todas las métricas agregadas del workspace.

class DashboardStats {

  const DashboardStats({

    required this.totalProjects,

    required this.totalTasks,

    required this.completedTasks,

    required this.trackedMinutes,

    required this.activeUsers,

  });



  final int totalProjects;

  final int totalTasks;

  final int completedTasks;

  final int trackedMinutes;

  final int activeUsers;



  /// Porcentaje de tareas completadas (0â€“100).

  double get completionRate =>

      totalTasks > 0 ? (completedTasks / totalTasks) * 100 : 0;



  /// Horas totales registradas con un decimal.

  String get formattedTrackedTime {

    final int h = trackedMinutes ~/ 60;

    final int m = trackedMinutes % 60;

    if (h == 0) return '${m}m';

    if (m == 0) return '${h}h';

    return '${h}h ${m}m';

  }

}



// ---------------------------------------------------------------------------

// Provider de estadísticas (reactivo al tenant activo)

// ---------------------------------------------------------------------------



/// Carga todas las métricas del dashboard para el workspace activo.

///

/// Observa [currentTenantProvider] y se invalida automáticamente cuando

/// el usuario cambia de workspace.

final dashboardStatsProvider = FutureProvider.autoDispose<DashboardStats?>(

  (ref) async {

    final tenant = ref.watch(currentTenantProvider);

    if (tenant == null) return null;



    final repo = ref.read(dashboardRepositoryProvider);



    // Ejecutar consultas en paralelo para minimizar latencia.

    final results = await Future.wait(<Future<int>>[

      repo.getTotalProjects(tenant.id),

      repo.getTotalTasks(tenant.id),

      repo.getCompletedTasks(tenant.id),

      repo.getTrackedTime(tenant.id),

      repo.getActiveUsers(tenant.id),

    ]);



    return DashboardStats(

      totalProjects: results[0],

      totalTasks: results[1],

      completedTasks: results[2],

      trackedMinutes: results[3],

      activeUsers: results[4],

    );

  },

);



// ---------------------------------------------------------------------------

// Provider de actividad reciente

// ---------------------------------------------------------------------------



/// Lista de actividad reciente (Ãºltimos 10 registros de tiempo) del workspace.

final recentActivityProvider =

    FutureProvider.autoDispose<List<RecentActivity>>(

  (ref) async {

    final tenant = ref.watch(currentTenantProvider);

    if (tenant == null) return <RecentActivity>[];



    return ref.read(dashboardRepositoryProvider).getRecentActivity(tenant.id);

  },

);

