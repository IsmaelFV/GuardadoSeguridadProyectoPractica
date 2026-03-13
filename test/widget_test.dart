import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:practicas_pm_ai/app/app.dart';
import 'package:practicas_pm_ai/app/theme/theme_preferences_store.dart';

void main() {
  testWidgets('renders landing page', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(const ProviderScope(child: PracticasPmAiApp()));
    await tester.pumpAndSettle();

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
}
