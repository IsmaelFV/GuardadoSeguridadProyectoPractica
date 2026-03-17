import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';



import '../providers/dashboard_provider.dart';

import '../../../../config/theme/app_tokens.dart';

import '../../data/repositories/dashboard_repository.dart';

import '../widgets/recent_activity_list.dart';

import '../widgets/stats_card.dart';



// ---------------------------------------------------------------------------

// Página principal del Dashboard

// ---------------------------------------------------------------------------



/// Pantalla que muestra un resumen general del workspace activo:

/// métricas clave y actividad reciente.

class DashboardPage extends ConsumerWidget {

  const DashboardPage({super.key});



  @override

  Widget build(BuildContext context, WidgetRef ref) {

    final AsyncValue<DashboardStats?> statsAsync =

        ref.watch(dashboardStatsProvider);

    final AsyncValue<List<RecentActivity>> activityAsync =

        ref.watch(recentActivityProvider);



    return SingleChildScrollView(

      padding: const EdgeInsets.fromLTRB(

        AppSpacing.lg,

        AppSpacing.lg,

        AppSpacing.lg,

        AppSpacing.xl,

      ),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: <Widget>[

          // â”€â”€ Cabecera â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

          Text(

            'WORKSPACE / DASHBOARD',

            style: Theme.of(context).textTheme.labelMedium,

          ),

          const SizedBox(height: AppSpacing.lg),



          // â”€â”€ Métricas â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

          statsAsync.when(

            loading: () => const Padding(

              padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),

              child: Center(child: CircularProgressIndicator()),

            ),

            error: (Object e, _) => _ErrorCard(message: e.toString()),

            data: (DashboardStats? stats) => stats == null

                ? const _EmptyState()

                : _StatsSection(stats: stats),

          ),



          const SizedBox(height: AppSpacing.lg),



          // â”€â”€ Actividad reciente â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

          activityAsync.when(

            loading: () => const SizedBox.shrink(),

            error: (_, __) => const SizedBox.shrink(),

            data: (List<RecentActivity> activities) =>

                RecentActivityList(activities: activities),

          ),

        ],

      ),

    );

  }

}



// ---------------------------------------------------------------------------

// Sección de tarjetas de métricas

// ---------------------------------------------------------------------------



class _StatsSection extends StatelessWidget {

  const _StatsSection({required this.stats});



  final DashboardStats stats;



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;



    return LayoutBuilder(

      builder: (BuildContext context, BoxConstraints constraints) {

        final int columns = constraints.maxWidth >= 960

            ? 5

            : constraints.maxWidth >= 600

                ? 3

                : 2;



        final List<Widget> cards = <Widget>[

          StatsCard(

            icon: Icons.folder_rounded,

            label: 'Proyectos',

            value: stats.totalProjects.toString(),

            color: colors.accent,

          ),

          StatsCard(

            icon: Icons.task_alt_rounded,

            label: 'Tareas totales',

            value: stats.totalTasks.toString(),

            color: colors.progress,

          ),

          StatsCard(

            icon: Icons.check_circle_rounded,

            label: 'Completadas',

            value: stats.completedTasks.toString(),

            color: colors.done,

          ),

          StatsCard(

            icon: Icons.schedule_rounded,

            label: 'Tiempo registrado',

            value: stats.formattedTrackedTime,

            color: colors.strokeStrong,

          ),

          StatsCard(

            icon: Icons.people_rounded,

            label: 'Usuarios activos',

            value: stats.activeUsers.toString(),

            color: colors.urgent,

          ),

        ];



        return GridView.count(

          shrinkWrap: true,

          physics: const NeverScrollableScrollPhysics(),

          crossAxisCount: columns,

          crossAxisSpacing: AppSpacing.md,

          mainAxisSpacing: AppSpacing.md,

          childAspectRatio: 1.4,

          children: cards,

        );

      },

    );

  }

}



// ---------------------------------------------------------------------------

// Estado vacío

// ---------------------------------------------------------------------------



class _EmptyState extends StatelessWidget {

  const _EmptyState();



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;



    return Container(

      padding: const EdgeInsets.symmetric(

        vertical: AppSpacing.xxl,

        horizontal: AppSpacing.lg,

      ),

      decoration: BoxDecoration(

        color: colors.panel,

        borderRadius: AppRadius.card,

        border: Border.all(color: colors.stroke),

      ),

      child: Column(

        mainAxisSize: MainAxisSize.min,

        children: <Widget>[

          Icon(

            Icons.dashboard_rounded,

            size: 48,

            color: colors.textSoft,

          ),

          const SizedBox(height: AppSpacing.md),

          Text(

            'Sin datos disponibles',

            style: Theme.of(context)

                .textTheme

                .titleMedium

                ?.copyWith(color: colors.textPrimary),

          ),

          const SizedBox(height: AppSpacing.sm),

          Text(

            'Selecciona un workspace para ver las métricas del dashboard.',

            textAlign: TextAlign.center,

            style: Theme.of(context)

                .textTheme

                .bodyMedium

                ?.copyWith(color: colors.textMuted),

          ),

        ],

      ),

    );

  }

}



// ---------------------------------------------------------------------------

// Tarjeta de error

// ---------------------------------------------------------------------------



class _ErrorCard extends StatelessWidget {

  const _ErrorCard({required this.message});



  final String message;



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;



    return Container(

      padding: const EdgeInsets.all(AppSpacing.md),

      decoration: BoxDecoration(

        color: colors.urgent.withOpacity(0.08),

        borderRadius: AppRadius.card,

        border: Border.all(color: colors.urgent.withOpacity(0.3)),

      ),

      child: Row(

        children: <Widget>[

          Icon(Icons.error_outline_rounded, color: colors.urgent, size: 20),

          const SizedBox(width: AppSpacing.sm),

          Expanded(

            child: Text(

              'No se pudo cargar el dashboard: $message',

              style: Theme.of(context)

                  .textTheme

                  .bodySmall

                  ?.copyWith(color: colors.urgent),

            ),

          ),

        ],

      ),

    );

  }

}

