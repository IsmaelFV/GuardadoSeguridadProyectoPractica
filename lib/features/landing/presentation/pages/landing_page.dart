import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/data/mock_models.dart';
import '../../../../shared/providers/app_providers.dart';
import '../../../../config/router/app_routes.dart';
import '../../../../config/theme/app_theme_mode.dart';
import '../../../../config/theme/app_tokens.dart';
import '../../../../config/theme/theme_providers.dart';

class LandingPage extends ConsumerWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColorTokens colors = context.colors;
    final double width = MediaQuery.of(context).size.width;
    final bool desktop = width >= AppBreakpoints.mobile;

    return Scaffold(
      backgroundColor: colors.background,
      body: Column(
        children: <Widget>[
          _LandingHeader(desktop: desktop),
          Expanded(child: desktop ? _DesktopBody() : _MobileBody()),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------

class _LandingHeader extends ConsumerWidget {
  const _LandingHeader({required this.desktop});

  final bool desktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColorTokens colors = context.colors;
    final AppThemePreference pref = ref.watch(themePreferenceProvider);
    final bool isDark =
        pref == AppThemePreference.dark ||
        (pref == AppThemePreference.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: desktop ? AppSpacing.xl : AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: colors.panel,
        border: Border(bottom: BorderSide(color: colors.stroke)),
      ),
      child: Row(
        children: <Widget>[
          Image.asset(
            isDark
                ? 'assets/images/logo_white.png'
                : 'assets/images/logo_black.png',
            height: 44,
            width: 44,
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            'TASKFLOWIA',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: colors.textPrimary,
              letterSpacing: 1.2,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {
              final next = isDark
                  ? AppThemePreference.light
                  : AppThemePreference.dark;
              ref.read(themePreferenceProvider.notifier).update(next);
            },
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: colors.textMuted,
              size: 20,
            ),
            tooltip: isDark ? 'Modo claro' : 'Modo oscuro',
          ),
          if (desktop) ...<Widget>[
            const SizedBox(width: AppSpacing.sm),
            OutlinedButton(
              onPressed: () => context.go(AppRoutes.login),
              child: const Text('INICIAR SESIN'),
            ),
            const SizedBox(width: AppSpacing.sm),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.register),
              child: const Text('CREAR CUENTA'),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Desktop body
// ---------------------------------------------------------------------------

class _DesktopBody extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: <Widget>[
              const SizedBox(height: AppSpacing.xl),
              // Hero
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: colors.accentBackground,
                            borderRadius: AppRadius.pill,
                          ),
                          child: Text(
                            'SAAS MULTI-TENANT',
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(color: colors.textOnAccent),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Gestin de\nproyectos\ncon IA',
                          style: Theme.of(context).textTheme.displayLarge
                              ?.copyWith(
                                color: colors.textPrimary,
                                height: 1.1,
                              ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Control de tiempo, estimaciones inteligentes, facturacin e integraciones. Todo en un espacio multi-empresa.',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: colors.textMuted),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        _MetricsRow(),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xxl),
                  Image.asset(
                    Theme.of(context).brightness == Brightness.dark
                        ? 'assets/images/logo_white.png'
                        : 'assets/images/logo_black.png',
                    width: 320,
                    height: 320,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl * 1.5),
              // Roles demo
              _SectionTitle(
                label: 'DEMO POR ROL',
                title: 'Explora cada vista',
                subtitle:
                    'Accede al workspace con datos simulados para cada tipo de usuario del sistema.',
              ),
              const SizedBox(height: AppSpacing.xl),
              _RolesGrid(),
              const SizedBox(height: AppSpacing.xxl * 1.5),
              // Auth section
              _SectionTitle(
                label: 'ACCESO',
                title: 'Empieza ahora',
                subtitle:
                    'Inicia sesin o crea tu espacio de trabajo para configurar tu organizacin.',
              ),
              const SizedBox(height: AppSpacing.xl),
              _AuthButtons(),
              const SizedBox(height: AppSpacing.xxl),
              _Footer(),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Mobile body
// ---------------------------------------------------------------------------

class _MobileBody extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          const SizedBox(height: AppSpacing.lg),
          Image.asset(
            Theme.of(context).brightness == Brightness.dark
                ? 'assets/images/logo_white.png'
                : 'assets/images/logo_black.png',
            width: 180,
            height: 180,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: colors.accentBackground,
              borderRadius: AppRadius.pill,
            ),
            child: Text(
              'SAAS MULTI-TENANT',
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: colors.textOnAccent),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Gestin de proyectos con IA',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: colors.textPrimary,
              height: 1.1,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Control de tiempo, estimaciones inteligentes, facturacin e integraciones.',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: AppSpacing.xl),
          // Auth buttons mobile
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => context.go(AppRoutes.login),
              icon: const Icon(Icons.login_rounded, size: 18),
              label: const Text('INICIAR SESIN'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.go(AppRoutes.register),
              icon: const Icon(Icons.person_add_rounded, size: 18),
              label: const Text('CREAR CUENTA'),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          _MetricsRow(),
          const SizedBox(height: AppSpacing.xxl),
          Align(
            alignment: Alignment.centerLeft,
            child: _SectionTitle(
              label: 'DEMO POR ROL',
              title: 'Explora cada vista',
              subtitle: 'Accede con datos simulados para cada tipo de usuario.',
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _RolesGrid(),
          const SizedBox(height: AppSpacing.xxl),
          _Footer(),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared components
// ---------------------------------------------------------------------------

class _MetricsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xl,
      runSpacing: AppSpacing.md,
      children: const <_MetricItem>[
        _MetricItem(value: '11', label: 'MDULOS'),
        _MetricItem(value: '31', label: 'RUTAS'),
        _MetricItem(value: '4', label: 'ROLES'),
        _MetricItem(value: '∞', label: 'TENANTS'),
      ],
    );
  }
}

class _MetricItem extends StatelessWidget {
  const _MetricItem({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return SizedBox(
      width: 100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(color: colors.accent),
          ),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.label,
    required this.title,
    required this.subtitle,
  });

  final String label;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: colors.accent),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          subtitle,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: colors.textMuted),
        ),
      ],
    );
  }
}

class _RolesGrid extends StatelessWidget {
  static const List<_RoleData> _roles = <_RoleData>[
    _RoleData(
      icon: Icons.admin_panel_settings_rounded,
      title: 'Admin de empresa',
      description:
          'Gestin completa: usuarios, roles, facturacin, integraciones y configuracin del tenant.',
      demoRole: DemoRole.admin,
    ),
    _RoleData(
      icon: Icons.engineering_rounded,
      title: 'Jefe de proyecto',
      description:
          'Planificacin, hitos, asignacin de tareas, reportes y estimaciones con IA.',
      demoRole: DemoRole.pm,
    ),
    _RoleData(
      icon: Icons.person_rounded,
      title: 'Miembro',
      description:
          'Tablero de tareas, registro de tiempo, notificaciones y perfil personal.',
      demoRole: DemoRole.member,
    ),
    _RoleData(
      icon: Icons.visibility_rounded,
      title: 'Cliente (solo lectura)',
      description:
          'Vista de progreso del proyecto, hitos, entregas y comunicacin con el equipo.',
      demoRole: DemoRole.client,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final bool desktop = width >= AppBreakpoints.mobile;

    if (desktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _roles
            .map(
              (_RoleData role) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  child: _RoleCard(role: role),
                ),
              ),
            )
            .toList(),
      );
    }

    return Column(
      children: _roles
          .map(
            (_RoleData role) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _RoleCard(role: role),
            ),
          )
          .toList(),
    );
  }
}

