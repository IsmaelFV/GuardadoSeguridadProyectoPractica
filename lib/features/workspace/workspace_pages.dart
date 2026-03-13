import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/data/mock_models.dart';
import '../../app/data/mock_repository.dart';
import '../../app/providers/app_providers.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_theme_mode.dart';
import '../../app/theme/app_tokens.dart';
import '../../app/ui/app_widgets.dart';

class WorkspaceRoutePage extends ConsumerWidget {
  const WorkspaceRoutePage({required this.route, super.key});

  final String route;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (route == AppRoutes.settingsBranding) {
      return const _BrandingWorkspacePage();
    }

    if (route == AppRoutes.dashboard) {
      return const _DashboardOverviewPage();
    }

    final WorkspacePageData data = ref.watch(workspacePageProvider(route));
    return _WorkspaceView(data: data, breadcrumb: _breadcrumbFor(route));
  }
}

class _BrandingWorkspacePage extends ConsumerWidget {
  const _BrandingWorkspacePage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final WorkspacePageData data = ref.watch(
      workspacePageProvider(AppRoutes.settingsBranding),
    );
    final WorkspaceSpecialPanelData? themePanel = data.specialPanels
        .where(
          (WorkspaceSpecialPanelData panel) =>
              panel.type == WorkspaceSpecialPanelType.themeModeControl,
        )
        .cast<WorkspaceSpecialPanelData?>()
        .firstOrNull;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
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
              Text(
                'WORKSPACE / AJUSTES / BRANDING',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              _BrandingHeroPanel(data: data),
              if (themePanel != null) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                _ThemeModeControlPanel(
                  data: themePanel,
                  emphasizeVisibility: true,
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              const _CustomCursorControlPanel(),
              if (data.formSections.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                _BrandingSectionGrid(sections: data.formSections),
              ],
            ],
          ),
        );
      },
    );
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

class _DashboardOverviewPage extends ConsumerWidget {
  const _DashboardOverviewPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DemoRole? demoRole = ref.watch(demoRoleProvider);

    if (demoRole == DemoRole.admin) return const _AdminDashboard();
    if (demoRole == DemoRole.member) return const _MemberDashboard();
    if (demoRole == DemoRole.client) return const _ClientDashboard();

    // PM or default (no demo / logged in)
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
    final AppColorTokens colors = context.colors;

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
            ).textTheme.displayLarge?.copyWith(color: colors.accent),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'TAREAS ABIERTAS',
            style: Theme.of(context).textTheme.labelMedium,
          ),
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
    final AppColorTokens colors = context.colors;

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
                      valueColor: AlwaysStoppedAnimation<Color>(colors.stroke),
                    ),
                    CircularProgressIndicator(
                      value: data.percent / 100,
                      strokeWidth: 8,
                      valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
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
    final AppColorTokens colors = context.colors;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(
            title: 'Lista de tareas',
            subtitle: 'TRABAJO ACTIVO',
          ),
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
                    color: colors.panelElevated,
                    borderRadius: AppRadius.card,
                    border: Border.all(color: colors.stroke),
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
    final AppColorTokens colors = context.colors;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(
            title: 'Mi proyecto activo',
            subtitle: 'PROYECTOS',
          ),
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
                        color: colors.panelElevated,
                        borderRadius: AppRadius.card,
                        border: Border.all(color: colors.stroke),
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
          const SectionHeader(
            title: 'Miembros del equipo',
            subtitle: 'PERSONAS',
          ),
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
    final AppColorTokens colors = context.colors;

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
            ).textTheme.headlineSmall?.copyWith(color: colors.accent),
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
    final AppColorTokens colors = context.colors;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(
            title: 'Mensajes recientes',
            subtitle: 'BANDEJA DE ENTRADA',
          ),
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
                    Divider(color: colors.stroke, height: 1),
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
        final bool showAside = _shouldShowAside(data);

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
              Text(breadcrumb, style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: AppSpacing.md),
              WorkspaceHero(data: data),
              if (data.metrics.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                _MetricGrid(metrics: data.metrics),
              ],
              if (_shouldShowMainContent(data)) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                if (desktop && showAside)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(child: _MainColumn(data: data)),
                      const SizedBox(width: AppSpacing.lg),
                      SizedBox(width: 320, child: _AsideColumn(data: data)),
                    ],
                  )
                else if (desktop)
                  _MainColumn(data: data)
                else ...<Widget>[
                  _MainColumn(data: data),
                  if (showAside) ...<Widget>[
                    const SizedBox(height: AppSpacing.lg),
                    _AsideColumn(data: data),
                  ],
                ],
              ] else if (showAside) ...<Widget>[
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
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (data.specialPanels.isNotEmpty) ...<Widget>[
          ...data.specialPanels.map(
            (WorkspaceSpecialPanelData panel) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: _SpecialPanel(data: panel),
            ),
          ),
        ],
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

