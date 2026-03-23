import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/data/mock_models.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_tokens.dart';
import '../../app/ui/app_widgets.dart';
import 'csv_exporter.dart';

class ReportingPage extends StatefulWidget {
  const ReportingPage({super.key});

  @override
  State<ReportingPage> createState() => _ReportingPageState();
}

class _ReportingPageState extends State<ReportingPage> {
  late Future<List<_ReportingProject>> _projectsFuture;
  late DateTimeRange _dateRange;
  String _selectedProjectId = _allProjectsValue;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    _dateRange = DateTimeRange(
      start: now.subtract(const Duration(days: 30)),
      end: now,
    );
    _projectsFuture = _loadReportingProjects();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<_ReportingProject>>(
      future: _projectsFuture,
      builder: (
        BuildContext context,
        AsyncSnapshot<List<_ReportingProject>> snapshot,
      ) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingState();
        }

        if (snapshot.hasError) {
          return _ErrorState(
            onRetry: () {
              setState(() {
                _projectsFuture = _loadReportingProjects();
              });
            },
          );
        }

        final List<_ReportingProject> projects =
            snapshot.data ?? <_ReportingProject>[];
        if (projects.isEmpty) {
          return const _EmptyDataState();
        }

        final List<_ProjectAggregate> projectRows = _buildProjectAggregates(
          projects: projects,
          selectedProjectId: _selectedProjectId,
          dateRange: _dateRange,
        );
        final _ReportingSummary summary = _buildSummary(projectRows);
        final List<_ReportingTaskView> topOverruns = _buildTopOverruns(
          projects: projects,
          selectedProjectId: _selectedProjectId,
          dateRange: _dateRange,
        );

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
                'WORKSPACE / REPORTES / ESTIMADO VS REAL',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              _FiltersCard(
                projects: projects,
                selectedProjectId: _selectedProjectId,
                dateRange: _dateRange,
                onProjectChanged: (String value) {
                  setState(() {
                    _selectedProjectId = value;
                  });
                },
                onDateRangeTap: () async {
                  final DateTime now = DateTime.now();
                  final DateTimeRange? range = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(now.year - 3),
                    lastDate: DateTime(now.year + 1),
                    initialDateRange: _dateRange,
                  );
                  if (range == null || !context.mounted) {
                    return;
                  }
                  setState(() {
                    _dateRange = range;
                  });
                },
                onExportTap: () => _exportCsv(
                  context: context,
                  summary: summary,
                  projectRows: projectRows,
                  topOverruns: topOverruns,
                  projects: projects,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _KpiGrid(summary: summary),
              const SizedBox(height: AppSpacing.lg),
              _ProjectComparisonCard(rows: projectRows),
              const SizedBox(height: AppSpacing.lg),
              _TopOverrunsCard(items: topOverruns),
            ],
          ),
        );
      },
    );
  }

  Future<void> _exportCsv({
    required BuildContext context,
    required _ReportingSummary summary,
    required List<_ProjectAggregate> projectRows,
    required List<_ReportingTaskView> topOverruns,
    required List<_ReportingProject> projects,
  }) async {
    try {
      final String selectedProjectLabel =
          _selectedProjectId == _allProjectsValue
              ? 'Todos los proyectos'
              : projects
                      .where(
                        (_ReportingProject project) =>
                            project.id == _selectedProjectId,
                      )
                      .map((_ReportingProject project) => project.name)
                      .firstOrNull ??
                  _selectedProjectId;
      final String csv = _buildCsv(
        summary: summary,
        projectRows: projectRows,
        topOverruns: topOverruns,
        dateRange: _dateRange,
        selectedProjectLabel: selectedProjectLabel,
      );
      final String fileName =
          'reporting_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.csv';
      final String? path = await exportCsvFile(fileName: fileName, csv: csv);
      if (!context.mounted) {
        return;
      }
      if (path == null) {
        showFeatureSnackBar(context, 'CSV descargado: $fileName');
      } else {
        showFeatureSnackBar(context, 'CSV generado en: $path');
      }
    } catch (_) {
      if (!context.mounted) {
        return;
      }
      showFeatureSnackBar(
        context,
        'No se pudo exportar el CSV. Reintenta en unos segundos.',
      );
    }
  }
}

class _FiltersCard extends StatelessWidget {
  const _FiltersCard({
    required this.projects,
    required this.selectedProjectId,
    required this.dateRange,
    required this.onProjectChanged,
    required this.onDateRangeTap,
    required this.onExportTap,
  });

