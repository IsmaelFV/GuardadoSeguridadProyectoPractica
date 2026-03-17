import 'package:flutter/material.dart';



import 'package:flutter_riverpod/flutter_riverpod.dart';



import 'package:go_router/go_router.dart';







import '../../../../shared/data/mock_models.dart';



import '../providers/auth_provider.dart';



import '../../../../config/router/app_routes.dart';



import '../../../../config/theme/app_tokens.dart';



import '../../../../shared/widgets/app_widgets.dart';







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



                      width: 520,



                      child: _AuthForm(copy: copy, mode: mode),



                    ),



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



              _InfoMetric(number: '11', label: 'MÓDULOS'),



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







class _AuthForm extends ConsumerStatefulWidget {



  const _AuthForm({required this.copy, required this.mode});







  final _AuthCopy copy;



  final AuthMode mode;







  @override



  ConsumerState<_AuthForm> createState() => _AuthFormState();



}







class _AuthFormState extends ConsumerState<_AuthForm> {



  bool _obscureText = true;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();



  late final List<TextEditingController> _controllers;







  @override



  void initState() {



    super.initState();



    _controllers = List.generate(



      widget.copy.fields.length,



      (_) => TextEditingController(),



    );



  }







  @override



  void dispose() {



    for (final TextEditingController c in _controllers) {



      c.dispose();



    }



    super.dispose();



  }







  String _fieldValue(String keyword) {



    for (int i = 0; i < widget.copy.fields.length; i++) {



      if (widget.copy.fields[i].toLowerCase().contains(keyword)) {



        return _controllers[i].text.trim();



      }



    }



    return '';



  }







  String get _email => _fieldValue('email');



  String get _password => _fieldValue('contrase');



  String get _name => _fieldValue('nombre completo');



  String get _companyName => _fieldValue('nombre de empresa');







  Future<void> _handlePrimaryAction() async {

    if (!_formKey.currentState!.validate()) return;

    final AuthNotifier notifier = ref.read(authProvider.notifier);



    switch (widget.mode) {



      case AuthMode.login:



        await notifier.signIn(email: _email, password: _password);



      case AuthMode.register:



        await notifier.signUp(



          email: _email,



          password: _password,



          name: _name,



          companyName: _companyName,



        );



      case AuthMode.forgot:



      case AuthMode.invitation:



        if (mounted) context.go(widget.copy.primaryRoute);



    }



  }







  @override



  Widget build(BuildContext context) {



    final AuthSessionState authState = ref.watch(authProvider);



    final bool isAuthMode =



        widget.mode == AuthMode.login || widget.mode == AuthMode.register;



    final bool isLoading = isAuthMode && authState is AuthLoading;



    final String? errorMessage = isAuthMode



        ? switch (authState) {



            AuthError(:final String message) => message,



            _ => null,



          }



        : null;







    return SurfaceCard(

      child: Form(

        key: _formKey,

        child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: <Widget>[

          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => context.go(AppRoutes.landing),
              icon: const Icon(Icons.arrow_back_rounded, size: 16),
              label: const Text('VOLVER'),
              style: TextButton.styleFrom(
                foregroundColor: context.colors.textMuted,
                padding: EdgeInsets.zero,
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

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



          ...widget.copy.fields.asMap().entries.map((



            MapEntry<int, String> entry,



          ) {



            final int i = entry.key;



            final String label = entry.value;



            final bool isPassword = label.toLowerCase().contains('contraseña');

            final bool isEmail = label.toLowerCase().contains('email');



            return Padding(



              padding: const EdgeInsets.only(bottom: AppSpacing.md),



              child: TextFormField(



                controller: _controllers[i],



                obscureText: isPassword ? _obscureText : false,



                keyboardType: isEmail



                    ? TextInputType.emailAddress



                    : null,

                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Este campo es obligatorio.';
                  }
                  if (isEmail && !value.contains('@')) {
                    return 'Introduce un email válido.';
                  }
                  if (isPassword && value.length < 6) {
                    return 'Mínimo 6 caracteres.';
                  }
                  return null;
                },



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



          if (errorMessage != null) ...<Widget>[



            const SizedBox(height: AppSpacing.sm),



            Container(



              padding: const EdgeInsets.all(AppSpacing.md),



              decoration: BoxDecoration(



                color: Theme.of(context).colorScheme.errorContainer,



                borderRadius: AppRadius.card,



              ),



              child: Row(



                children: <Widget>[



                  Icon(



                    Icons.error_outline_rounded,



                    size: 16,



                    color: Theme.of(context).colorScheme.onErrorContainer,



                  ),



                  const SizedBox(width: AppSpacing.sm),



                  Expanded(



                    child: Text(



                      errorMessage,



                      style: Theme.of(context).textTheme.bodySmall?.copyWith(



                        color: Theme.of(context).colorScheme.onErrorContainer,



                      ),



                    ),



                  ),



                ],



              ),



            ),



            const SizedBox(height: AppSpacing.sm),



          ],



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



            onPressed: isLoading ? null : _handlePrimaryAction,



            icon: isLoading



                ? const SizedBox(



                    width: 18,



                    height: 18,



                    child: CircularProgressIndicator(strokeWidth: 2),



                  )



                : Icon(widget.copy.primaryIcon, size: 18),



            label: Text(



              isLoading



                  ? 'PROCESANDO...'



                  : widget.copy.primaryLabel.toUpperCase(),



            ),



          ),



          const SizedBox(height: AppSpacing.sm),



          OutlinedButton.icon(



            onPressed: widget.copy.secondaryRoute == null



                ? () => showFeatureSnackBar(



                    context,



                    'Flujo visible. Integración real pendiente.',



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



                    'La acción existe en la interfaz pero aÃºn no tiene lógica real.',



                  )



                : () => context.go(widget.copy.tertiaryRoute!),



            child: Text(widget.copy.tertiaryLabel.toUpperCase()),



          ),



        ],



      ),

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



        kicker: 'Iniciar sesión',



        title: 'Acceder al espacio',



        subtitle:



            'Ingresa al espacio y continÃºa con la configuración inicial.',



        sideNote: 'Sin ruido de marketing. Solo acceso, roles y enrutamiento.',



        fields: <String>['Email profesional', 'Contraseña'],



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



          'Contraseña',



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



            'Ruta de recuperación visible preparada para la entrega de correos.',



        sideNote:



            'La seguridad está representada aquí antes de conectar el backend.',



        fields: <String>['Email profesional'],



        chips: <String>['RESTABLECER', 'CORREO', 'SEGURIDAD'],



        primaryLabel: 'Enviar enlace mock',



        primaryRoute: AppRoutes.login,



        primaryIcon: Icons.mark_email_read_rounded,



        secondaryLabel: 'Volver al login',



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



            'Únete al espacio ${token ?? 'demo'} y entra al entorno de trabajo.',



        sideNote:



            'El rol y acceso existen visualmente antes de conectar las políticas.',



        fields: const <String>['Nombre', 'Contraseña'],



        chips: const <String>['INVITACIÓN', 'PROYECTO', 'CLIENTE'],



        primaryLabel: 'Aceptar invitación',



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



