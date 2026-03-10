import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:practicas_pm_ai/app/app.dart';

void main() {
  testWidgets('renders login entrypoint', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: PracticasPmAiApp()));
    await tester.pumpAndSettle();

    expect(find.text('Access workspace'), findsOneWidget);
    expect(find.text('TASKFLOWIA'), findsOneWidget);
  });
}
