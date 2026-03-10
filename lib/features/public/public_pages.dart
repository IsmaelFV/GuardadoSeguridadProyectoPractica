import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/data/mock_models.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_tokens.dart';
import '../../app/ui/app_widgets.dart';

enum AuthMode { login, register, forgot, invitation }

class PublicAuthPage extends StatelessWidget {
  const PublicAuthPage({required this.mode, this.token, super.key});

  final AuthMode mode;
  final String? token;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;
    final double width = MediaQuery.of(context).size.width;
    final bool splitLayout = width >= AppBreakpoints.desktop;
    final _AuthCopy copy = _copyForMode(mode, token);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: splitLayout
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(child: _AuthInfo(copy: copy)),
                    const SizedBox(width: AppSpacing.lg),
                    SizedBox(width: 520, child: _AuthForm(copy: copy)),
                  ],
                )
              : ListView(
                  children: <Widget>[
                    _AuthInfo(copy: copy, compact: true),
                    const SizedBox(height: AppSpacing.lg),
                    _AuthForm(copy: copy),
                  ],
                ),
        ),
      ),
    );
  }
}

class _AuthInfo extends StatelessWidget {
  const _AuthInfo({required this.copy, this.compact = false});

  final _AuthCopy copy;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return SurfaceCard(
      backgroundColor: colors.panelElevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const ToneChip(label: 'ACCESS / TASKFLOWIA', tone: AppTone.slate),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'TASKFLOWIA',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Multi tenant project control with time tracking, AI and integrations.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: const <Widget>[
              _InfoMetric(number: '11', label: 'MODULOS'),
              _InfoMetric(number: '31', label: 'RUTAS'),
              _InfoMetric(number: '01', label: 'ACCENT'),
            ],
          ),
          if (!compact) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            Text(
              copy.sideNote.toUpperCase(),
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoMetric extends StatelessWidget {
  const _InfoMetric({required this.number, required this.label});

  final String number;
  final String label;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens colors = context.colors;

    return SizedBox(
      width: 120,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            number,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(color: colors.accent),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _AuthForm extends StatelessWidget {
  const _AuthForm({required this.copy});

  final _AuthCopy copy;

  @override
  Widget build(BuildContext context) {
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
          ...copy.fields.map(
            (String label) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: TextField(
                obscureText: label.toLowerCase().contains('contrasena'),
                decoration: InputDecoration(labelText: label),
              ),
            ),
          ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: copy.chips
                .map(
                  (String chip) => ToneChip(label: chip, tone: AppTone.slate),
                )
                .toList(),
          ),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton.icon(
            onPressed: () => context.go(copy.primaryRoute),
            icon: Icon(copy.primaryIcon, size: 18),
            label: Text(copy.primaryLabel.toUpperCase()),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: copy.secondaryRoute == null
                ? () => showFeatureSnackBar(
                    context,
                    'Flujo visible. Integracion real pendiente.',
                  )
                : () => context.go(copy.secondaryRoute!),
            icon: Icon(copy.secondaryIcon, size: 18),
            label: Text(copy.secondaryLabel.toUpperCase()),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: copy.tertiaryRoute == null
                ? () => showFeatureSnackBar(
                    context,
                    'La accion existe en UI pero aun no tiene logica real.',
                  )
                : () => context.go(copy.tertiaryRoute!),
            child: Text(copy.tertiaryLabel.toUpperCase()),
          ),
        ],
      ),
    );
  }
}

class _AuthCopy {
  const _AuthCopy({
    required this.kicker,
    required this.title,
    required this.subtitle,
    required this.sideNote,
    required this.fields,
    required this.chips,
    required this.primaryLabel,
    required this.primaryRoute,
    required this.primaryIcon,
    required this.secondaryLabel,
    required this.secondaryIcon,
    this.secondaryRoute,
    required this.tertiaryLabel,
    this.tertiaryRoute,
  });

