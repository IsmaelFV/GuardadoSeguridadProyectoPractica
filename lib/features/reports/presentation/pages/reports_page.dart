import 'package:flutter/material.dart';

import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';



import '../providers/report_provider.dart';

import '../../../../config/theme/app_tokens.dart';

import '../../../../shared/utils/csv_exporter.dart';

import '../../data/repositories/report_repository.dart';

import '../../../projects/data/models/project.dart';

import '../../data/models/project_report.dart';

import '../../data/models/user_report.dart';



// ---------------------------------------------------------------------------

// Página principal de reportes

// ---------------------------------------------------------------------------



/// Pantalla de reportes de tiempo con filtros por proyecto, usuario y fechas.

class ReportsPage extends ConsumerWidget {

  const ReportsPage({super.key});



  @override

  Widget build(BuildContext context, WidgetRef ref) {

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

            'WORKSPACE / REPORTES',

            style: Theme.of(context).textTheme.labelMedium,

          ),

          const SizedBox(height: AppSpacing.lg),



          // â”€â”€ Filtros â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

          const _FiltersPanel(),

          const SizedBox(height: AppSpacing.lg),



          // â”€â”€ Reporte por proyecto â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

          const _ProjectReportSection(),

          const SizedBox(height: AppSpacing.lg),



          // â”€â”€ Reporte por usuario â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

          const _UserReportSection(),

        ],

      ),

    );

  }

}



// ---------------------------------------------------------------------------

// Panel de filtros

// ---------------------------------------------------------------------------



class _FiltersPanel extends ConsumerStatefulWidget {

  const _FiltersPanel();



  @override

  ConsumerState<_FiltersPanel> createState() => _FiltersPanelState();

}



class _FiltersPanelState extends ConsumerState<_FiltersPanel> {

  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;

    final ReportFilters filters = ref.watch(reportFiltersProvider);

    final AsyncValue<List<Project>> projectsAsync =

        ref.watch(reportProjectsProvider);

    final AsyncValue<List<ReportUser>> usersAsync =

        ref.watch(reportUsersProvider);



    return Container(

      padding: const EdgeInsets.all(AppSpacing.md),

      decoration: BoxDecoration(

        color: colors.panel,

        borderRadius: AppRadius.card,

        border: Border.all(color: colors.stroke),

      ),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: <Widget>[

          Text(

            'Filtros',

            style: Theme.of(context)

                .textTheme

                .titleSmall

                ?.copyWith(color: colors.textPrimary),

          ),

          const SizedBox(height: AppSpacing.md),

          LayoutBuilder(

            builder: (BuildContext context, BoxConstraints constraints) {

              final bool wide = constraints.maxWidth >= 700;

              final List<Widget> filterWidgets = <Widget>[

                // â”€â”€ Selector de proyecto â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

                Expanded(

                  child: projectsAsync.when(

                    loading: () => const _FilterPlaceholder(label: 'Proyecto'),

                    error: (_, __) =>

                        const _FilterPlaceholder(label: 'Error al cargar'),

                    data: (List<Project> projects) => _DropdownFilter<String>(

                      label: 'Proyecto',

                      value: filters.projectId,

                      items: projects

                          .map((Project p) => DropdownMenuItem<String>(

                                value: p.id,

                                child: Text(

                                  p.name,

                                  overflow: TextOverflow.ellipsis,

                                ),

                              ))

                          .toList(),

                      onChanged: (String? value) {

                        ref

                            .read(reportFiltersProvider.notifier)

                            .setProject(value);

                      },

                    ),

                  ),

                ),

                SizedBox(width: wide ? AppSpacing.md : 0),

                if (!wide) const SizedBox(height: AppSpacing.sm),

                // â”€â”€ Selector de usuario â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

                Expanded(

                  child: usersAsync.when(

                    loading: () => const _FilterPlaceholder(label: 'Usuario'),

                    error: (_, __) =>

                        const _FilterPlaceholder(label: 'Error al cargar'),

                    data: (List<ReportUser> users) =>

                        _DropdownFilter<String>(

                      label: 'Usuario',

                      value: filters.userId,

                      items: users

                          .map((ReportUser u) => DropdownMenuItem<String>(

                                value: u.id,

                                child: Text(

                                  u.displayName,

                                  overflow: TextOverflow.ellipsis,

                                ),

                              ))

                          .toList(),

                      onChanged: (String? value) {

                        ref

                            .read(reportFiltersProvider.notifier)

                            .setUser(value);

                      },

                    ),

                  ),

                ),

                SizedBox(width: wide ? AppSpacing.md : 0),

                if (!wide) const SizedBox(height: AppSpacing.sm),

                // â”€â”€ Selector de fechas â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

                Expanded(

                  child: _DateRangeFilter(

                    from: filters.from,

                    to: filters.to,

                    onChanged: (DateTimeRange? range) {

                      ref.read(reportFiltersProvider.notifier).setDateRange(

                            range?.start,

                            range?.end,

                          );

                    },

                  ),

                ),

              ];



              if (wide) {

                return Row(children: filterWidgets);

              }

              return Column(

                crossAxisAlignment: CrossAxisAlignment.stretch,

                children: filterWidgets

                    .where((Widget w) => w is! SizedBox || (w.key != null))

                    .map((Widget w) =>

                        w is Expanded ? SizedBox(width: double.infinity, child: w.child) : w)

                    .toList(),

              );

            },

          ),

          const SizedBox(height: AppSpacing.sm),

          Align(

            alignment: Alignment.centerRight,

            child: TextButton.icon(

              onPressed: () {

                ref.read(reportFiltersProvider.notifier).reset();

              },

              icon: const Icon(Icons.clear_all_rounded, size: 18),

              label: const Text('Limpiar filtros'),

            ),

          ),

        ],

      ),

    );

  }

}



