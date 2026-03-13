import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:practicas_pm_ai/config/theme/theme_providers.dart';
import 'package:practicas_pm_ai/features/auth/presentation/providers/tenant_provider.dart';
import 'package:practicas_pm_ai/config/router/app_router.dart';
import 'package:practicas_pm_ai/config/theme/app_theme.dart';

class PracticasPmAiApp extends ConsumerWidget {
  const PracticasPmAiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Mantiene activo el listener que carga tenants al autenticarse.
    ref.watch(tenantSessionSyncProvider);

    return MaterialApp.router(
      title: 'Practicas PM AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
