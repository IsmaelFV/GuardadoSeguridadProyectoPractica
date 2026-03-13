import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/app_providers.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

import 'ui/custom_cursor.dart';

class PracticasPmAiApp extends ConsumerWidget {
  const PracticasPmAiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'TaskFlowIA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: AppRouter.router,
      builder: (BuildContext context, Widget? child) {
        return CustomCursorWrapper(child: child ?? const SizedBox());
      },
    );
  }
}