// ---------------------------------------------------------------------------

// Widgets de filtro reutilizables

// ---------------------------------------------------------------------------



class _DropdownFilter<T> extends StatelessWidget {

  const _DropdownFilter({

    required this.label,

    required this.value,

    required this.items,

    required this.onChanged,

    super.key,

  });



  final String label;

  final T? value;

  final List<DropdownMenuItem<T>> items;

  final ValueChanged<T?> onChanged;



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;



    return DropdownButtonFormField<T>(

      value: value,

      items: items,

      onChanged: onChanged,

      decoration: InputDecoration(

        labelText: label,

        border: OutlineInputBorder(borderRadius: AppRadius.card),

        contentPadding: const EdgeInsets.symmetric(

          horizontal: AppSpacing.sm,

          vertical: AppSpacing.sm,

        ),

        isDense: true,

      ),

      isExpanded: true,

      hint: Text('Todos', style: TextStyle(color: colors.textMuted)),

    );

  }

}



class _DateRangeFilter extends StatelessWidget {

  const _DateRangeFilter({

    required this.from,

    required this.to,

    required this.onChanged,

  });



  final DateTime? from;

  final DateTime? to;

  final ValueChanged<DateTimeRange?> onChanged;



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;

    final String label = (from != null && to != null)

        ? '${_fmt(from!)} â€“ ${_fmt(to!)}'

        : 'Rango de fechas';



    return OutlinedButton.icon(

      style: OutlinedButton.styleFrom(

        foregroundColor: colors.textPrimary,

        side: BorderSide(color: colors.stroke),

        shape: RoundedRectangleBorder(borderRadius: AppRadius.card),

        padding: const EdgeInsets.symmetric(

          horizontal: AppSpacing.sm,

          vertical: AppSpacing.sm + 2,

        ),

      ),

      onPressed: () async {

        final DateTimeRange? range = await showDateRangePicker(

          context: context,

          firstDate: DateTime(2020),

          lastDate: DateTime.now(),

          initialDateRange: (from != null && to != null)

              ? DateTimeRange(start: from!, end: to!)

              : null,

        );

        onChanged(range);

      },

      icon: const Icon(Icons.date_range_rounded, size: 18),

      label: Text(label, overflow: TextOverflow.ellipsis),

    );

  }



  String _fmt(DateTime d) =>

      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

}



class _FilterPlaceholder extends StatelessWidget {

  const _FilterPlaceholder({required this.label});



  final String label;



  @override

  Widget build(BuildContext context) {

    return InputDecorator(

      decoration: InputDecoration(

        labelText: label,

        border: OutlineInputBorder(borderRadius: AppRadius.card),

        contentPadding: const EdgeInsets.symmetric(

          horizontal: AppSpacing.sm,

          vertical: AppSpacing.sm,

        ),

        isDense: true,

      ),

      child: const SizedBox(

        height: 20,

        width: 20,

        child: CircularProgressIndicator(strokeWidth: 2),

      ),

    );

  }

}



// ---------------------------------------------------------------------------

// Sección de reporte por proyecto