class _RoleData {
  const _RoleData({
    required this.icon,
    required this.title,
    required this.description,
    required this.demoRole,
  });

  final IconData icon;
  final String title;
  final String description;
  final DemoRole demoRole;
}

class _RoleCard extends ConsumerStatefulWidget {
  const _RoleCard({required this.role});

  final _RoleData role;

  @override
  ConsumerState<_RoleCard> createState() => _RoleCardState();
}

class _RoleCardState extends ConsumerState<_RoleCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;
    final bool isDark = context.isDarkTheme;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () {
          ref.read(demoRoleProvider.notifier).state = widget.role.demoRole;
          context.go(AppRoutes.dashboard);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: _hovered ? colors.panelElevated : colors.panel,
            borderRadius: AppRadius.card,
            border: Border.all(color: _hovered ? colors.accent : colors.stroke),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _hovered
                      ? colors.accentBackground
                      : colors.backgroundSoft,
                  borderRadius: AppRadius.card,
                ),
                child: Icon(
                  widget.role.icon,
                  color: _hovered ? (isDark ? colors.accent : colors.textOnAccent) : colors.textMuted,
                  size: 22,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                widget.role.title.toUpperCase(),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: colors.textPrimary,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                widget.role.description,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: colors.textMuted),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      'ABRIR DEMO',
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: _hovered ? colors.accent : colors.textSoft,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: _hovered ? colors.accent : colors.textSoft,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthButtons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        ElevatedButton.icon(
          onPressed: () => context.go(AppRoutes.login),
          icon: const Icon(Icons.login_rounded, size: 18),
          label: const Text('INICIAR SESIN'),
        ),
        const SizedBox(width: AppSpacing.md),
        OutlinedButton.icon(
          onPressed: () => context.go(AppRoutes.register),
          icon: const Icon(Icons.person_add_rounded, size: 18),
          label: const Text('CREAR CUENTA'),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.stroke)),
      ),
      child: Text(
        '© ${DateTime.now().year} TaskFlowIA — Proyecto acadmico de gestin de proyectos con IA.',
        textAlign: TextAlign.center,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: colors.textSoft),
      ),
    );
  }
}
