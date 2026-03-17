import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../lib/config/router/app_routes.dart';
import '../lib/config/theme/app_theme.dart';
import '../lib/features/landing/presentation/pages/landing_page.dart';
import '../lib/shared/widgets/workspace_pages.dart';

void main() {
  testWidgets('renders landing page', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          home: const LandingPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('TASKFLOWIA'), findsOneWidget);
  });

  testWidgets('landing page shows auth buttons on desktop', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          home: const LandingPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('INICIAR SESIÓN'), findsWidgets);
    expect(find.text('CREAR CUENTA'), findsWidgets);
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