// ---------------------------------------------------------------------------



class _ProjectReportSection extends ConsumerWidget {

  const _ProjectReportSection();



  @override

  Widget build(BuildContext context, WidgetRef ref) {

    final AsyncValue<ProjectReport?> reportAsync =

        ref.watch(projectReportProvider);



    return reportAsync.when(

      loading: () => const _SectionLoading(title: 'Reporte por proyecto'),

      error: (Object e, _) => _SectionError(

        title: 'Reporte por proyecto',

        message: e.toString(),

      ),

      data: (ProjectReport? report) {

        if (report == null) {

          return const _SectionHint(

            title: 'Reporte por proyecto',

            hint: 'Selecciona un proyecto en los filtros para generar el reporte.',

            icon: Icons.folder_rounded,

          );

        }

        return _ProjectReportCard(report: report);

      },

    );

  }

}



class _ProjectReportCard extends StatelessWidget {

  const _ProjectReportCard({required this.report});



  final ProjectReport report;



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;



    return Container(

      decoration: BoxDecoration(

        color: colors.panel,

        borderRadius: AppRadius.card,

        border: Border.all(color: colors.stroke),

      ),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: <Widget>[

          // â”€â”€ Cabecera con botón de exportar â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

          Padding(

            padding: const EdgeInsets.fromLTRB(

              AppSpacing.md,

              AppSpacing.md,

              AppSpacing.md,

              AppSpacing.sm,

            ),

            child: Row(

              children: <Widget>[

                Icon(Icons.folder_rounded, size: 18, color: colors.accent),

                const SizedBox(width: AppSpacing.sm),

                Expanded(

                  child: Text(

                    'Proyecto: ${report.projectName}',

                    style: Theme.of(context)

                        .textTheme

                        .titleSmall

                        ?.copyWith(color: colors.textPrimary),

                  ),

                ),

                _ExportButton(

                  onPressed: () => _exportCsv(context),

                ),

              ],

            ),

          ),

          // â”€â”€ Resumen â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

          Padding(

            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),

            child: Row(

              children: <Widget>[

                _MetricChip(

                  label: 'Total',

                  value: report.formattedTotalTime,

                  color: colors.accent,

                ),

                const SizedBox(width: AppSpacing.sm),

                _MetricChip(

                  label: 'Entradas',

                  value: report.totalEntries.toString(),

                  color: colors.progress,

                ),

                const SizedBox(width: AppSpacing.sm),

                _MetricChip(

                  label: 'Tareas',

                  value: report.taskBreakdown.length.toString(),

                  color: colors.done,

                ),

              ],

            ),

          ),

          const SizedBox(height: AppSpacing.sm),

          const Divider(height: 1),

          // â”€â”€ Tabla de desglose â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

          if (report.taskBreakdown.isEmpty)

            Padding(

              padding: const EdgeInsets.all(AppSpacing.md),

              child: Text(

                'Sin entradas de tiempo para este proyecto.',

                style: Theme.of(context)

                    .textTheme

                    .bodySmall

                    ?.copyWith(color: colors.textMuted),

              ),

            )

          else

            ListView.separated(

              shrinkWrap: true,

              physics: const NeverScrollableScrollPhysics(),

              itemCount: report.taskBreakdown.length,

              separatorBuilder: (_, __) => const Divider(height: 1),

              itemBuilder: (BuildContext context, int index) {

                final TaskTimeBreakdown task = report.taskBreakdown[index];

                return _BreakdownRow(

                  title: task.taskTitle,

                  subtitle: task.taskStatus,

                  value: task.formattedTime,

                  count: task.entryCount,

                );

              },

            ),

        ],

      ),

    );

  }



  void _exportCsv(BuildContext context) {

    final String csv = CsvExporter.exportProjectReport(report);

    Clipboard.setData(ClipboardData(text: csv));

    ScaffoldMessenger.of(context).showSnackBar(

      const SnackBar(

        content: Text('CSV del reporte de proyecto copiado al portapapeles'),

        duration: Duration(seconds: 2),

      ),

    );

  }

}



// ---------------------------------------------------------------------------

// Sección de reporte por usuario

// ---------------------------------------------------------------------------



class _UserReportSection extends ConsumerWidget {

  const _UserReportSection();



  @override

