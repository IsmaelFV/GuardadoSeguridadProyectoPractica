import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:practicas_pm_ai/app.dart';
import 'package:practicas_pm_ai/config/router/app_routes.dart';
import 'package:practicas_pm_ai/config/theme/app_theme.dart';
import 'package:practicas_pm_ai/config/theme/theme_preferences_store.dart';
import 'package:practicas_pm_ai/shared/widgets/workspace_pages.dart';

void main() {
  testWidgets('renders login entrypoint', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(const ProviderScope(child: PracticasPmAiApp()));
    await tester.pumpAndSettle();

    expect(find.text('Access workspace'), findsOneWidget);
    expect(find.text('TASKFLOWIA'), findsOneWidget);
  });

  testWidgets('applies stored dark theme preference', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      ThemePreferencesStore.themePreferenceKey: 'dark',
    });

    await tester.pumpWidget(const ProviderScope(child: PracticasPmAiApp()));
    await tester.pumpAndSettle();

    final BuildContext context = tester.element(find.text('TASKFLOWIA').first);
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('branding page shows theme mode selector', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          home: const Scaffold(
            body: WorkspaceRoutePage(route: AppRoutes.settingsBranding),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Modo de interfaz'), findsOneWidget);
    expect(find.text('CLARO'), findsOneWidget);
    expect(find.text('OSCURO'), findsOneWidget);
    expect(find.text('SISTEMA'), findsWidgets);
  });
}
