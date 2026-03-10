import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/data/mock_models.dart';
import '../../app/data/mock_repository.dart';
import '../../app/providers/app_providers.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_tokens.dart';
import '../../app/ui/app_widgets.dart';

class WorkspaceRoutePage extends ConsumerWidget {
  const WorkspaceRoutePage({required this.route, super.key});

  final String route;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (route == AppRoutes.dashboard) {
      return const _DashboardOverviewPage();
    }

    final WorkspacePageData data = ref.watch(workspacePageProvider(route));
    return _WorkspaceView(data: data, breadcrumb: _breadcrumbFor(route));
  }
}

class ProjectDetailPage extends StatelessWidget {
  const ProjectDetailPage({required this.projectId, super.key});

  final String projectId;

  @override
  Widget build(BuildContext context) {
    return _WorkspaceView(
      data: projectDetailData(projectId),
      breadcrumb: 'WORKSPACE / PROYECTOS / DETALLE',
    );
  }
}

class ProjectMembersPage extends StatelessWidget {
  const ProjectMembersPage({required this.projectId, super.key});

  final String projectId;

  @override
  Widget build(BuildContext context) {
    return _WorkspaceView(
      data: projectMembersData(projectId),
      breadcrumb: 'WORKSPACE / PROYECTOS / MIEMBROS',
    );
  }
}

class ProjectMilestonesPage extends StatelessWidget {
  const ProjectMilestonesPage({required this.projectId, super.key});

  final String projectId;

  @override
  Widget build(BuildContext context) {
    return _WorkspaceView(
      data: projectMilestonesData(projectId),
      breadcrumb: 'WORKSPACE / PROYECTOS / HITOS',
    );
  }
}

class TaskDetailPage extends StatelessWidget {
  const TaskDetailPage({required this.taskId, super.key});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    return _WorkspaceView(
      data: taskDetailData(taskId),
      breadcrumb: 'WORKSPACE / TAREAS / DETALLE',
    );
  }
}

class InvoiceDetailPage extends StatelessWidget {
  const InvoiceDetailPage({required this.invoiceId, super.key});

  final String invoiceId;

  @override
  Widget build(BuildContext context) {
    return _WorkspaceView(
      data: invoiceDetailData(invoiceId),
      breadcrumb: 'WORKSPACE / FACTURAS / DETALLE',
    );
  }
}

class _DashboardOverviewPage extends StatelessWidget {
  const _DashboardOverviewPage();

