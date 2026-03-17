import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/theme/theme_providers.dart';
import 'features/auth/presentation/providers/tenant_provider.dart';
import 'config/router/app_router.dart';
import 'config/theme/app_theme.dart';
import 'shared/widgets/custom_cursor.dart';

class TaskFlowIAApp extends ConsumerWidget {
  const TaskFlowIAApp({super.key});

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
      builder: (context, child) {
        return CustomCursorWrapper(
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