  Widget build(BuildContext context, WidgetRef ref) {

    final AsyncValue<UserReport?> reportAsync =

        ref.watch(userReportProvider);



    return reportAsync.when(

      loading: () => const _SectionLoading(title: 'Reporte por usuario'),

      error: (Object e, _) => _SectionError(

        title: 'Reporte por usuario',

        message: e.toString(),

      ),

      data: (UserReport? report) {

        if (report == null) {

          return const _SectionHint(

            title: 'Reporte por usuario',

            hint: 'Selecciona un usuario en los filtros para generar el reporte.',

            icon: Icons.person_rounded,

          );

        }

        return _UserReportCard(report: report);

      },

    );

  }

}



class _UserReportCard extends StatelessWidget {

  const _UserReportCard({required this.report});



  final UserReport report;



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;



    return Container(

      decoration: BoxDecoration(

        color: colors.panel,

        borderRadius: AppRadius.card,

        border: Border.all(color: colors.stroke),

      ),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: <Widget>[

          Padding(

            padding: const EdgeInsets.fromLTRB(

              AppSpacing.md,

              AppSpacing.md,

              AppSpacing.md,

              AppSpacing.sm,

            ),

            child: Row(

              children: <Widget>[

                Icon(Icons.person_rounded, size: 18, color: colors.done),

                const SizedBox(width: AppSpacing.sm),

                Expanded(

                  child: Text(

                    'Usuario: ${report.userEmail}',

                    style: Theme.of(context)

                        .textTheme

                        .titleSmall

                        ?.copyWith(color: colors.textPrimary),

                  ),

                ),

                _ExportButton(

                  onPressed: () => _exportCsv(context),

                ),

              ],

            ),

          ),

          Padding(

            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),

            child: Row(

              children: <Widget>[

                _MetricChip(

                  label: 'Total',

                  value: report.formattedTotalTime,

                  color: colors.accent,

                ),

                const SizedBox(width: AppSpacing.sm),

                _MetricChip(

                  label: 'Entradas',

                  value: report.totalEntries.toString(),

                  color: colors.progress,

                ),

                const SizedBox(width: AppSpacing.sm),

                _MetricChip(

                  label: 'Proyectos',

                  value: report.projectBreakdown.length.toString(),

                  color: colors.strokeStrong,

                ),

              ],

            ),

          ),

          const SizedBox(height: AppSpacing.sm),

          const Divider(height: 1),

          if (report.projectBreakdown.isEmpty)

            Padding(

              padding: const EdgeInsets.all(AppSpacing.md),

              child: Text(

                'Sin entradas de tiempo para este usuario.',

                style: Theme.of(context)

                    .textTheme

                    .bodySmall

                    ?.copyWith(color: colors.textMuted),

              ),

            )

          else

            ListView.separated(

              shrinkWrap: true,

              physics: const NeverScrollableScrollPhysics(),

              itemCount: report.projectBreakdown.length,

              separatorBuilder: (_, __) => const Divider(height: 1),

              itemBuilder: (BuildContext context, int index) {

                final ProjectTimeBreakdown project =

                    report.projectBreakdown[index];

                return _BreakdownRow(

                  title: project.projectName,

                  value: project.formattedTime,

                  count: project.entryCount,

                );

              },

            ),

        ],

      ),

    );

  }



  void _exportCsv(BuildContext context) {

    final String csv = CsvExporter.exportUserReport(report);

    Clipboard.setData(ClipboardData(text: csv));

    ScaffoldMessenger.of(context).showSnackBar(

      const SnackBar(

        content: Text('CSV del reporte de usuario copiado al portapapeles'),

        duration: Duration(seconds: 2),

      ),

    );

  }

}



// ---------------------------------------------------------------------------

// Widgets compartidos de las secciones

// ---------------------------------------------------------------------------



class _ExportButton extends StatelessWidget {

  const _ExportButton({required this.onPressed});



  final VoidCallback onPressed;



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;



    return FilledButton.icon(

      style: FilledButton.styleFrom(

        backgroundColor: colors.accent,

        foregroundColor: colors.textOnAccent,

        shape: const RoundedRectangleBorder(borderRadius: AppRadius.pill),

        padding: const EdgeInsets.symmetric(

          horizontal: AppSpacing.sm,

          vertical: AppSpacing.xs,

        ),

      ),

      onPressed: onPressed,

      icon: const Icon(Icons.content_copy_rounded, size: 16),

      label: const Text('Exportar CSV'),

    );

  }

}



class _MetricChip extends StatelessWidget {

  const _MetricChip({

    required this.label,

    required this.value,

    required this.color,

  });



  final String label;

  final String value;

  final Color color;



