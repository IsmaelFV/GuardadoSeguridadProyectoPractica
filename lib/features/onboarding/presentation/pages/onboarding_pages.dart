import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';



import '../../../../shared/data/mock_models.dart';

import '../../../../shared/data/mock_repository.dart';

import '../../../../config/router/app_routes.dart';

import '../../../../config/theme/app_tokens.dart';

import '../../../../shared/widgets/app_widgets.dart';



class OnboardingStepPage extends StatelessWidget {

  const OnboardingStepPage({required this.route, super.key});



  final String route;



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;

    final _OnboardingCopy copy = _copyForRoute(route);

    final bool desktop =

        MediaQuery.of(context).size.width >= AppBreakpoints.desktop;



    return Scaffold(

      backgroundColor: colors.background,

      body: SafeArea(

        child: Padding(

          padding: const EdgeInsets.all(AppSpacing.lg),

          child: desktop

              ? Row(

                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: <Widget>[

                    SizedBox(

                      width: 300,

                      child: _OnboardingRail(

                        step: copy.step,

                        title: copy.railTitle,

                      ),

                    ),

                    const SizedBox(width: AppSpacing.lg),

                    Expanded(child: _OnboardingBody(copy: copy)),

                  ],

                )

              : ListView(

                  children: <Widget>[

                    _OnboardingRail(

                      step: copy.step,

                      title: copy.railTitle,

                      compact: true,

                    ),

                    const SizedBox(height: AppSpacing.lg),

                    _OnboardingBody(copy: copy),

                  ],

                ),

        ),

      ),

    );

  }

}



class _OnboardingRail extends StatelessWidget {

  const _OnboardingRail({

    required this.step,

    required this.title,

    this.compact = false,

  });



  final int step;

  final String title;

  final bool compact;



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;



    return SurfaceCard(

      backgroundColor: colors.panelElevated,

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: <Widget>[

          Text(

            title.toUpperCase(),

            style: Theme.of(context).textTheme.labelMedium,

          ),

          const SizedBox(height: AppSpacing.xl),

          Text(

            'CONFIGURACIÓN DEL ESPACIO',

            style: Theme.of(context).textTheme.headlineMedium,

          ),

          const SizedBox(height: AppSpacing.sm),

          Text(

            'Configuración primero. Nada de decoración sin información.',

            style: Theme.of(context).textTheme.bodyMedium,

          ),

          const SizedBox(height: AppSpacing.xl),

          ...List<Widget>.generate(

            onboardingSteps.length,

            (int index) => Padding(

              padding: const EdgeInsets.only(bottom: AppSpacing.md),

              child: _StepRow(

                index: index,

                active: index == step,

                done: index < step,

                label: onboardingSteps[index],

              ),

            ),

          ),

          if (!compact) ...<Widget>[

            const Spacer(),

            Text('FLUJO / 01', style: Theme.of(context).textTheme.labelMedium),

          ],

        ],

      ),

    );

  }

}



class _StepRow extends StatelessWidget {

  const _StepRow({

    required this.index,

    required this.active,

    required this.done,

    required this.label,

  });



  final int index;

  final bool active;

  final bool done;

  final String label;



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;

    final Color lineColor = active || done ? colors.accent : colors.stroke;



    return Row(

      children: <Widget>[

        Container(width: 2, height: 24, color: lineColor),

        const SizedBox(width: AppSpacing.sm),

        Text(

          '${index + 1}'.padLeft(2, '0'),

          style: Theme.of(context).textTheme.labelMedium?.copyWith(

            color: active ? colors.textPrimary : colors.textSoft,

          ),

        ),

        const SizedBox(width: AppSpacing.sm),

        Expanded(

          child: Text(

            label.toUpperCase(),

            style: Theme.of(context).textTheme.labelLarge?.copyWith(

              color: active ? colors.textPrimary : colors.textMuted,

            ),

          ),

        ),

      ],

    );

  }

}



class _OnboardingBody extends StatelessWidget {

  const _OnboardingBody({required this.copy});



  final _OnboardingCopy copy;



  @override

  Widget build(BuildContext context) {

    final AppColorTokens colors = context.colors;



    return SurfaceCard(

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: <Widget>[

          Text(

            copy.kicker.toUpperCase(),

            style: Theme.of(context).textTheme.labelMedium,

          ),

          const SizedBox(height: AppSpacing.sm),

          Text(copy.title, style: Theme.of(context).textTheme.headlineMedium),

          const SizedBox(height: AppSpacing.sm),

          Text(copy.subtitle, style: Theme.of(context).textTheme.bodyMedium),

          const SizedBox(height: AppSpacing.xl),

          ...copy.sections.map(

            (_StepSection section) => Padding(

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

                    Text(

                      section.title.toUpperCase(),

                      style: Theme.of(context).textTheme.labelMedium,

                    ),

                    const SizedBox(height: AppSpacing.xs),

                    Text(

                      section.description,

                      style: Theme.of(context).textTheme.bodyMedium,

                    ),

                    const SizedBox(height: AppSpacing.sm),

                    Wrap(

                      spacing: AppSpacing.sm,

                      runSpacing: AppSpacing.sm,

                      children: section.fields

                          .map(

                            (String field) =>

                                ToneChip(label: field, tone: AppTone.slate),

                          )

                          .toList(),

                    ),

                  ],

                ),

              ),

            ),

          ),

          const SizedBox(height: AppSpacing.md),

