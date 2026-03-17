import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/data/mock_models.dart';
import '../../config/router/app_routes.dart';
import '../../config/theme/app_tokens.dart';
import '../../shared/widgets/app_widgets.dart';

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
              const ToneChip(label: 'ACCESO / TASKFLOWIA', tone: AppTone.slate),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'TASKFLOWIA',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Control de proyectos multi-tenant con seguimiento de tiempo, IA e integraciones.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: const <Widget>[
              _InfoMetric(number: '11', label: 'MDULOS'),
              _InfoMetric(number: '31', label: 'RUTAS'),
              _InfoMetric(number: '01', label: 'ACENTO'),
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

class _AuthForm extends StatefulWidget {
  const _AuthForm({required this.copy});

  final _AuthCopy copy;

  @override
  State<_AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<_AuthForm> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            widget.copy.kicker.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            widget.copy.title,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            widget.copy.subtitle,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xl),
          ...widget.copy.fields.map((String label) {
            final bool isPassword = label.toLowerCase().contains('contrasea');
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: TextField(
                obscureText: isPassword ? _obscureText : false,
                decoration: InputDecoration(
                  labelText: label,
                  suffixIcon: isPassword
                      ? IconButton(
                          icon: Icon(
                            _obscureText
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscureText = !_obscureText;
                            });
                          },
                        )
                      : null,
                ),
              ),
            );
          }),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: widget.copy.chips
                .map(
                  (String chip) => ToneChip(label: chip, tone: AppTone.slate),
                )
                .toList(),
          ),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton.icon(
            onPressed: () => context.go(widget.copy.primaryRoute),
            icon: Icon(widget.copy.primaryIcon, size: 18),
            label: Text(widget.copy.primaryLabel.toUpperCase()),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: widget.copy.secondaryRoute == null
                ? () => showFeatureSnackBar(
                    context,
                    'Flujo visible. Integracin real pendiente.',
                  )
                : () => context.go(widget.copy.secondaryRoute!),
            icon: Icon(widget.copy.secondaryIcon, size: 18),
            label: Text(widget.copy.secondaryLabel.toUpperCase()),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: widget.copy.tertiaryRoute == null
                ? () => showFeatureSnackBar(
                    context,
                    'La accin existe en la interfaz pero aún no tiene lgica real.',
                  )
                : () => context.go(widget.copy.tertiaryRoute!),
            child: Text(widget.copy.tertiaryLabel.toUpperCase()),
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
        kicker: 'Iniciar sesin',
        title: 'Acceder al espacio',
        subtitle: 'Ingresa al espacio y continúa con la configuracin inicial.',
        sideNote: 'Sin ruido de marketing. Solo acceso, roles y enrutamiento.',
        fields: <String>['Email profesional', 'Contrasea'],
        chips: <String>['SPA', 'SANCTUM', 'ESPACIO'],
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
        kicker: 'Registro',
        title: 'Crear espacio',
        subtitle:
            'Configura la empresa, el usuario administrador y los valores.',
        sideNote: 'La estructura ya existe. Este paso solo la reclama.',
        fields: <String>[
          'Nombre completo',
          'Email profesional',
          'Contrasea',
          'Nombre de empresa',
        ],
        chips: <String>['RBAC', 'INVITACIONES', 'PLAN'],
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
        kicker: 'Restablecer',
        title: 'Recuperar acceso',
        subtitle:
            'Ruta de recuperacin visible preparada para la entrega de correos.',
        sideNote:
            'La seguridad est representada aqu antes de conectar el backend.',
        fields: <String>['Email profesional'],
        chips: <String>['RESTABLECER', 'CORREO', 'SEGURIDAD'],
        primaryLabel: 'Enviar enlace mock',
        primaryRoute: AppRoutes.login,
        primaryIcon: Icons.mark_email_read_rounded,
        secondaryLabel: 'Volver al login',
        secondaryRoute: AppRoutes.login,
        secondaryIcon: Icons.arrow_back_rounded,
        tertiaryLabel: 'Abrir invitacin demo',
        tertiaryRoute: '${AppRoutes.invitation}/sample-tenant-token',
      );
    case AuthMode.invitation:
      return _AuthCopy(
        kicker: 'Invitacin',
        title: 'Aceptar invitacin',
        subtitle:
            'nete al espacio ${token ?? 'demo'} y entra al entorno de trabajo.',
        sideNote:
            'El rol y acceso existen visualmente antes de conectar las polticas.',
        fields: const <String>['Nombre', 'Contrasea'],
        chips: const <String>['INVITACIN', 'PROYECTO', 'CLIENTE'],
        primaryLabel: 'Aceptar invitacin',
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