  @override

  Widget build(BuildContext context) {

    return Container(

      padding: const EdgeInsets.symmetric(

        horizontal: AppSpacing.sm,

        vertical: 4,

      ),

      decoration: BoxDecoration(

        color: color.withOpacity(0.10),

        borderRadius: AppRadius.pill,

      ),

      child: Row(

        mainAxisSize: MainAxisSize.min,

        children: <Widget>[

          Text(

            '$label: ',

            style: Theme.of(context)

                .textTheme

                .labelSmall

                ?.copyWith(color: color),

          ),

          Text(

            value,

            style: Theme.of(context)

                .textTheme

                .labelSmall

                ?.copyWith(color: color, fontWeight: FontWeight.w700),

          ),

        ],

      ),

    );

  }

}



class _BreakdownRow extends StatelessWidget {

  const _BreakdownRow({

    required this.title,

    this.subtitle,

    required this.value,

    required this.count,

  });



  final String title;

  final String? subtitle;

  final String value;

  final int count;



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;



    return Padding(

      padding: const EdgeInsets.symmetric(

        horizontal: AppSpacing.md,

        vertical: AppSpacing.sm,

      ),

      child: Row(

        children: <Widget>[

          Expanded(

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,

              children: <Widget>[

                Text(

                  title,

                  style: Theme.of(context)

                      .textTheme

                      .bodySmall

                      ?.copyWith(color: colors.textPrimary),

                  maxLines: 1,

                  overflow: TextOverflow.ellipsis,

                ),

                if (subtitle != null)

                  Text(

                    subtitle!,

                    style: Theme.of(context)

                        .textTheme

                        .labelSmall

                        ?.copyWith(color: colors.textSoft),

                  ),

              ],

            ),

          ),

          const SizedBox(width: AppSpacing.sm),

          Text(

            value,

            style: Theme.of(context)

                .textTheme

                .bodySmall

                ?.copyWith(

                  color: colors.textPrimary,

                  fontWeight: FontWeight.w600,

                ),

          ),

          const SizedBox(width: AppSpacing.sm),

          Container(

            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),

            decoration: BoxDecoration(

              color: colors.panelElevated,

              borderRadius: AppRadius.pill,

            ),

            child: Text(

              '$count reg.',

              style: Theme.of(context)

                  .textTheme

                  .labelSmall

                  ?.copyWith(color: colors.textMuted),

            ),

          ),

        ],

      ),

    );

  }

}



class _SectionLoading extends StatelessWidget {

  const _SectionLoading({required this.title});



  final String title;



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;



    return Container(

      padding: const EdgeInsets.all(AppSpacing.md),

      decoration: BoxDecoration(

        color: colors.panel,

        borderRadius: AppRadius.card,

        border: Border.all(color: colors.stroke),

      ),

      child: Row(

        children: <Widget>[

          const SizedBox(

            width: 18,

            height: 18,

            child: CircularProgressIndicator(strokeWidth: 2),

          ),

          const SizedBox(width: AppSpacing.sm),

          Text(

            'Cargando $title…',

            style: Theme.of(context)

                .textTheme

                .bodySmall

                ?.copyWith(color: colors.textMuted),

          ),

        ],

      ),

    );

  }

}



class _SectionError extends StatelessWidget {

  const _SectionError({required this.title, required this.message});



  final String title;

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

              'Error en $title: $message',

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



class _SectionHint extends StatelessWidget {

  const _SectionHint({

    required this.title,

    required this.hint,

    required this.icon,

  });



  final String title;

  final String hint;

  final IconData icon;



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;



    return Container(

      padding: const EdgeInsets.all(AppSpacing.lg),

      decoration: BoxDecoration(

        color: colors.panel,

        borderRadius: AppRadius.card,

        border: Border.all(color: colors.stroke),

      ),

      child: Row(

        children: <Widget>[

          Icon(icon, size: 24, color: colors.textSoft),

          const SizedBox(width: AppSpacing.md),

          Expanded(

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,

              children: <Widget>[

                Text(

                  title,

                  style: Theme.of(context)

                      .textTheme

                      .titleSmall

                      ?.copyWith(color: colors.textPrimary),

                ),

                const SizedBox(height: AppSpacing.xs),

                Text(

                  hint,

                  style: Theme.of(context)

                      .textTheme

                      .bodySmall

                      ?.copyWith(color: colors.textMuted),

                ),

              ],

            ),

          ),

        ],

      ),

    );

  }

}