          Wrap(

            spacing: AppSpacing.md,

            runSpacing: AppSpacing.md,

            children: <Widget>[

              ElevatedButton.icon(

                onPressed: () => context.go(copy.nextRoute),

                icon: Icon(copy.primaryIcon, size: 18),

                label: Text(copy.primaryLabel.toUpperCase()),

              ),

              if (copy.backRoute != null)

                OutlinedButton.icon(

                  onPressed: () => context.go(copy.backRoute!),

                  icon: const Icon(Icons.arrow_back_rounded, size: 18),

                  label: const Text('VOLVER'),

                ),

            ],

          ),

        ],

      ),

    );

  }

}



class _OnboardingCopy {

  const _OnboardingCopy({

    required this.step,

    required this.railTitle,

    required this.kicker,

    required this.title,

    required this.subtitle,

    required this.sections,

    required this.primaryLabel,

    required this.primaryIcon,

    required this.nextRoute,

    this.backRoute,

  });



  final int step;

  final String railTitle;

  final String kicker;

  final String title;

  final String subtitle;

  final List<_StepSection> sections;

  final String primaryLabel;

  final IconData primaryIcon;

  final String nextRoute;

  final String? backRoute;

}



class _StepSection {

  const _StepSection({

    required this.title,

    required this.description,

    required this.fields,

  });



  final String title;

  final String description;

  final List<String> fields;

}



_OnboardingCopy _copyForRoute(String route) {

  switch (route) {

    case AppRoutes.onboardingCompany:

      return const _OnboardingCopy(

        step: 0,

        railTitle: 'Configuración de empresa',

        kicker: 'Paso 01',

        title: 'Crear empresa y espacio',

        subtitle:

            'Define la identidad del espacio, administrador y valores por defecto.',

        sections: <_StepSection>[

          _StepSection(

            title: 'Empresa',

            description: 'Metadatos principales del espacio.',

            fields: <String>[

              'Nombre empresa',

              'Subdominio',

              'País',

              'Zona horaria',

            ],

          ),

          _StepSection(

            title: 'Admin inicial',

            description: 'Usuario que configurará el espacio.',

            fields: <String>['Nombre admin', 'Email', 'Rol base', 'Idioma'],

          ),

        ],

        primaryLabel: 'Continuar al plan',

        primaryIcon: Icons.arrow_forward_rounded,

        nextRoute: AppRoutes.onboardingPlan,

      );

    case AppRoutes.onboardingPlan:

      return const _OnboardingCopy(

        step: 1,

        railTitle: 'Selección de plan',

        kicker: 'Paso 02',

        title: 'Seleccionar plan y capacidades',

        subtitle:

            'Expone precios, características y lógica de suscripción futura.',

        sections: <_StepSection>[

          _StepSection(

            title: 'Plan',

            description: 'Selección visual de nivel.',

            fields: <String>['Starter', 'Growth', 'Enterprise'],

          ),

          _StepSection(

            title: 'Capacidades',

            description: 'Módulos visibles desde el primer día.',

            fields: <String>['IA', 'Git', 'Push', 'Facturación PDF'],

          ),

        ],

        primaryLabel: 'Continuar al equipo',

        primaryIcon: Icons.groups_rounded,

        nextRoute: AppRoutes.onboardingTeam,

        backRoute: AppRoutes.onboardingCompany,

      );

    case AppRoutes.onboardingTeam:

      return const _OnboardingCopy(

        step: 2,

        railTitle: 'Invitación de equipo',

        kicker: 'Paso 03',

        title: 'Invitar al equipo inicial',

        subtitle: 'Expone roles, invitaciones y primeros valores por defecto.',

        sections: <_StepSection>[

          _StepSection(

            title: 'Invitaciones',

            description: 'Correos y roles preestablecidos.',

            fields: <String>[

              'Admin empresa',

              'Project lead',

              'Miembro',

              'Cliente lectura',

            ],

          ),

          _StepSection(

            title: 'Valores por defecto',

            description: 'Primer contexto de trabajo.',

            fields: <String>[

              'Proyecto base',

              'Plantilla tareas',

              'Notificaciones',

              'Calendario',

            ],

          ),

        ],

        primaryLabel: 'Finalizar onboarding',

        primaryIcon: Icons.rocket_launch_rounded,

        nextRoute: AppRoutes.onboardingComplete,

        backRoute: AppRoutes.onboardingPlan,

      );

    case AppRoutes.onboardingComplete:

      return const _OnboardingCopy(

        step: 3,

        railTitle: 'Estado listo',

        kicker: 'Paso 04',

        title: 'Espacio listo para el panel',

        subtitle: 'Cierra el flujo de configuración y entra al centro de mando.',

        sections: <_StepSection>[

          _StepSection(

            title: 'Checklist',

            description: 'Lo que es visible y está cerrado en la interfaz.',

            fields: <String>[

              'Empresa creada',

              'Plan elegido',

              'Equipo invitado',

              'Workspace listo',

            ],

          ),

          _StepSection(

            title: 'Próxima conexión',

            description: 'Lo que se conecta en el próximo sprint técnico.',

            fields: <String>[

              'Sanctum',

              'Laravel API',

              'Persistencia',

              'Permisos reales',

            ],

          ),

        ],

        primaryLabel: 'Entrar al dashboard',

        primaryIcon: Icons.space_dashboard_outlined,

        nextRoute: AppRoutes.dashboard,

        backRoute: AppRoutes.onboardingTeam,

      );

    default:

      return const _OnboardingCopy(

        step: 0,

        railTitle: 'Configuración',

        kicker: 'Paso',

        title: 'Configuración inicial',

        subtitle: 'Flujo de configuración del espacio.',

        sections: <_StepSection>[],

        primaryLabel: 'Ir al dashboard',

        primaryIcon: Icons.space_dashboard_outlined,

        nextRoute: AppRoutes.dashboard,

      );

  }

}