  final List<_ReportingProject> projects;
  final String selectedProjectId;
  final DateTimeRange dateRange;
  final ValueChanged<String> onProjectChanged;
  final Future<void> Function() onDateRangeTap;
  final VoidCallback onExportTap;

  @override
  Widget build(BuildContext context) {
    final DateFormat formatter = DateFormat('dd/MM/yyyy');
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeader(
            title: 'Reportes',
            subtitle: 'FILTROS',
            trailing: ElevatedButton.icon(
              onPressed: onExportTap,
              icon: const Icon(Icons.file_download_rounded, size: 18),
              label: const Text('EXPORTAR CSV'),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool compact = constraints.maxWidth < 900;
              if (compact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _ProjectDropdown(
                      projects: projects,
                      value: selectedProjectId,
                      onChanged: onProjectChanged,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton.icon(
                      onPressed: onDateRangeTap,
                      icon: const Icon(Icons.date_range_rounded, size: 18),
                      label: Text(
                        '${formatter.format(dateRange.start)} - '
                        '${formatter.format(dateRange.end)}',
                      ),
                    ),
                  ],
                );
              }

              return Row(
                children: <Widget>[
                  Expanded(
                    child: _ProjectDropdown(
                      projects: projects,
                      value: selectedProjectId,
                      onChanged: onProjectChanged,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  SizedBox(
                    width: 290,
                    child: OutlinedButton.icon(
                      onPressed: onDateRangeTap,
                      icon: const Icon(Icons.date_range_rounded, size: 18),
                      label: Text(
                        '${formatter.format(dateRange.start)} - '
                        '${formatter.format(dateRange.end)}',
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProjectDropdown extends StatelessWidget {
  const _ProjectDropdown({
    required this.projects,
    required this.value,
    required this.onChanged,
  });

  final List<_ReportingProject> projects;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: const InputDecoration(labelText: 'Proyecto'),
      items: <DropdownMenuItem<String>>[
        const DropdownMenuItem<String>(
          value: _allProjectsValue,
          child: Text('Todos los proyectos'),
        ),
        ...projects.map(
          (_ReportingProject project) => DropdownMenuItem<String>(
            value: project.id,
            child: Text(project.name),
          ),
        ),
      ],
      onChanged: (String? nextValue) {
        if (nextValue == null) {
          return;
        }
        onChanged(nextValue);
      },
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.summary});

  final _ReportingSummary summary;

  @override
  Widget build(BuildContext context) {
    final String estimated = '${summary.estimated.toStringAsFixed(1)}h';
    final String real = '${summary.real.toStringAsFixed(1)}h';
    final String consumed = '${summary.consumedPercent.toStringAsFixed(1)}%';
    final String variance = '${summary.variance.toStringAsFixed(1)}h';
    final String varianceDelta = summary.variance >= 0
        ? '+${summary.variancePercent.toStringAsFixed(1)}%'
        : '${summary.variancePercent.toStringAsFixed(1)}%';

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
          children: <Widget>[
            SizedBox(
              width: cardWidth,
              child: MetricCard(
                metric: const _MetricFactory().estimated(estimated),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: MetricCard(
                metric: const _MetricFactory().real(real),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: MetricCard(
                metric: const _MetricFactory().consumed(consumed),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: MetricCard(
                metric:
                    const _MetricFactory().variance(variance, varianceDelta),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MetricFactory {
  const _MetricFactory();

  StatMetric estimated(String value) {
    return StatMetric(
      title: 'Horas estimadas',
      value: value,
      delta: 'Objetivo del rango',
      footnote: 'Estimacion filtrada',
      icon: Icons.rule_rounded,
      tone: AppTone.mint,
    );
  }

  StatMetric real(String value) {
    return StatMetric(
      title: 'Horas reales',
      value: value,
      delta: 'Registro acumulado',
      footnote: 'Tiempo reportado',
      icon: Icons.timer_rounded,
      tone: AppTone.sky,
    );
  }

  StatMetric consumed(String value) {
    return StatMetric(
      title: 'Consumo',
      value: value,
      delta: 'Sobre lo estimado',
      footnote: 'Presupuesto usado',
      icon: Icons.pie_chart_outline_rounded,
      tone: AppTone.amber,
    );
  }

  StatMetric variance(String value, String delta) {
    return StatMetric(
      title: 'Diferencia',
      value: value,
      delta: delta,
      footnote: 'Real - estimado',
      icon: Icons.show_chart_rounded,
      tone: AppTone.coral,
    );
  }
}

class _ProjectComparisonCard extends StatelessWidget {
  const _ProjectComparisonCard({required this.rows});

  final List<_ProjectAggregate> rows;

  @override
  Widget build(BuildContext context) {
    final double maxHours = rows.isEmpty
        ? 0
        : rows
            .map(
              (_ProjectAggregate row) =>
                  row.estimated > row.real ? row.estimated : row.real,
            )
            .fold<double>(
                0, (double prev, double next) => prev > next ? prev : next);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(
            title: 'Comparativa por proyecto',
            subtitle: 'TABLERO',
          ),
          const SizedBox(height: AppSpacing.lg),
          if (rows.isEmpty)
            const Text('No hay datos para los filtros seleccionados.')
          else
            ...rows.map(
              (_ProjectAggregate row) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: _ProjectComparisonRow(row: row, maxHours: maxHours),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProjectComparisonRow extends StatelessWidget {
  const _ProjectComparisonRow({required this.row, required this.maxHours});

  final _ProjectAggregate row;
  final double maxHours;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;
    final double estimatedRatio = maxHours <= 0 ? 0 : row.estimated / maxHours;
    final double realRatio = maxHours <= 0 ? 0 : row.real / maxHours;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                row.projectName,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            Text(
              '${row.real.toStringAsFixed(1)}h / ${row.estimated.toStringAsFixed(1)}h',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: AppRadius.card,
          child: LinearProgressIndicator(
            value: estimatedRatio.clamp(0, 1),
            minHeight: 8,
            backgroundColor: colors.panelElevated,
            valueColor: AlwaysStoppedAnimation<Color>(colors.strokeStrong),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: AppRadius.card,
          child: LinearProgressIndicator(
            value: realRatio.clamp(0, 1),
            minHeight: 8,
            backgroundColor: colors.panelElevated,
            valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
          ),
        ),
      ],
    );
  }
}

class _TopOverrunsCard extends StatelessWidget {
  const _TopOverrunsCard({required this.items});

  final List<_ReportingTaskView> items;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionHeader(
            title: 'Top desviaciones por tarea',
            subtitle: 'DESVÍOS',
          ),
          const SizedBox(height: AppSpacing.lg),
          if (items.isEmpty)
            const Text(
              'No hay tareas con desviacion positiva para los filtros actuales.',
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingTextStyle: Theme.of(context).textTheme.labelMedium,
                dataTextStyle: Theme.of(context).textTheme.bodySmall,
                headingRowColor: WidgetStatePropertyAll<Color>(
                  colors.panelElevated,
                ),
                border: TableBorder.all(color: colors.stroke),
                columns: const <DataColumn>[
                  DataColumn(label: Text('TAREA')),
                  DataColumn(label: Text('PROYECTO')),
                  DataColumn(label: Text('ESTIMADO')),
                  DataColumn(label: Text('REAL')),
                  DataColumn(label: Text('DESVIACION')),
                  DataColumn(label: Text('ACCION')),
                ],
                rows: items
                    .map(
                      (_ReportingTaskView item) => DataRow(
                        cells: <DataCell>[
                          DataCell(Text(item.title)),
                          DataCell(Text(item.projectName)),
                          DataCell(
                              Text('${item.estimated.toStringAsFixed(1)}h')),
                          DataCell(Text('${item.real.toStringAsFixed(1)}h')),
                          DataCell(
                            Text(
                              '+${item.variancePercent.toStringAsFixed(1)}%',
                            ),
                          ),
                          DataCell(
                            TextButton(
                              onPressed: () =>
                                  context.go(AppRoutes.taskDetail(item.taskId)),
                              child: const Text('VER'),
                            ),
                          ),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SurfaceCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'No se pudo cargar reporting.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Reintenta la carga para continuar.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('REINTENTAR'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyDataState extends StatelessWidget {
  const _EmptyDataState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SurfaceCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'No hay datos de reporting disponibles.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Conecta proyectos y registros de tiempo para ver las metricas.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

const String _allProjectsValue = '__all_projects__';

Future<List<_ReportingProject>> _loadReportingProjects() async {
  await Future<void>.delayed(const Duration(milliseconds: 220));
  return _seedProjects;
}

List<_ProjectAggregate> _buildProjectAggregates({
  required List<_ReportingProject> projects,
  required String selectedProjectId,
  required DateTimeRange dateRange,
}) {
  final List<_ReportingProject> selected =
      selectedProjectId == _allProjectsValue
          ? projects
          : projects
              .where((_ReportingProject item) => item.id == selectedProjectId)
              .toList();

  return selected
      .map((_ReportingProject project) {
        final List<_ReportingTask> tasks = project.tasks
            .where((_ReportingTask task) =>
                _isInsideDateRange(task.loggedAt, dateRange))
            .toList();
        final double estimated = tasks.fold<double>(
          0,
          (double sum, _ReportingTask task) => sum + task.estimatedHours,
        );
        final double real = tasks.fold<double>(
          0,
          (double sum, _ReportingTask task) => sum + task.realHours,
        );
        return _ProjectAggregate(
          projectName: project.name,
          estimated: estimated,
          real: real,
        );
      })
      .where((_ProjectAggregate row) => row.estimated > 0 || row.real > 0)
      .toList();
}

_ReportingSummary _buildSummary(List<_ProjectAggregate> rows) {
  final double estimated = rows.fold<double>(
    0,
    (double sum, _ProjectAggregate row) => sum + row.estimated,
  );
  final double real = rows.fold<double>(
    0,
    (double sum, _ProjectAggregate row) => sum + row.real,
  );
  final double consumed = estimated <= 0 ? 0 : (real / estimated) * 100;
  final double variance = real - estimated;
  final double variancePercent =
      estimated <= 0 ? 0 : (variance / estimated) * 100;

  return _ReportingSummary(
    estimated: estimated,
    real: real,
    consumedPercent: consumed,
    variance: variance,
    variancePercent: variancePercent,
  );
}

List<_ReportingTaskView> _buildTopOverruns({
  required List<_ReportingProject> projects,
  required String selectedProjectId,
  required DateTimeRange dateRange,
}) {
  final List<_ReportingTaskView> tasks = <_ReportingTaskView>[];
  final Iterable<_ReportingProject> selected =
      selectedProjectId == _allProjectsValue
          ? projects
          : projects
              .where((_ReportingProject item) => item.id == selectedProjectId);

  for (final _ReportingProject project in selected) {
    final Iterable<_ReportingTask> filtered = project.tasks.where(
      (_ReportingTask task) => _isInsideDateRange(task.loggedAt, dateRange),
    );
    for (final _ReportingTask task in filtered) {
      final double variance = task.realHours - task.estimatedHours;
      if (variance <= 0) {
        continue;
      }
      final double variancePercent =
          task.estimatedHours <= 0 ? 0 : (variance / task.estimatedHours) * 100;
      tasks.add(
        _ReportingTaskView(
          taskId: task.id,
          title: task.title,
          projectName: project.name,
          estimated: task.estimatedHours,
          real: task.realHours,
          variancePercent: variancePercent,
        ),
      );
    }
  }

  tasks.sort(
    (_ReportingTaskView a, _ReportingTaskView b) => b.variancePercent.compareTo(
      a.variancePercent,
    ),
  );
  if (tasks.length <= 5) {
    return tasks;
  }
  return tasks.sublist(0, 5);
}

bool _isInsideDateRange(DateTime date, DateTimeRange range) {
  if (date.isBefore(range.start)) {
    return false;
  }
  if (date.isAfter(range.end)) {
    return false;
  }
  return true;
}

String _buildCsv({
  required _ReportingSummary summary,
  required List<_ProjectAggregate> projectRows,
  required List<_ReportingTaskView> topOverruns,
  required DateTimeRange dateRange,
  required String selectedProjectLabel,
}) {
  final DateFormat formatter = DateFormat('yyyy-MM-dd');
  final StringBuffer buffer = StringBuffer()
    ..writeln('section,key,value')
    ..writeln('filters,project,${_escapeCsv(selectedProjectLabel)}')
    ..writeln('filters,start_date,${formatter.format(dateRange.start)}')
    ..writeln('filters,end_date,${formatter.format(dateRange.end)}')
    ..writeln('summary,estimated_hours,${summary.estimated.toStringAsFixed(2)}')
    ..writeln('summary,real_hours,${summary.real.toStringAsFixed(2)}')
    ..writeln(
      'summary,budget_used_pct,${summary.consumedPercent.toStringAsFixed(2)}',
    )
    ..writeln('summary,variance_hours,${summary.variance.toStringAsFixed(2)}')
    ..writeln('')
    ..writeln('project,estimated_hours,real_hours,variance_hours')
    ..writeAll(
      projectRows.map(
        (_ProjectAggregate row) => '${_escapeCsv(row.projectName)},'
            '${row.estimated.toStringAsFixed(2)},'
            '${row.real.toStringAsFixed(2)},'
            '${(row.real - row.estimated).toStringAsFixed(2)}\n',
      ),
    )
    ..writeln('')
    ..writeln('task,project,estimated_hours,real_hours,variance_pct')
    ..writeAll(
      topOverruns.map(
        (_ReportingTaskView item) => '${_escapeCsv(item.title)},'
            '${_escapeCsv(item.projectName)},'
            '${item.estimated.toStringAsFixed(2)},'
            '${item.real.toStringAsFixed(2)},'
            '${item.variancePercent.toStringAsFixed(2)}\n',
      ),
    );
  return buffer.toString();
}

String _escapeCsv(String input) {
  final String escaped = input.replaceAll('"', '""');
  return '"$escaped"';
}

class _ReportingProject {
  const _ReportingProject({
    required this.id,
    required this.name,
    required this.tasks,
  });

  final String id;
  final String name;
  final List<_ReportingTask> tasks;
}

class _ReportingTask {
  const _ReportingTask({
    required this.id,
    required this.title,
    required this.estimatedHours,
    required this.realHours,
    required this.loggedAt,
  });

  final String id;
  final String title;
  final double estimatedHours;
  final double realHours;
  final DateTime loggedAt;
}

class _ProjectAggregate {
  const _ProjectAggregate({
    required this.projectName,
    required this.estimated,
    required this.real,
  });

  final String projectName;
  final double estimated;
  final double real;
}

class _ReportingSummary {
  const _ReportingSummary({
    required this.estimated,
    required this.real,
    required this.consumedPercent,
    required this.variance,
    required this.variancePercent,
  });

  final double estimated;
  final double real;
  final double consumedPercent;
  final double variance;
  final double variancePercent;
}

class _ReportingTaskView {
  const _ReportingTaskView({
    required this.taskId,
    required this.title,
    required this.projectName,
    required this.estimated,
    required this.real,
    required this.variancePercent,
  });

  final String taskId;
  final String title;
  final String projectName;
  final double estimated;
  final double real;
  final double variancePercent;
}

final List<_ReportingProject> _seedProjects = <_ReportingProject>[
  _ReportingProject(
    id: 'pm-ai-core',
    name: 'Plataforma PM + IA',
    tasks: <_ReportingTask>[
      _ReportingTask(
        id: 'rbac-multiempresa',
        title: 'RBAC multiempresa',
        estimatedHours: 10,
        realHours: 16,
        loggedAt: DateTime(2026, 3, 11),
      ),
      _ReportingTask(
        id: 'board-responsive',
        title: 'Resumen del tablero',
        estimatedHours: 12,
        realHours: 9,
        loggedAt: DateTime(2026, 3, 12),
      ),
      _ReportingTask(
        id: 'ai-summary',
        title: 'AI summary',
        estimatedHours: 6,
        realHours: 8,
        loggedAt: DateTime(2026, 3, 14),
      ),
    ],
  ),
  _ReportingProject(
    id: 'git-bridge',
    name: 'Integracion Git enterprise',
    tasks: <_ReportingTask>[
      _ReportingTask(
        id: 'webhook-normalization',
        title: 'Webhook normalization',
        estimatedHours: 14,
        realHours: 18,
        loggedAt: DateTime(2026, 3, 10),
      ),
      _ReportingTask(
        id: 'oauth-gitlab',
        title: 'OAuth GitLab',
        estimatedHours: 9,
        realHours: 7,
        loggedAt: DateTime(2026, 3, 8),
      ),
      _ReportingTask(
        id: 'commit-linking',
        title: 'Commit linking',
        estimatedHours: 8,
        realHours: 11,
        loggedAt: DateTime(2026, 3, 16),
      ),
    ],
  ),
  _ReportingProject(
    id: 'mobile-companion',
    name: 'App movil companion',
    tasks: <_ReportingTask>[
      _ReportingTask(
        id: 'mobile-shell',
        title: 'Shell movil base',
        estimatedHours: 20,
        realHours: 15,
        loggedAt: DateTime(2026, 3, 6),
      ),
      _ReportingTask(
        id: 'quick-timer',
        title: 'Timer rapido',
        estimatedHours: 10,
        realHours: 14,
        loggedAt: DateTime(2026, 3, 13),
      ),
      _ReportingTask(
        id: 'push-sync',
        title: 'Push sync',
        estimatedHours: 7,
        realHours: 7.5,
        loggedAt: DateTime(2026, 3, 15),
      ),
    ],
  ),
];
