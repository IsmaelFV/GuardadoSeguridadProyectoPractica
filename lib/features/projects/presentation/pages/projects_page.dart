import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';



import '../providers/project_provider.dart';

import '../../../../config/router/app_routes.dart';

import '../../../../config/theme/app_tokens.dart';

import '../../data/models/project.dart';



// ---------------------------------------------------------------------------

// Página principal

// ---------------------------------------------------------------------------



/// Pantalla que lista los proyectos del tenant activo y permite crear nuevos.

class ProjectsPage extends ConsumerWidget {

  const ProjectsPage({super.key});



  @override

  Widget build(BuildContext context, WidgetRef ref) {

    final AsyncValue<List<Project>> projectsAsync =

        ref.watch(projectsProvider);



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

          Row(

            children: <Widget>[

              Expanded(

                child: Text(

                  'WORKSPACE / PROYECTOS',

                  style: Theme.of(context).textTheme.labelMedium,

                ),

              ),

              _CreateProjectButton(),

            ],

          ),

          const SizedBox(height: AppSpacing.lg),

          // â”€â”€ Contenido â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

          projectsAsync.when(

            loading: () => const Padding(

              padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),

              child: Center(child: CircularProgressIndicator()),

            ),

            error: (Object e, _) => _ErrorCard(message: e.toString()),

            data: (List<Project> projects) => projects.isEmpty

                ? const _EmptyState()

                : _ProjectGrid(projects: projects),

          ),

        ],

      ),

    );

  }

}



// ---------------------------------------------------------------------------

// Botón de creación

// ---------------------------------------------------------------------------



class _CreateProjectButton extends ConsumerWidget {

  @override

  Widget build(BuildContext context, WidgetRef ref) {

    final AppColorTokens colors = context.colors;



    return FilledButton.icon(

      style: FilledButton.styleFrom(

        backgroundColor: colors.accent,

        foregroundColor: colors.textOnAccent,

        shape: const RoundedRectangleBorder(borderRadius: AppRadius.pill),

        padding: const EdgeInsets.symmetric(

          horizontal: AppSpacing.md,

          vertical: AppSpacing.sm,

        ),

      ),

      onPressed: () => _showCreateDialog(context, ref),

      icon: const Icon(Icons.add_rounded, size: 18),

      label: const Text('Nuevo proyecto'),

    );

  }



  void _showCreateDialog(BuildContext context, WidgetRef ref) {

    showDialog<void>(

      context: context,

      builder: (_) => const _CreateProjectDialog(),

    );

  }

}



// ---------------------------------------------------------------------------

// Estado vacío

// ---------------------------------------------------------------------------



class _EmptyState extends ConsumerWidget {

  const _EmptyState();



  @override

  Widget build(BuildContext context, WidgetRef ref) {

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

            Icons.folder_open_rounded,

            size: 48,

            color: colors.textSoft,

          ),

          const SizedBox(height: AppSpacing.md),

          Text(

            'No hay proyectos todavía',

            style: Theme.of(context)

                .textTheme

                .titleMedium

                ?.copyWith(color: colors.textPrimary),

          ),

          const SizedBox(height: AppSpacing.sm),

          Text(

            'Crea tu primer proyecto para empezar a gestionar tareas\ny realizar seguimiento del tiempo.',

            textAlign: TextAlign.center,

            style: Theme.of(context)

                .textTheme

                .bodyMedium

                ?.copyWith(color: colors.textMuted),

          ),

          const SizedBox(height: AppSpacing.lg),

          FilledButton.icon(

            style: FilledButton.styleFrom(

              backgroundColor: colors.accent,

              foregroundColor: colors.textOnAccent,

              shape: const RoundedRectangleBorder(

                  borderRadius: AppRadius.pill),

            ),

            onPressed: () => _showCreateDialog(context, ref),

            icon: const Icon(Icons.add_rounded, size: 18),

            label: const Text('Crear primer proyecto'),

          ),

        ],

      ),

    );

  }



  void _showCreateDialog(BuildContext context, WidgetRef ref) {

    showDialog<void>(

      context: context,

      builder: (_) => const _CreateProjectDialog(),

    );

  }

}



// ---------------------------------------------------------------------------

// Grid de proyectos

// ---------------------------------------------------------------------------



class _ProjectGrid extends StatelessWidget {

  const _ProjectGrid({required this.projects});



  final List<Project> projects;



  @override