  final String kicker;
  final String title;
  final String subtitle;
  final String sideNote;
  final List<String> fields;
  final List<String> chips;
  final String primaryLabel;
  final String primaryRoute;
  final IconData primaryIcon;
  final String secondaryLabel;
  final IconData secondaryIcon;
  final String? secondaryRoute;
  final String tertiaryLabel;
  final String? tertiaryRoute;
}

_AuthCopy _copyForMode(AuthMode mode, String? token) {
  switch (mode) {
    case AuthMode.login:
      return const _AuthCopy(
        kicker: 'Login',
        title: 'Access workspace',
        subtitle: 'Enter the tenant and continue through the onboarding flow.',
        sideNote: 'No marketing noise. Just access, role and routing.',
        fields: <String>['Email profesional', 'Contrasena'],
        chips: <String>['SPA', 'SANCTUM', 'TENANT'],
        primaryLabel: 'Entrar al onboarding',
        primaryRoute: AppRoutes.onboardingCompany,
        primaryIcon: Icons.login_rounded,
        secondaryLabel: 'Crear cuenta',
        secondaryRoute: AppRoutes.register,
        secondaryIcon: Icons.arrow_forward_rounded,
        tertiaryLabel: 'Recuperar acceso',
        tertiaryRoute: AppRoutes.forgotPassword,
      );
    case AuthMode.register:
      return const _AuthCopy(
        kicker: 'Register',
        title: 'Create tenant',
        subtitle: 'Bootstrap the company, admin user and workspace defaults.',
        sideNote: 'The shell already exists. This step only claims it.',
        fields: <String>[
          'Nombre completo',
          'Email profesional',
          'Contrasena',
          'Nombre de empresa',
        ],
        chips: <String>['RBAC', 'INVITES', 'PLAN'],
        primaryLabel: 'Continuar al onboarding',
        primaryRoute: AppRoutes.onboardingCompany,
        primaryIcon: Icons.arrow_forward_rounded,
        secondaryLabel: 'Ya tengo cuenta',
        secondaryRoute: AppRoutes.login,
        secondaryIcon: Icons.arrow_back_rounded,
        tertiaryLabel: 'Abrir demo',
        tertiaryRoute: AppRoutes.dashboard,
      );
    case AuthMode.forgot:
      return const _AuthCopy(
        kicker: 'Reset',
        title: 'Recover access',
        subtitle:
            'Visible recovery path prepared for real email delivery later.',
        sideNote:
            'Security is represented in UI before being wired in backend.',
        fields: <String>['Email profesional'],
        chips: <String>['RESET', 'MAIL', 'SECURITY'],
        primaryLabel: 'Enviar enlace mock',
        primaryRoute: AppRoutes.login,
        primaryIcon: Icons.mark_email_read_rounded,
        secondaryLabel: 'Volver al login',
        secondaryRoute: AppRoutes.login,
        secondaryIcon: Icons.arrow_back_rounded,
        tertiaryLabel: 'Abrir invitacion demo',
        tertiaryRoute: '${AppRoutes.invitation}/sample-tenant-token',
      );
    case AuthMode.invitation:
      return _AuthCopy(
        kicker: 'Invite',
        title: 'Accept invitation',
        subtitle:
            'Join tenant ${token ?? 'demo'} and enter the workspace shell.',
        sideNote:
            'Role and access exist visually even before policies are wired.',
        fields: const <String>['Nombre', 'Contrasena'],
        chips: const <String>['INVITE', 'PROJECT', 'CLIENT'],
        primaryLabel: 'Aceptar invitacion',
        primaryRoute: AppRoutes.dashboard,
        primaryIcon: Icons.handshake_rounded,
        secondaryLabel: 'Volver al login',
        secondaryRoute: AppRoutes.login,
        secondaryIcon: Icons.arrow_back_rounded,
        tertiaryLabel: 'Recuperar acceso',
        tertiaryRoute: AppRoutes.forgotPassword,
      );
  }
}
