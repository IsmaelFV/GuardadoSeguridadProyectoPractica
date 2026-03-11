import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/app_providers.dart';
import 'providers/tenant_provider.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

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
