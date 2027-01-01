// Smoke coverage for the playground package's flutter_test step.
//
// The federated plugin gate runs `flutter test` in every workspace package
// (zuraffa_ci reusable / workspace), and a package with no test directory
// fails with `Test directory "test" not found`. This test gives the
// playground a real test file and proves a playground page renders against
// the live components — so a broken page or a broken zuraffa_ui component
// fails here instead of on the Docs site.
import 'dart:ui' show Brightness;

import 'package:flutter_test/flutter_test.dart';
import 'package:playground/pages/button.dart';
import 'package:playground/pages/divider.dart';
import 'package:zuraffa_ui/zfa.dart';

void main() {
  testWidgets('playground button page renders', (tester) async {
    await tester.pumpWidget(
      ShadApp(
        theme: ShadThemeData(brightness: Brightness.light),
        home: const ButtonPage(
          style: PlagroundButtonStyle.primary,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Primary'), findsOneWidget);
  });

  testWidgets('playground separator page renders', (tester) async {
    await tester.pumpWidget(
      ShadApp(
        theme: ShadThemeData(brightness: Brightness.light),
        home: const SeparatorPage(
          style: ShadSeparatorVariant.horizontal,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
