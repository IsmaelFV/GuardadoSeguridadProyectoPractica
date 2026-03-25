import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/data/mock_models.dart';
import '../../app/router/app_routes.dart';
import '../../app/services/auth_service.dart';
import '../../app/services/supabase_bootstrap.dart';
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
                    SizedBox(
                        width: 520, child: _AuthForm(copy: copy, mode: mode)),
                  ],
                )
              : ListView(
                  children: <Widget>[
                    _AuthInfo(copy: copy, compact: true),
                    const SizedBox(height: AppSpacing.lg),
                    _AuthForm(copy: copy, mode: mode),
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

class _AuthForm extends StatefulWidget {
  const _AuthForm({required this.copy, required this.mode});

  final _AuthCopy copy;
  final AuthMode mode;

  @override
  State<_AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<_AuthForm> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _companyNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isSubmitting = false;

  AuthService? get _authService {
    if (!SupabaseBootstrap.isConfigured) {
      return null;
    }
    return AuthService.fromBootstrap();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _redirectIfAuthenticated();
    });
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _companyNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _redirectIfAuthenticated() async {
    if (widget.mode != AuthMode.login) {
      return;
    }
    final AuthService? authService = _authService;
    if (authService == null) {
      return;
    }
    if (SupabaseBootstrap.client.auth.currentUser == null) {
      return;
    }
    try {
      final String route = await authService.resolveRedirectForCurrentUser();
      if (!mounted) {
        return;
      }
      context.go(route);
    } catch (_) {
      if (!mounted) {
        return;
      }
      showFeatureSnackBar(
        context,
        'No se pudo restaurar la sesion. Inicia sesion de nuevo.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final _AuthCopy copy = widget.copy;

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
          ..._formLabelsForMode(copy).map(
            (String label) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: TextField(
                controller: _controllerForLabel(label),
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
            onPressed: _isSubmitting ? null : _onPrimaryPressed,
            icon: Icon(copy.primaryIcon, size: 18),
            label: Text(copy.primaryLabel.toUpperCase()),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: _isSubmitting
                ? null
                : copy.secondaryRoute == null
                    ? () => showFeatureSnackBar(
                          context,
                          'Esta función estará disponible próximamente.',
                        )
                    : () => context.go(copy.secondaryRoute!),
            icon: Icon(copy.secondaryIcon, size: 18),
            label: Text(copy.secondaryLabel.toUpperCase()),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: _isSubmitting
                ? null
                : copy.tertiaryRoute == null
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

  List<String> _formLabelsForMode(_AuthCopy copy) {
    if (widget.mode == AuthMode.register) {
      return <String>[...copy.fields, 'Confirmar contrasena'];
    }
    return copy.fields;
  }

  TextEditingController _controllerForLabel(String label) {
    final String normalized = label.toLowerCase();

    if (normalized.contains('nombre completo') || normalized == 'nombre') {
      return _fullNameController;
    }
    if (normalized.contains('nombre de empresa')) {
      return _companyNameController;
    }
    if (normalized.contains('email')) {
      return _emailController;
    }
    if (normalized.contains('confirmar')) {
      return _confirmPasswordController;
    }
    return _passwordController;
  }

  Future<void> _onPrimaryPressed() async {
    switch (widget.mode) {
      case AuthMode.login:
        await _submitLogin();
      case AuthMode.register:
        await _submitRegister();
      case AuthMode.forgot:
        await _submitForgotPassword();
      case AuthMode.invitation:
        if (!mounted) {
          return;
        }
        context.go(widget.copy.primaryRoute);
    }
  }

  Future<void> _submitLogin() async {
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;

    final String? validationError = _validateEmailAndPassword(
      email: email,
      password: password,
    );
    if (validationError != null) {
      showFeatureSnackBar(context, validationError);
      return;
    }

    final AuthService? authService = _authService;
    if (authService == null) {
      showFeatureSnackBar(
        context,
        'Falta configurar SUPABASE_URL y SUPABASE_ANON_KEY en el arranque.',
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final AuthActionResult result = await authService.login(
      email: email,
      password: password,
    );
    if (!mounted) {
      return;
    }
    setState(() => _isSubmitting = false);

    if (!result.success) {
      showFeatureSnackBar(
          context, result.message ?? 'No se pudo iniciar sesion.');
      return;
    }

    context.go(result.redirectRoute ?? widget.copy.primaryRoute);
  }

  Future<void> _submitRegister() async {
    final String fullName = _fullNameController.text.trim();
    final String companyName = _companyNameController.text.trim();
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;
    final String confirmPassword = _confirmPasswordController.text;

    final String? validationError = _validateRegister(
      fullName: fullName,
      companyName: companyName,
      email: email,
      password: password,
      confirmPassword: confirmPassword,
    );
    if (validationError != null) {
      showFeatureSnackBar(context, validationError);
      return;
    }

    final AuthService? authService = _authService;
    if (authService == null) {
      showFeatureSnackBar(
        context,
        'Falta configurar SUPABASE_URL y SUPABASE_ANON_KEY en el arranque.',
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final AuthActionResult result = await authService.register(
      email: email,
      password: password,
      fullName: fullName,
      companyName: companyName,
    );
    if (!mounted) {
      return;
    }
    setState(() => _isSubmitting = false);

    if (!result.success) {
      showFeatureSnackBar(context, result.message ?? 'No se pudo registrar.');
      return;
    }

    if (result.message != null && result.message!.isNotEmpty) {
      showFeatureSnackBar(context, result.message!);
    }

    if (result.requiresEmailConfirmation) {
      context.go(AppRoutes.login);
      return;
    }

    context.go(result.redirectRoute ?? widget.copy.primaryRoute);
  }

  String? _validateEmailAndPassword({
    required String email,
    required String password,
  }) {
    if (email.isEmpty || password.isEmpty) {
      return 'Email y contrasena son obligatorios.';
    }

    if (!_isValidEmail(email)) {
      return 'Introduce un email valido.';
    }

    return null;
  }

  String? _validateRegister({
    required String fullName,
    required String companyName,
    required String email,
    required String password,
    required String confirmPassword,
  }) {
    if (fullName.isEmpty) {
      return 'El nombre completo es obligatorio.';
    }

    if (companyName.isEmpty) {
      return 'El nombre de empresa es obligatorio.';
    }

    final String? emailPasswordError = _validateEmailAndPassword(
      email: email,
      password: password,
    );
    if (emailPasswordError != null) {
      return emailPasswordError;
    }

    if (confirmPassword.isEmpty) {
      return 'Confirma la contrasena.';
    }

    if (password != confirmPassword) {
      return 'La confirmacion de contrasena no coincide.';
    }

    return null;
  }

  Future<void> _submitForgotPassword() async {
    final String email = _emailController.text.trim();

    if (email.isEmpty || !_isValidEmail(email)) {
      showFeatureSnackBar(context, 'Introduce un email valido.');
      return;
    }

    final AuthService? authService = _authService;
    if (authService == null) {
      showFeatureSnackBar(
        context,
        'Falta configurar SUPABASE_URL y SUPABASE_ANON_KEY en el arranque.',
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final AuthActionResult result = await authService.resetPassword(
      email: email,
    );
    if (!mounted) {
      return;
    }
    setState(() => _isSubmitting = false);

    showFeatureSnackBar(
      context,
      result.message ??
          (result.success
              ? 'Enlace enviado. Revisa tu email.'
              : 'No se pudo enviar el enlace.'),
    );

    if (result.success) {
      context.go(AppRoutes.login);
    }
  }

  bool _isValidEmail(String email) {
    final RegExp regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return regex.hasMatch(email);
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
        kicker: 'Registro',
        title: 'Crear empresa',
        subtitle:
            'Configura la empresa, el usuario administrador y los valores iniciales del espacio.',
        sideNote: 'El shell ya existe. Este paso solo lo reclama.',
        fields: <String>[
          'Nombre completo',
          'Email profesional',
          'Contrasena',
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
        title: 'Recuperar contraseña',
        subtitle:
            'Ruta de recuperación visible preparada para la entrega real de correos más adelante.',
        sideNote:
            'La seguridad está representada en la UI antes de conectarse al backend.',
        fields: <String>['Email profesional'],
        chips: <String>['RESTABLECER', 'CORREO', 'SEGURIDAD'],
        primaryLabel: 'Enviar enlace',
        primaryRoute: AppRoutes.login,
        primaryIcon: Icons.mark_email_read_rounded,
        secondaryLabel: 'Volver al inicio de sesión',
        secondaryRoute: AppRoutes.login,
        secondaryIcon: Icons.arrow_back_rounded,
        tertiaryLabel: 'Abrir invitación demo',
        tertiaryRoute: '${AppRoutes.invitation}/sample-tenant-token',
      );
    case AuthMode.invitation:
      return _AuthCopy(
        kicker: 'Invitación',
        title: 'Aceptar invitación',
        subtitle:
            'Únete al tenant ${token ?? 'demo'} e ingresa al espacio de trabajo.',
        sideNote:
            'El rol y el acceso existen visualmente antes de conectar las políticas.',
        fields: const <String>['Nombre', 'Contrasena'],
        chips: const <String>['INVITACIÓN', 'PROYECTO', 'CLIENTE'],
        primaryLabel: 'Aceptar invitación',
        primaryRoute: AppRoutes.dashboard,
        primaryIcon: Icons.handshake_rounded,
        secondaryLabel: 'Volver al inicio de sesión',
        secondaryRoute: AppRoutes.login,
        secondaryIcon: Icons.arrow_back_rounded,
        tertiaryLabel: 'Recuperar acceso',
        tertiaryRoute: AppRoutes.forgotPassword,
      );
  }
}
