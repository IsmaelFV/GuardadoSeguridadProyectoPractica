import 'dart:async';



import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';



import '../../../auth/presentation/providers/tenant_provider.dart';

import '../providers/time_tracking_provider.dart';

import '../../../../config/theme/app_tokens.dart';

import '../../data/models/timer.dart' as app;



// ---------------------------------------------------------------------------

// Widget principal de Time Tracking

// ---------------------------------------------------------------------------



/// Widget compacto que muestra el estado del temporizador activo

/// y permite iniciar / detener el cronómetro sobre una tarea.

///

/// Se integra dentro de la página de tareas para cada tarea individual.

class TimeTrackingWidget extends ConsumerStatefulWidget {

  const TimeTrackingWidget({

    required this.taskId,

    required this.tenantId,

    super.key,

  });



  final String taskId;

  final String tenantId;



  @override

  ConsumerState<TimeTrackingWidget> createState() =>

      _TimeTrackingWidgetState();

}



class _TimeTrackingWidgetState extends ConsumerState<TimeTrackingWidget> {

  Timer? _tickTimer;



  @override

  void dispose() {

    _tickTimer?.cancel();

    super.dispose();

  }



  void _ensureTick(app.Timer? activeTimer) {

    if (activeTimer != null &&

        activeTimer.isRunning &&

        activeTimer.taskId == widget.taskId) {

      _tickTimer ??= Timer.periodic(

        const Duration(seconds: 1),

        (_) {

          if (mounted) setState(() {});

        },

      );

    } else {

      _tickTimer?.cancel();

      _tickTimer = null;

    }

  }



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;

    final AsyncValue<app.Timer?> timerAsync = ref.watch(activeTimerProvider);



    return timerAsync.when(

      loading: () => const SizedBox(

        width: 18,

        height: 18,

        child: CircularProgressIndicator(strokeWidth: 2),

      ),

      error: (Object e, _) => Tooltip(

        message: e.toString(),

        child: Icon(Icons.error_outline, size: 18, color: colors.urgent),

      ),

      data: (app.Timer? activeTimer) {

        final bool isThisTaskRunning =

            activeTimer != null && activeTimer.taskId == widget.taskId;



        _ensureTick(activeTimer);



        if (isThisTaskRunning) {

          return _RunningTimer(

            timer: activeTimer,

            onStop: () => ref

                .read(timerControllerProvider.notifier)

                .stopTimer(activeTimer.id, widget.taskId),

          );

        }



        return _StartTimerButton(

          onStart: () => ref

              .read(timerControllerProvider.notifier)

              .startTimer(

                tenantId: widget.tenantId,

                taskId: widget.taskId,

              ),

        );

      },

    );

  }

}



// ---------------------------------------------------------------------------

// Temporizador en ejecución

// ---------------------------------------------------------------------------



class _RunningTimer extends StatelessWidget {

  const _RunningTimer({required this.timer, required this.onStop});



  final app.Timer timer;

  final VoidCallback onStop;



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;



    return Container(

      padding: const EdgeInsets.symmetric(

        horizontal: AppSpacing.sm,

        vertical: 4,

      ),

      decoration: BoxDecoration(

        color: colors.progress.withOpacity(0.12),

        borderRadius: AppRadius.pill,

        border: Border.all(color: colors.progress.withOpacity(0.35)),

      ),

      child: Row(

        mainAxisSize: MainAxisSize.min,

        children: <Widget>[

          Icon(Icons.stop_circle_rounded, size: 16, color: colors.urgent),

          const SizedBox(width: 4),

          Text(

            timer.formattedElapsed,

            style: Theme.of(context)

                .textTheme

                .labelSmall

                ?.copyWith(color: colors.progress, fontWeight: FontWeight.w600),

          ),

          const SizedBox(width: 4),

          InkWell(

            onTap: onStop,

            borderRadius: AppRadius.pill,

            child: Padding(

              padding: const EdgeInsets.all(2),

              child: Icon(Icons.stop_rounded, size: 14, color: colors.urgent),

            ),

          ),

        ],

      ),

    );

  }

}



// ---------------------------------------------------------------------------

// Botón de inicio

// ---------------------------------------------------------------------------



class _StartTimerButton extends StatelessWidget {

  const _StartTimerButton({required this.onStart});



  final VoidCallback onStart;



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;



    return InkWell(

      onTap: onStart,

      borderRadius: AppRadius.pill,

      child: Tooltip(

        message: 'Iniciar temporizador',

        child: Padding(

          padding: const EdgeInsets.all(2),

          child: Icon(

            Icons.play_circle_outline_rounded,

            size: 20,

            color: colors.done,

          ),

        ),

      ),

    );

  }

}



// ---------------------------------------------------------------------------

// Diálogo para registro manual de tiempo

// ---------------------------------------------------------------------------



/// Diálogo modal para registrar tiempo manualmente en una tarea.

class ManualTimeEntryDialog extends ConsumerStatefulWidget {