class _SpecialPanel extends StatelessWidget {
  const _SpecialPanel({required this.data});

  final WorkspaceSpecialPanelData data;

  @override
  Widget build(BuildContext context) {
    switch (data.type) {
      case WorkspaceSpecialPanelType.themeModeControl:
        return _ThemeModeControlPanel(data: data);
    }
  }
}

class _ThemeModeControlPanel extends ConsumerWidget {
  const _ThemeModeControlPanel({
    required this.data,
    this.emphasizeVisibility = false,
  });

  final WorkspaceSpecialPanelData data;
  final bool emphasizeVisibility;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColorTokens colors = context.colors;
    final AppThemePreference currentPreference = ref.watch(
      themePreferenceProvider,
    );

    return SurfaceCard(
      tone: AppTone.mint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeader(
            title: data.title,
            subtitle: 'THEME MODE',
            trailing: ToneChip(
              label: currentPreference.label,
              tone: AppTone.mint,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(data.description, style: Theme.of(context).textTheme.bodyMedium),
          if (emphasizeVisibility) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'CAMBIO GLOBAL DE TEMA',
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: colors.accent),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool stacked = constraints.maxWidth < 620;
              final List<Widget> options = AppThemePreference.values
                  .map(
                    (AppThemePreference preference) => _ThemeModeOption(
                      preference: preference,
                      selected: preference == currentPreference,
                      onTap: () => ref
                          .read(themePreferenceProvider.notifier)
                          .update(preference),
                    ),
                  )
                  .toList(growable: false);

              if (stacked) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: options
                      .map(
                        (Widget option) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: option,
                        ),
                      )
                      .toList(),
                );
              }

              return Row(
                children: options
                    .asMap()
                    .entries
                    .map(
                      (MapEntry<int, Widget> entry) => Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: entry.key == options.length - 1
                                ? 0
                                : AppSpacing.sm,
                          ),
                          child: entry.value,
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.panelElevated,
              borderRadius: AppRadius.card,
              border: Border.all(color: colors.stroke),
            ),
            child: Text(
              'La preferencia se guarda localmente y se aplica de inmediato a todo el workspace, auth y onboarding.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomCursorControlPanel extends ConsumerWidget {
  const _CustomCursorControlPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColorTokens colors = context.colors;
    final bool isEnabled = ref.watch(customCursorEnabledProvider);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeader(
            title: 'Cursor Personalizado',
            subtitle: 'INTERFAZ',
            trailing: ToneChip(
              label: isEnabled ? 'ACTIVO' : 'INACTIVO',
              tone: isEnabled ? AppTone.mint : AppTone.slate,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Activa o desactiva el cursor minimalista.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          SwitchListTile(
            title: Text(
              'Usar cursor de punto',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            value: isEnabled,
            onChanged: (bool value) =>
                ref.read(customCursorEnabledProvider.notifier).state = value,
            activeColor: colors.accent,
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}

class _BrandingHeroPanel extends StatelessWidget {
  const _BrandingHeroPanel({required this.data});

  final WorkspacePageData data;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ToneChip(label: data.eyebrow, tone: AppTone.slate),
          const SizedBox(height: AppSpacing.lg),
          Text(data.title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(data.description, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          Text(
            data.heroLabel.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: <Widget>[
              ElevatedButton.icon(
                onPressed: () => handleAction(context, data.primaryAction),
                icon: Icon(data.primaryAction.icon, size: 18),
                label: Text(data.primaryAction.label.toUpperCase()),
              ),
              OutlinedButton.icon(
                onPressed: () => handleAction(context, data.secondaryAction),
                icon: Icon(data.secondaryAction.icon, size: 18),
                label: Text(data.secondaryAction.label.toUpperCase()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BrandingSectionGrid extends StatelessWidget {
  const _BrandingSectionGrid({required this.sections});

  final List<FormSectionData> sections;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool singleColumn = constraints.maxWidth < 940;
          final double itemWidth = singleColumn
              ? constraints.maxWidth
              : (constraints.maxWidth - AppSpacing.md) / 2;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SectionHeader(
                title: 'Bloques de branding',
                subtitle: 'CONFIGURATION MAP',
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: sections
                    .map(
                      (FormSectionData section) => SizedBox(
                        width: itemWidth,
                        child: _BrandingSectionCard(section: section),
                      ),
                    )
                    .toList(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BrandingSectionCard extends StatelessWidget {
  const _BrandingSectionCard({required this.section});

  final FormSectionData section;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.panelElevated,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.stroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            section.title.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            section.description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          ...section.fields.map(
            (String field) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: colors.panel,
                borderRadius: AppRadius.card,
                border: Border.all(color: colors.stroke),
              ),
              child: Text(field, style: Theme.of(context).textTheme.bodySmall),
            ),
          ),
          if (section.note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                section.note,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
        ],
      ),
    );
  }
}

class _ThemeModeOption extends StatelessWidget {
  const _ThemeModeOption({
    required this.preference,
    required this.selected,
    required this.onTap,
  });

  final AppThemePreference preference;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.card,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: selected ? colors.accentBackground : colors.panelElevated,
            borderRadius: AppRadius.card,
            border: Border.all(color: selected ? colors.accent : colors.stroke),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 2,
                height: 24,
                color: selected ? colors.accent : colors.strokeStrong,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  preference.label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: selected ? colors.textPrimary : colors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AsideColumn extends StatelessWidget {
  const _AsideColumn({required this.data});

  final WorkspacePageData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (data.showInsightPanel)
          InsightPanel(
            title: data.insightTitle,
            value: data.insightValue,
            body: data.insightBody,
          ),
        if (data.timeline.isNotEmpty) ...<Widget>[
          if (data.showInsightPanel) const SizedBox(height: AppSpacing.lg),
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

bool _shouldShowMainContent(WorkspacePageData data) {
  return data.specialPanels.isNotEmpty ||
      data.formSections.isNotEmpty ||
      data.collections.isNotEmpty ||
      data.lanes.isNotEmpty ||
      (data.tableRows.isNotEmpty && data.tableColumns.isNotEmpty);
}

bool _shouldShowAside(WorkspacePageData data) {
  return data.showInsightPanel || data.timeline.isNotEmpty;
}

// ---------------------------------------------------------------------------
// Admin dashboard
// ---------------------------------------------------------------------------

class _AdminDashboard extends StatelessWidget {
  const _AdminDashboard();

  @override
  Widget build(BuildContext context) {
    final DashboardSnapshot base = dashboardSnapshot;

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
                'ADMIN / DASHBOARD',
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
                          _AdminBannerPanel(),
                          const SizedBox(height: AppSpacing.lg),
                          _SprintPanel(data: base.sprint),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: <Widget>[
                          _TaskListPanel(tasks: base.tasks),
                          const SizedBox(height: AppSpacing.lg),
                          _ProjectPanel(projects: base.projects),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    SizedBox(
                      width: 320,
                      child: Column(
                        children: <Widget>[
                          _AdminUsersPanel(),
                          const SizedBox(height: AppSpacing.lg),
                          _AdminBillingPanel(),
                          const SizedBox(height: AppSpacing.lg),
                          _MessagesPanel(messages: base.messages),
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
                        Expanded(child: _AdminBannerPanel()),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(child: _SprintPanel(data: base.sprint)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _TaskListPanel(tasks: base.tasks),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(child: _ProjectPanel(projects: base.projects)),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(child: _AdminUsersPanel()),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _AdminBillingPanel(),
                  ],
                )
              else
                Column(
                  children: <Widget>[
                    _AdminBannerPanel(),
                    const SizedBox(height: AppSpacing.lg),
                    _SprintPanel(data: base.sprint),
                    const SizedBox(height: AppSpacing.lg),
                    _TaskListPanel(tasks: base.tasks),
                    const SizedBox(height: AppSpacing.lg),
                    _ProjectPanel(projects: base.projects),
                    const SizedBox(height: AppSpacing.lg),
                    _AdminUsersPanel(),
                    const SizedBox(height: AppSpacing.lg),
                    _AdminBillingPanel(),
                    const SizedBox(height: AppSpacing.lg),
                    _MessagesPanel(messages: base.messages),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _AdminBannerPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return SurfaceCard(
      tone: AppTone.mint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'PANEL DE ADMINISTRACIÓN',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'ATLAS STUDIO',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Gestión del tenant: usuarios, roles, facturación, integraciones y seguridad.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            '12',
            style: Theme.of(
              context,
            ).textTheme.displayLarge?.copyWith(color: colors.accent),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'USUARIOS ACTIVOS',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton.icon(
            onPressed: () => showFeatureSnackBar(
              context,
              'Gestión de usuarios preparada para el backend.',
            ),
            icon: const Icon(Icons.people_rounded, size: 18),
            label: const Text('GESTIONAR EQUIPO'),
          ),
        ],
      ),
    );
  }
}

class _AdminUsersPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(title: 'Usuarios y roles', subtitle: 'RBAC'),
          const SizedBox(height: AppSpacing.lg),
          ...<_AdminUserRow>[
            const _AdminUserRow('CV', 'Carlos Vega', 'ADMIN', AppTone.coral),
            const _AdminUserRow('JM', 'Jesus Martin', 'PM LEAD', AppTone.mint),
            const _AdminUserRow('AR', 'Ana Ruiz', 'DEV', AppTone.sky),
            const _AdminUserRow('LV', 'Luis Vega', 'DEV', AppTone.sky),
            const _AdminUserRow('ND', 'Nora Diaz', 'DESIGNER', AppTone.amber),
            const _AdminUserRow('LP', 'Laura Pinto', 'CLIENTE', AppTone.slate),
          ].map(
            (_AdminUserRow u) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Row(
                children: <Widget>[
                  AvatarBadge(label: u.initials),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      u.name,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  ToneChip(label: u.role, tone: u.tone),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminUserRow {
  const _AdminUserRow(this.initials, this.name, this.role, this.tone);
  final String initials, name, role;
  final AppTone tone;
}

class _AdminBillingPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      tone: AppTone.mint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(
            title: 'Facturación',
            subtitle: 'RESUMEN',
            trailing: ToneChip(label: 'ENTERPRISE', tone: AppTone.mint),
          ),
          const SizedBox(height: AppSpacing.lg),
          ...<MapEntry<String, String>>[
            const MapEntry('Facturas pendientes', '3 — 2.400 EUR'),
            const MapEntry('Integraciones', 'Git, Calendar, Slack'),
            const MapEntry('MFA', 'Habilitado'),
            const MapEntry('API Keys', '3 activas'),
          ].map(
            (MapEntry<String, String> e) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    e.key.toUpperCase(),
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  Text(e.value, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Member dashboard
// ---------------------------------------------------------------------------

class _MemberDashboard extends StatelessWidget {
  const _MemberDashboard();

  @override
  Widget build(BuildContext context) {
    final DashboardSnapshot base = dashboardSnapshot;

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
                'MI ESPACIO / DASHBOARD',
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
                          _MemberBannerPanel(),
                          const SizedBox(height: AppSpacing.lg),
                          _SprintPanel(data: base.sprint),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(flex: 5, child: _MemberTasksPanel()),
                    const SizedBox(width: AppSpacing.lg),
                    SizedBox(
                      width: 320,
                      child: Column(
                        children: <Widget>[
                          _MemberTimePanel(),
                          const SizedBox(height: AppSpacing.lg),
                          _MemberNotificationsPanel(),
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
                        Expanded(child: _MemberBannerPanel()),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(child: _SprintPanel(data: base.sprint)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _MemberTasksPanel(),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(child: _MemberTimePanel()),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(child: _MemberNotificationsPanel()),
                      ],
                    ),
                  ],
                )
              else
                Column(
                  children: <Widget>[
                    _MemberBannerPanel(),
                    const SizedBox(height: AppSpacing.lg),
                    _SprintPanel(data: base.sprint),
                    const SizedBox(height: AppSpacing.lg),
                    _MemberTasksPanel(),
                    const SizedBox(height: AppSpacing.lg),
                    _MemberTimePanel(),
                    const SizedBox(height: AppSpacing.lg),
                    _MemberNotificationsPanel(),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MemberBannerPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'MIS TAREAS DE HOY',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Buenos días, Ana',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Tienes 4 tareas asignadas. 1 está bloqueada.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            '4',
            style: Theme.of(
              context,
            ).textTheme.displayLarge?.copyWith(color: colors.accent),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'TAREAS PENDIENTES',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton.icon(
            onPressed: () => context.go(AppRoutes.tasks),
            icon: const Icon(Icons.checklist_rounded, size: 18),
            label: const Text('VER MIS TAREAS'),
          ),
        ],
      ),
    );
  }
}

class _MemberTasksPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(
            title: 'Mis tareas asignadas',
            subtitle: 'TRABAJO ACTIVO',
          ),
          const SizedBox(height: AppSpacing.lg),
          ...<StreetTaskItem>[
            StreetTaskItem(
              title: 'IMPLEMENTAR RBAC MIDDLEWARE',
              meta: 'PM+IA / backend',
              counts: '50 / 30',
              due: '14.03.2026',
              statusLabel: 'EN PROGRESO',
              statusTone: AppTone.amber,
              route: AppRoutes.taskDetail('rbac-multiempresa'),
            ),
            StreetTaskItem(
              title: 'TESTS E2E DEL DASHBOARD',
              meta: 'PM+IA / testing',
              counts: '20 / 4',
              due: '18.03.2026',
              statusLabel: 'POR HACER',
              statusTone: AppTone.slate,
              route: AppRoutes.taskDetail('tests-e2e'),
            ),
            StreetTaskItem(
              title: 'FIX: TOKEN REFRESH LOOP',
              meta: 'PM+IA / bug',
              counts: '8 / 2',
              due: '13.03.2026',
              statusLabel: 'BLOQUEADA',
              statusTone: AppTone.coral,
              route: AppRoutes.taskDetail('token-fix'),
            ),
          ].map(
            (StreetTaskItem task) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: InkWell(
                onTap: () => handleRouteOrMessage(
                  context,
                  task.route,
                  'La tarea está preparada para detalle.',
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.panelElevated,
                    borderRadius: AppRadius.card,
                    border: Border.all(color: colors.stroke),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              task.title,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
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

class _MemberTimePanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(title: 'Registro de tiempo', subtitle: 'HOY'),
          const SizedBox(height: AppSpacing.lg),
          ...<MapEntry<String, String>>[
            const MapEntry('RBAC middleware', '3h 20m'),
            const MapEntry('Code review PR #41', '1h 15m'),
            const MapEntry('Standup + planificación', '0h 45m'),
          ].map(
            (MapEntry<String, String> e) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      e.key,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  ToneChip(label: e.value, tone: AppTone.mint),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text('TOTAL HOY', style: Theme.of(context).textTheme.labelMedium),
              Text(
                '5h 20m',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(color: colors.accent),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MemberNotificationsPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(title: 'Notificaciones', subtitle: 'ACTIVIDAD'),
          const SizedBox(height: AppSpacing.lg),
          ...<_NotifItem>[
            const _NotifItem('Jesus te asignó una tarea', 'Hace 15 min', true),
            const _NotifItem('PR #42 necesita tu review', 'Hace 1h', true),
            const _NotifItem('Sprint 04 actualizado', 'Hace 3h', false),
            const _NotifItem('Tarea "API docs" completada', 'Ayer', false),
          ].map(
            (_NotifItem n) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: n.unread ? colors.accent : colors.stroke,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          n.text,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontWeight: n.unread
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                        ),
                        Text(
                          n.when,
                          style: Theme.of(context).textTheme.labelSmall,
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

class _NotifItem {
  const _NotifItem(this.text, this.when, this.unread);
  final String text, when;
  final bool unread;
}

// ---------------------------------------------------------------------------
// Client dashboard
// ---------------------------------------------------------------------------

class _ClientDashboard extends StatelessWidget {
  const _ClientDashboard();

  @override
  Widget build(BuildContext context) {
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
                'CLIENTE / VISTA DE PROYECTO',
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
                          _ClientBannerPanel(),
                          const SizedBox(height: AppSpacing.lg),
                          _ClientProgressPanel(),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: <Widget>[
                          _ClientMilestonesPanel(),
                          const SizedBox(height: AppSpacing.lg),
                          _ClientDeliverablesPanel(),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    SizedBox(width: 320, child: _ClientMessagesPanel()),
                  ],
                )
              else if (tablet)
                Column(
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(child: _ClientBannerPanel()),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(child: _ClientProgressPanel()),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _ClientMilestonesPanel(),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(child: _ClientDeliverablesPanel()),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(child: _ClientMessagesPanel()),
                      ],
                    ),
                  ],
                )
              else
                Column(
                  children: <Widget>[
                    _ClientBannerPanel(),
                    const SizedBox(height: AppSpacing.lg),
                    _ClientProgressPanel(),
                    const SizedBox(height: AppSpacing.lg),
                    _ClientMilestonesPanel(),
                    const SizedBox(height: AppSpacing.lg),
                    _ClientDeliverablesPanel(),
                    const SizedBox(height: AppSpacing.lg),
                    _ClientMessagesPanel(),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ClientBannerPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      tone: AppTone.sky,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'PROGRESO DE TU PROYECTO',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'PM+IA DASHBOARD',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Vista de solo lectura del estado actual. Consulta hitos, entregas y comunícate con el equipo.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: const <Widget>[
              ToneChip(label: 'SOLO LECTURA', tone: AppTone.slate),
              ToneChip(label: 'SPRINT 04', tone: AppTone.mint),
            ],
          ),
        ],
      ),
    );
  }
}

class _ClientProgressPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return SurfaceCard(
      tone: AppTone.mint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('PROGRESO', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: AppSpacing.sm),
          Text('Sprint 04', style: Theme.of(context).textTheme.titleLarge),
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
                      valueColor: AlwaysStoppedAnimation<Color>(colors.stroke),
                    ),
                    CircularProgressIndicator(
                      value: 0.72,
                      strokeWidth: 8,
                      valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
                    ),
                    Text(
                      '72%',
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
                      '22 completadas',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '7 en progreso',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '5 pendientes',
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

class _ClientMilestonesPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(title: 'Hitos del proyecto', subtitle: 'ROADMAP'),
          const SizedBox(height: AppSpacing.lg),
          ...<_MilestoneItem>[
            const _MilestoneItem('Diseño UX aprobado', '15 Feb', 100),
            const _MilestoneItem('Backend API v1', '01 Mar', 100),
            const _MilestoneItem('Frontend dashboard', '15 Mar', 72),
            const _MilestoneItem('Testing & QA', '01 Abr', 10),
            const _MilestoneItem('Lanzamiento producción', '15 Abr', 0),
          ].map(
            (_MilestoneItem m) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colors.panelElevated,
                  borderRadius: AppRadius.card,
                  border: Border.all(color: colors.stroke),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          m.percent == 100
                              ? Icons.check_circle_rounded
                              : Icons.flag_rounded,
                          size: 18,
                          color: m.percent == 100
                              ? toneColor(colors, AppTone.sky)
                              : colors.textMuted,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            m.title,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        ToneChip(
                          label: m.percent == 100
                              ? 'COMPLETADO'
                              : '${m.percent}%',
                          tone: m.percent == 100
                              ? AppTone.sky
                              : m.percent > 50
                              ? AppTone.amber
                              : AppTone.slate,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Padding(
                      padding: const EdgeInsets.only(left: 26),
                      child: Text(
                        'Fecha objetivo: ${m.date}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    if (m.percent > 0 && m.percent < 100) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      ClipRRect(
                        borderRadius: AppRadius.pill,
                        child: LinearProgressIndicator(
                          value: m.percent / 100,
                          minHeight: 4,
                          backgroundColor: colors.stroke,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            colors.accent,
                          ),
                        ),
                      ),
                    ],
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

class _MilestoneItem {
  const _MilestoneItem(this.title, this.date, this.percent);
  final String title, date;
  final int percent;
}

class _ClientDeliverablesPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(
            title: 'Entregas recientes',
            subtitle: 'COMPLETADAS',
          ),
          const SizedBox(height: AppSpacing.lg),
          ...<MapEntry<String, String>>[
            const MapEntry(
              'Módulo de autenticación',
              '10 Mar — Sanctum + RBAC',
            ),
            const MapEntry(
              'Dashboard principal',
              '08 Mar — Responsive + dark mode',
            ),
            const MapEntry(
              'Sistema de rutas',
              '05 Mar — 31 rutas configuradas',
            ),
            const MapEntry('Onboarding wizard', '01 Mar — 4 pasos completos'),
          ].map(
            (MapEntry<String, String> d) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.check_circle_rounded,
                    size: 20,
                    color: toneColor(colors, AppTone.sky),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          d.key,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text(
                          d.value,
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

class _ClientMessagesPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(title: 'Mensajes', subtitle: 'COMUNICACIÓN'),
          const SizedBox(height: AppSpacing.lg),
          ...<_ClientMsg>[
            const _ClientMsg(
              'Jesus Martin',
              'PM Lead',
              'El sprint 04 va según lo previsto. Te comparto el avance.',
              'Hace 2h',
              true,
            ),
            const _ClientMsg(
              'Nora Diaz',
              'Designer',
              'Los mockups del onboarding están listos para tu revisión.',
              'Ayer',
              true,
            ),
            const _ClientMsg(
              'Laura Pinto',
              'Tú',
              'Me gusta la dirección del diseño. Pregunta sobre los colores...',
              'Ayer',
              false,
            ),
          ].map(
            (_ClientMsg m) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: m.unread
                      ? colors.accentBackground
                      : colors.panelElevated,
                  borderRadius: AppRadius.card,
                  border: Border.all(
                    color: m.unread ? colors.accent : colors.stroke,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          m.author,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          '(${m.role})',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const Spacer(),
                        Text(
                          m.when,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(m.text, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: colors.backgroundSoft,
              borderRadius: AppRadius.card,
              border: Border.all(color: colors.stroke),
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.lock_rounded, size: 14, color: colors.textSoft),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Solo lectura — mensajes desde la app real.',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: colors.textSoft),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ClientMsg {
  const _ClientMsg(this.author, this.role, this.text, this.when, this.unread);
  final String author, role, text, when;
  final bool unread;
}