  @override
  Widget build(BuildContext context) {
    final DashboardSnapshot data = dashboardSnapshot;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool desktop = constraints.maxWidth >= 1320;
        final bool tablet = constraints.maxWidth >= 920 && !desktop;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'WORKSPACE / DASHBOARD',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              if (desktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      flex: 4,
                      child: Column(
                        children: <Widget>[
                          _TaskBannerPanel(data: data.banner),
                          const SizedBox(height: AppSpacing.lg),
                          _SprintPanel(data: data.sprint),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: <Widget>[
                          _TaskListPanel(tasks: data.tasks),
                          const SizedBox(height: AppSpacing.lg),
                          _ProjectPanel(projects: data.projects),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    SizedBox(
                      width: 320,
                      child: Column(
                        children: <Widget>[
                          _TeamPanel(team: data.team),
                          const SizedBox(height: AppSpacing.lg),
                          _UpgradePanel(data: data.upgrade),
                          const SizedBox(height: AppSpacing.lg),
                          _MessagesPanel(messages: data.messages),
                        ],
                      ),
                    ),
                  ],
                )
              else if (tablet)
                Column(
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(child: _TaskBannerPanel(data: data.banner)),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(child: _SprintPanel(data: data.sprint)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _TaskListPanel(tasks: data.tasks),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(child: _ProjectPanel(projects: data.projects)),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: Column(
                            children: <Widget>[
                              _TeamPanel(team: data.team),
                              const SizedBox(height: AppSpacing.lg),
                              _MessagesPanel(messages: data.messages),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _UpgradePanel(data: data.upgrade),
                  ],
                )
              else
                Column(
                  children: <Widget>[
                    _TaskBannerPanel(data: data.banner),
                    const SizedBox(height: AppSpacing.lg),
                    _SprintPanel(data: data.sprint),
                    const SizedBox(height: AppSpacing.lg),
                    _TaskListPanel(tasks: data.tasks),
                    const SizedBox(height: AppSpacing.lg),
                    _ProjectPanel(projects: data.projects),
                    const SizedBox(height: AppSpacing.lg),
                    _TeamPanel(team: data.team),
                    const SizedBox(height: AppSpacing.lg),
                    _UpgradePanel(data: data.upgrade),
                    const SizedBox(height: AppSpacing.lg),
                    _MessagesPanel(messages: data.messages),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _TaskBannerPanel extends StatelessWidget {
  const _TaskBannerPanel({required this.data});

  final DashboardTaskBannerData data;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(data.eyebrow, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xl),
          Text(data.title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(data.subtitle, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            data.taskCount,
            style: Theme.of(
              context,
            ).textTheme.displayLarge?.copyWith(color: AppColors.accent),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text('OPEN TASKS', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton.icon(
            onPressed: () => handleAction(context, data.cta),
            icon: Icon(data.cta.icon, size: 18),
            label: Text(data.cta.label),
          ),
        ],
      ),
    );
  }
}

class _SprintPanel extends StatelessWidget {
  const _SprintPanel({required this.data});

  final SprintPanelData data;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      tone: AppTone.mint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(data.title, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(data.sprintLabel, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: <Widget>[
              SizedBox(
                width: 104,
                height: 104,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    CircularProgressIndicator(
                      value: 1,
                      strokeWidth: 8,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.stroke,
                      ),
                    ),
                    CircularProgressIndicator(
                      value: data.percent / 100,
                      strokeWidth: 8,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.accent,
                      ),
                    ),
                    Text(
                      '${data.percent}%',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      data.completed,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      data.inProgress,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      data.pending,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TaskListPanel extends StatelessWidget {
  const _TaskListPanel({required this.tasks});

  final List<StreetTaskItem> tasks;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(title: 'Task list', subtitle: 'ACTIVE WORK'),
          const SizedBox(height: AppSpacing.lg),
          ...tasks.map(
            (StreetTaskItem task) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: InkWell(
                onTap: () => handleRouteOrMessage(
                  context,
                  task.route,
                  'La tarea esta preparada para detalle, aun sin persistencia real.',
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.panelElevated,
                    borderRadius: AppRadius.card,
                    border: Border.all(color: AppColors.stroke),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              task.title,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          ToneChip(
                            label: task.statusLabel,
                            tone: task.statusTone,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        task.meta,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              task.counts,
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ),
                          Text(
                            task.due,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectPanel extends StatelessWidget {
  const _ProjectPanel({required this.projects});

  final List<ProjectMonogramData> projects;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(title: 'My active project', subtitle: 'PROJECTS'),
          const SizedBox(height: AppSpacing.lg),
          ...projects.map(
            (ProjectMonogramData project) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: InkWell(
                onTap: () => handleRouteOrMessage(
                  context,
                  project.route,
                  'El detalle del proyecto ya existe y esta conectado a la navegacion.',
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.panelElevated,
                        borderRadius: AppRadius.card,
                        border: Border.all(color: AppColors.stroke),
                      ),
                      child: Text(
                        project.initials,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            project.name,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            project.client,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      project.dateLabel,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamPanel extends StatelessWidget {
  const _TeamPanel({required this.team});

  final List<TeamMemberData> team;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(title: 'Team members', subtitle: 'PEOPLE'),
          const SizedBox(height: AppSpacing.lg),
          ...team.map(
            (TeamMemberData member) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Row(
                children: <Widget>[
                  AvatarBadge(label: member.initials),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          member.name,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text(
                          member.role.toUpperCase(),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UpgradePanel extends StatelessWidget {
  const _UpgradePanel({required this.data});

  final UpgradeNoteData data;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      tone: AppTone.mint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(data.title, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: AppSpacing.md),
          Text(
            data.priceLine,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(color: AppColors.accent),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(data.description, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: AppSpacing.md),
          TextButton.icon(
            onPressed: () => handleAction(context, data.cta),
            icon: Icon(data.cta.icon, size: 16),
            label: Text(data.cta.label.toUpperCase()),
          ),
        ],
      ),
    );
  }
}

class _MessagesPanel extends StatelessWidget {
  const _MessagesPanel({required this.messages});

  final List<MessagePreviewData> messages;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(title: 'Recent messages', subtitle: 'INBOX'),
          const SizedBox(height: AppSpacing.lg),
          ...messages.map(
            (MessagePreviewData message) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: InkWell(
                onTap: () => handleRouteOrMessage(
                  context,
                  message.route,
                  'El mensaje esta maquetado. La fuente real llegara desde notificaciones.',
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      message.author,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: message.unread
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      message.preview,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Divider(color: AppColors.stroke, height: 1),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkspaceView extends StatelessWidget {
  const _WorkspaceView({required this.data, required this.breadcrumb});

  final WorkspacePageData data;
  final String breadcrumb;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool desktop = constraints.maxWidth >= 1280;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(breadcrumb, style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: AppSpacing.md),
              WorkspaceHero(data: data),
              if (data.metrics.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                _MetricGrid(metrics: data.metrics),
              ],
              const SizedBox(height: AppSpacing.lg),
              if (desktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: _MainColumn(data: data)),
                    const SizedBox(width: AppSpacing.lg),
                    SizedBox(width: 320, child: _AsideColumn(data: data)),
                  ],
                )
              else ...<Widget>[
                _MainColumn(data: data),
                const SizedBox(height: AppSpacing.lg),
                _AsideColumn(data: data),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.metrics});

  final List<StatMetric> metrics;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        int columns = 1;
        if (constraints.maxWidth >= 1000) {
          columns = 4;
        } else if (constraints.maxWidth >= 720) {
          columns = 2;
        }

        final double cardWidth =
            (constraints.maxWidth - ((columns - 1) * AppSpacing.md)) / columns;

        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: metrics
              .map(
                (StatMetric metric) => SizedBox(
                  width: cardWidth,
                  child: MetricCard(metric: metric),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _MainColumn extends StatelessWidget {
  const _MainColumn({required this.data});

  final WorkspacePageData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        if (data.formSections.isNotEmpty) ...<Widget>[
          FormPreviewPanel(sections: data.formSections),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (data.collections.isNotEmpty) ...<Widget>[
          CollectionPanel(
            title: data.collectionTitle,
            subtitle: 'MODULE BLOCKS',
            items: data.collections,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (data.lanes.isNotEmpty) ...<Widget>[
          BoardPanel(lanes: data.lanes),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (data.tableRows.isNotEmpty && data.tableColumns.isNotEmpty)
          DataTablePanel(
            title: data.tableTitle,
            subtitle: 'DATA TABLE',
            columns: <String>[...data.tableColumns, 'Accion'],
            rows: data.tableRows,
          ),
      ],
    );
  }
}

class _AsideColumn extends StatelessWidget {
  const _AsideColumn({required this.data});

  final WorkspacePageData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        InsightPanel(
          title: data.insightTitle,
          value: data.insightValue,
          body: data.insightBody,
        ),
        if (data.timeline.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          TimelinePanel(
            title: data.timelineTitle,
            subtitle: 'EVENT LOG',
            items: data.timeline,
          ),
        ],
      ],
    );
  }
}

String _breadcrumbFor(String route) {
  if (route.contains('/projects')) return 'WORKSPACE / PROYECTOS';
  if (route.contains('/tasks')) return 'WORKSPACE / TAREAS';
  if (route.contains('/time')) return 'WORKSPACE / TIEMPO';
  if (route.contains('/reports')) return 'WORKSPACE / REPORTES';
  if (route.contains('/ai/')) return 'WORKSPACE / IA';
  if (route.contains('/integrations')) return 'WORKSPACE / INTEGRACIONES';
  if (route.contains('/invoices')) return 'WORKSPACE / FACTURAS';
  if (route.contains('/notifications')) return 'WORKSPACE / NOTIFICACIONES';
  if (route.contains('/settings')) return 'WORKSPACE / AJUSTES';
  if (route.contains('/profile')) return 'WORKSPACE / PERFIL';
  return 'WORKSPACE / DASHBOARD';
}