  const ManualTimeEntryDialog({

    required this.taskId,

    required this.taskTitle,

    super.key,

  });



  final String taskId;

  final String taskTitle;



  @override

  ConsumerState<ManualTimeEntryDialog> createState() =>

      _ManualTimeEntryDialogState();

}



class _ManualTimeEntryDialogState

    extends ConsumerState<ManualTimeEntryDialog> {

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _hoursCtrl = TextEditingController(text: '0');

  final TextEditingController _minutesCtrl = TextEditingController(text: '30');

  final TextEditingController _noteCtrl = TextEditingController();

  bool _submitting = false;

  String? _error;



  @override

  void dispose() {

    _hoursCtrl.dispose();

    _minutesCtrl.dispose();

    _noteCtrl.dispose();

    super.dispose();

  }



  Future<void> _submit() async {

    if (!_formKey.currentState!.validate()) return;



    final int hours = int.tryParse(_hoursCtrl.text.trim()) ?? 0;

    final int mins = int.tryParse(_minutesCtrl.text.trim()) ?? 0;

    final int totalMinutes = hours * 60 + mins;



    if (totalMinutes <= 0) {

      setState(() => _error = 'El tiempo debe ser mayor a 0.');

      return;

    }



    setState(() {

      _submitting = true;

      _error = null;

    });



    final String? tenantId = ref.read(currentTenantProvider)?.id;

    if (tenantId == null) {

      setState(() {

        _submitting = false;

        _error = 'No hay workspace activo.';

      });

      return;

    }



    try {

      await ref.read(timerControllerProvider.notifier).createManualEntry(

            tenantId: tenantId,

            taskId: widget.taskId,

            minutes: totalMinutes,

            note: _noteCtrl.text.trim().isEmpty

                ? null

                : _noteCtrl.text.trim(),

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



    ref.listen<AsyncValue<void>>(timerControllerProvider,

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

        'Registrar tiempo',

        style: Theme.of(context)

            .textTheme

            .titleMedium

            ?.copyWith(color: colors.textPrimary),

      ),

      content: SizedBox(

        width: 380,

        child: Form(

          key: _formKey,

          child: Column(

            mainAxisSize: MainAxisSize.min,

            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: <Widget>[

              Text(

                widget.taskTitle,

                style: Theme.of(context)

                    .textTheme

                    .bodySmall

                    ?.copyWith(color: colors.textMuted),

                maxLines: 1,

                overflow: TextOverflow.ellipsis,

              ),

              const SizedBox(height: AppSpacing.md),

              // â”€â”€ Horas y minutos â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

              Row(

                children: <Widget>[

                  Expanded(

                    child: TextFormField(

                      controller: _hoursCtrl,

                      keyboardType: TextInputType.number,

                      decoration: const InputDecoration(

                        labelText: 'Horas',

                        hintText: '0',

                      ),

                      validator: (String? v) {

                        if (v != null &&

                            v.isNotEmpty &&

                            int.tryParse(v) == null) {

                          return 'NÃºmero inválido';

                        }

                        return null;

                      },

                    ),

                  ),

                  const SizedBox(width: AppSpacing.sm),

                  Expanded(

                    child: TextFormField(

                      controller: _minutesCtrl,

                      keyboardType: TextInputType.number,

                      decoration: const InputDecoration(

                        labelText: 'Minutos',

                        hintText: '30',

                      ),

                      validator: (String? v) {

                        if (v != null &&

                            v.isNotEmpty &&

                            int.tryParse(v) == null) {

                          return 'NÃºmero inválido';

                        }

                        return null;

                      },

                    ),

                  ),

                ],

              ),

              const SizedBox(height: AppSpacing.md),

              // â”€â”€ Nota â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

              TextFormField(

                controller: _noteCtrl,

                textCapitalization: TextCapitalization.sentences,

                maxLines: 2,

                decoration: const InputDecoration(

                  labelText: 'Nota (opcional)',

                  hintText: 'Qué hiciste durante este tiempo…',

                  alignLabelWithHint: true,

                ),

              ),

              // â”€â”€ Error inline â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

              if (_error != null) ...<Widget>[

                const SizedBox(height: AppSpacing.sm),

                Container(

                  padding: const EdgeInsets.all(AppSpacing.sm),

                  decoration: BoxDecoration(

                    color: colors.urgent.withOpacity(0.08),

                    borderRadius: AppRadius.pill,

                    border:

                        Border.all(color: colors.urgent.withOpacity(0.3)),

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

          child:

              Text('Cancelar', style: TextStyle(color: colors.textMuted)),

        ),

        FilledButton(

          style: FilledButton.styleFrom(

            backgroundColor: colors.accent,

            foregroundColor: colors.textOnAccent,

            shape:

                const RoundedRectangleBorder(borderRadius: AppRadius.pill),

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

              : const Text('Registrar'),

        ),

      ],

    );

  }

}

