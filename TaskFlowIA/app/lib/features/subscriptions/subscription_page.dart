import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/ui/app_widgets.dart';
import '../auth/data/models/tenant.dart';
import '../auth/presentation/providers/tenant_provider.dart';

class SubscriptionPage extends ConsumerWidget {
  const SubscriptionPage({super.key});

  static const List<_PlanInfo> _plans = <_PlanInfo>[
    _PlanInfo(
      key: 'free',
      name: 'Gratuito (Free)',
      price: '0 €/mes',
      features: <String>[
        'Hasta 5 miembros',
        '3 proyectos activos',
        'Tareas ilimitadas',
        'Dashboard básico',
        'Soporte comunitario',
      ],
    ),
    _PlanInfo(
      key: 'pro',
      name: 'Profesional (Pro)',
      price: '24 €/mes',
      features: <String>[
        'Miembros ilimitados',
        'Proyectos ilimitados',
        'Reportes avanzados',
        'Flujos de aprobación',
        'Exportaciones con marca',
        'Integraciones premium',
        'Soporte prioritario',
      ],
    ),
    _PlanInfo(
      key: 'enterprise',
      name: 'Empresarial (Enterprise)',
      price: '89 €/mes',
      features: <String>[
        'Todo lo de Pro',
        'SSO / SAML',
        'Auditoría avanzada',
        'SLA garantizado',
        'Gestor de cuenta dedicado',
        'API personalizada',
        'Facturación centralizada',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TenantState tenantState = ref.watch(tenantProvider);
    final Tenant? tenant = tenantState.currentTenant;
    final String currentPlan = tenant?.plan ?? 'free';
    final bool isLoading = tenantState.isLoading;
    final AppColorTokens colors = context.colors;
    final double width = MediaQuery.of(context).size.width;
    final bool desktop = isDesktopWidth(width);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'WORKSPACE / SUSCRIPCIONES',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Niveles de Suscripción',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Gestiona el plan de tu empresa. El plan actual determina los límites y funcionalidades disponibles.',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (tenantState.error != null) ...<Widget>[
            SurfaceCard(
              child: Row(
                children: <Widget>[
                  Icon(Icons.error_outline_rounded,
                      color: colors.urgent, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      tenantState.error!,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: colors.urgent),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          if (desktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _plans
                  .map(
                    (_PlanInfo plan) => Expanded(
                      child: Padding(
                        padding:
                            const EdgeInsets.only(right: AppSpacing.md),
                        child: _PlanCard(
                          plan: plan,
                          isCurrent: currentPlan == plan.key,
                          isLoading: isLoading,
                          onSelect: () => _changePlan(
                            context,
                            ref,
                            plan.key,
                            currentPlan,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            )
          else
            ...(_plans.map(
              (_PlanInfo plan) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: _PlanCard(
                  plan: plan,
                  isCurrent: currentPlan == plan.key,
                  isLoading: isLoading,
                  onSelect: () => _changePlan(
                    context,
                    ref,
                    plan.key,
                    currentPlan,
                  ),
                ),
              ),
            )),
        ],
      ),
    );
  }

  void _changePlan(
    BuildContext context,
    WidgetRef ref,
    String newPlan,
    String currentPlan,
  ) {
    if (newPlan == currentPlan) return;

    final String planLabel = _plans
        .firstWhere((_PlanInfo p) => p.key == newPlan)
        .name;

    showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) {
        final AppColorTokens colors = ctx.colors;
        return AlertDialog(
          backgroundColor: colors.panel,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.card,
            side: BorderSide(color: colors.stroke),
          ),
          title: Text(
            'CAMBIAR PLAN',
            style: Theme.of(ctx)
                .textTheme
                .titleSmall
                ?.copyWith(letterSpacing: 1.1),
          ),
          content: Text(
            '¿Quieres cambiar al plan $planLabel?',
            style: Theme.of(ctx)
                .textTheme
                .bodyMedium
                ?.copyWith(color: colors.textMuted),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(
                'CANCELAR',
                style: TextStyle(color: colors.textMuted),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.accent,
                foregroundColor: colors.textOnAccent,
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('CONFIRMAR'),
            ),
          ],
        );
      },
    ).then((bool? confirmed) {
      if (confirmed == true) {
        ref.read(tenantProvider.notifier).updatePlan(newPlan).then((_) {
          if (context.mounted) {
            showFeatureSnackBar(
              context,
              'Plan actualizado a $planLabel',
            );
          }
        });
      }
    });
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.isCurrent,
    required this.isLoading,
    required this.onSelect,
  });

  final _PlanInfo plan;
  final bool isCurrent;
  final bool isLoading;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.panel,
        borderRadius: AppRadius.card,
        border: Border.all(
          color: isCurrent ? colors.accent : colors.stroke,
          width: isCurrent ? 2 : 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.card,
        child: Stack(
          children: <Widget>[
            if (isCurrent)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 3,
                child: ColoredBox(color: colors.accent),
              ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (isCurrent)
                    Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.accent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'PLAN ACTUAL',
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(
                              color: colors.textOnAccent,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.0,
                            ),
                      ),
                    ),
                  Text(
                    plan.name.toUpperCase(),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: colors.textPrimary,
                          letterSpacing: 0.8,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    plan.price,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Divider(color: colors.stroke, height: 1),
                  const SizedBox(height: AppSpacing.md),
                  ...plan.features.map(
                    (String feature) => Padding(
                      padding:
                          const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: isCurrent
                                ? colors.done
                                : colors.textMuted,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              feature,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: colors.textMuted),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: isCurrent
                        ? OutlinedButton(
                            onPressed: null,
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: colors.stroke),
                            ),
                            child: Text(
                              'PLAN ACTUAL',
                              style: TextStyle(
                                color: colors.textMuted,
                                letterSpacing: 1.0,
                              ),
                            ),
                          )
                        : ElevatedButton(
                            onPressed: isLoading ? null : onSelect,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colors.accent,
                              foregroundColor: colors.textOnAccent,
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    height: 16,
                                    width: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    'CAMBIAR PLAN',
                                    style: const TextStyle(
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanInfo {
  const _PlanInfo({
    required this.key,
    required this.name,
    required this.price,
    required this.features,
  });

  final String key;
  final String name;
  final String price;
  final List<String> features;
}