  Widget build(BuildContext context) {

    return LayoutBuilder(

      builder: (BuildContext context, BoxConstraints constraints) {

        final int columns = constraints.maxWidth >= 960

            ? 3

            : constraints.maxWidth >= 600

                ? 2

                : 1;



        return GridView.builder(

          shrinkWrap: true,

          physics: const NeverScrollableScrollPhysics(),

          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(

            crossAxisCount: columns,

            crossAxisSpacing: AppSpacing.md,

            mainAxisSpacing: AppSpacing.md,

            childAspectRatio: 2.4,

          ),

          itemCount: projects.length,

          itemBuilder: (BuildContext context, int index) =>

              _ProjectCard(project: projects[index]),

        );

      },

    );

  }

}



// ---------------------------------------------------------------------------

// Tarjeta de proyecto

// ---------------------------------------------------------------------------



class _ProjectCard extends ConsumerWidget {

  const _ProjectCard({required this.project});



  final Project project;



  @override

  Widget build(BuildContext context, WidgetRef ref) {

    final AppColorTokens colors = context.colors;

    final Color statusColor = _statusColor(colors, project.status);

    final String statusLabel = _statusLabel(project.status);



    return Container(

      decoration: BoxDecoration(

        color: colors.panel,

        borderRadius: AppRadius.card,

        border: Border.all(color: colors.stroke),

      ),

      child: InkWell(

        borderRadius: AppRadius.card,

        onTap: () => context.push(

          AppRoutes.projectTasks(project.id),

          extra: project.name,

        ),

        child: Padding(

          padding: const EdgeInsets.all(AppSpacing.md),

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: <Widget>[

          // â”€â”€ Nombre + badge de estado â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

          Row(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: <Widget>[

              Expanded(

                child: Text(

                  project.name,

                  style: Theme.of(context)

                      .textTheme

                      .titleSmall

                      ?.copyWith(color: colors.textPrimary),

                  maxLines: 1,

                  overflow: TextOverflow.ellipsis,

                ),

              ),

              const SizedBox(width: AppSpacing.sm),

              _StatusBadge(label: statusLabel, color: statusColor),

            ],

          ),

          const SizedBox(height: AppSpacing.xs),

          // â”€â”€ Descripción â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

          if (project.description != null &&

              project.description!.isNotEmpty) ...<Widget>[

            Text(

              project.description!,

              style: Theme.of(context)

                  .textTheme

                  .bodySmall

                  ?.copyWith(color: colors.textMuted),

              maxLines: 2,

              overflow: TextOverflow.ellipsis,

            ),

            const SizedBox(height: AppSpacing.xs),

          ],

          const Spacer(),

          // â”€â”€ Fecha de creación â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

          Text(

            _formatDate(project.createdAt),

            style: Theme.of(context)

                .textTheme

                .labelSmall

                ?.copyWith(color: colors.textSoft),

          ),

            ],

          ),

        ),

      ),

    );

  }



  Color _statusColor(AppColorTokens colors, String status) {

    switch (status) {

      case 'active':

        return colors.accent;

      case 'completed':

        return colors.done;

      case 'paused':

        return colors.progress;

      case 'archived':

      default:

        return colors.textMuted;

    }

  }



  String _statusLabel(String status) {

    switch (status) {

      case 'active':

        return 'Activo';

      case 'completed':

        return 'Completado';

      case 'paused':

        return 'Pausado';

      case 'archived':

        return 'Archivado';

      default:

        return status;

    }

  }



  String _formatDate(DateTime date) {

    return '${date.day.toString().padLeft(2, '0')}/'

        '${date.month.toString().padLeft(2, '0')}/'

        '${date.year}';

  }

}



// ---------------------------------------------------------------------------

// Badge de estado

// ---------------------------------------------------------------------------



class _StatusBadge extends StatelessWidget {

  const _StatusBadge({required this.label, required this.color});



  final String label;

  final Color color;



  @override

  Widget build(BuildContext context) {

    return Container(

      padding: const EdgeInsets.symmetric(

        horizontal: AppSpacing.sm,

        vertical: 3,

      ),

      decoration: BoxDecoration(

        color: color.withOpacity(0.12),

        borderRadius: AppRadius.pill,

        border: Border.all(color: color.withOpacity(0.4)),

      ),

      child: Text(

        label,

        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),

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

              'No se pudieron cargar los proyectos: $message',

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



// ---------------------------------------------------------------------------

// Diálogo de creación

// ---------------------------------------------------------------------------



/// Diálogo modal para crear un nuevo proyecto.

///

/// Presenta campos de nombre (requerido) y descripción (opcional).

/// Llama a [ProjectController.createProject] al confirmar.

class _CreateProjectDialog extends ConsumerStatefulWidget {

  const _CreateProjectDialog();



  @override

  ConsumerState<_CreateProjectDialog> createState() =>

      _CreateProjectDialogState();

}



class _CreateProjectDialogState extends ConsumerState<_CreateProjectDialog> {

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();

  final TextEditingController _descController = TextEditingController();

  bool _submitting = false;

  String? _error;



  @override

  void dispose() {

    _nameController.dispose();

    _descController.dispose();

    super.dispose();

  }



  Future<void> _submit() async {

    if (!_formKey.currentState!.validate()) return;



    setState(() {

      _submitting = true;

      _error = null;

    });



    try {

      await ref.read(projectControllerProvider.notifier).createProject(

            name: _nameController.text.trim(),

            description: _descController.text.trim().isEmpty

                ? null

                : _descController.text.trim(),

          );

      if (mounted) Navigator.of(context).pop();

    } catch (e) {

      if (mounted) {

        setState(() {

          _submitting = false;

          _error = e.toString();

        });

      }

    }

  }



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;



    // Observa el estado de la mutación para sincronizar el spinner

    ref.listen<AsyncValue<void>>(projectControllerProvider,

        (_, AsyncValue<void> next) {

      if (next is AsyncError && mounted) {

        setState(() {

          _submitting = false;

          _error = next.error.toString();

        });

      }

    });



    return AlertDialog(

      backgroundColor: colors.panel,

      shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),

      title: Text(

        'Nuevo proyecto',

        style: Theme.of(context)

            .textTheme

            .titleMedium

            ?.copyWith(color: colors.textPrimary),

      ),

      content: SizedBox(

        width: 420,

        child: Form(

          key: _formKey,

          child: Column(

            mainAxisSize: MainAxisSize.min,

            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: <Widget>[

              // â”€â”€ Nombre â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

              TextFormField(

                controller: _nameController,

                autofocus: true,

                textCapitalization: TextCapitalization.sentences,

                decoration: const InputDecoration(

                  labelText: 'Nombre del proyecto *',

                  hintText: 'Ej. Rediseño web corporativo',

                ),

                validator: (String? value) {

                  if (value == null || value.trim().isEmpty) {

                    return 'El nombre es obligatorio.';

                  }

                  if (value.trim().length < 3) {

                    return 'Mínimo 3 caracteres.';

                  }

                  return null;

                },

              ),

              const SizedBox(height: AppSpacing.md),

              // â”€â”€ Descripción â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

              TextFormField(

                controller: _descController,

                textCapitalization: TextCapitalization.sentences,

                maxLines: 3,

                decoration: const InputDecoration(

                  labelText: 'Descripción (opcional)',

                  hintText: 'Breve descripción del alcance del proyecto…',

                  alignLabelWithHint: true,

                ),

              ),

              // â”€â”€ Error inline â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

              if (_error != null) ...<Widget>[

                const SizedBox(height: AppSpacing.sm),

                Container(

                  padding: const EdgeInsets.all(AppSpacing.sm),

                  decoration: BoxDecoration(

                    color: colors.urgent.withOpacity(0.08),

                    borderRadius: AppRadius.pill,

                    border: Border.all(color: colors.urgent.withOpacity(0.3)),

                  ),

                  child: Text(

                    _error!,

                    style: Theme.of(context)

                        .textTheme

                        .bodySmall

                        ?.copyWith(color: colors.urgent),

                  ),

                ),

              ],

            ],

          ),

        ),

      ),

      actions: <Widget>[

        TextButton(

          onPressed: _submitting ? null : () => Navigator.of(context).pop(),

          child: Text(

            'Cancelar',

            style: TextStyle(color: colors.textMuted),

          ),

        ),

        FilledButton(

          style: FilledButton.styleFrom(

            backgroundColor: colors.accent,

            foregroundColor: colors.textOnAccent,

            shape: const RoundedRectangleBorder(borderRadius: AppRadius.pill),

          ),

          onPressed: _submitting ? null : _submit,

          child: _submitting

              ? SizedBox(

                  width: 16,

                  height: 16,

                  child: CircularProgressIndicator(

                    strokeWidth: 2,

                    color: colors.textOnAccent,

                  ),

                )

              : const Text('Crear proyecto'),

        ),

      ],

    );

  }

}

