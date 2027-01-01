// Workspace gate smoke test for the playground member.
//
// The federated plugin gate runs `flutter test` in every workspace member;
// the playground had no test/ directory, so the step failed with
// "Test directory test not found." This smoke test renders a playground page
// in the Flutter tester so the member has a passing suite. The app entry
// (main.dart) is web-only (window/js_interop), so pages are pumped directly.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playground/pages/button.dart';
import 'package:zuraffa_ui/zfa.dart';

void main() {
  testWidgets('playground ButtonPage renders every style', (tester) async {
    for (final style in PlagroundButtonStyle.values) {
      await tester.pumpWidget(
        ShadApp(
          theme: ShadThemeData(
            colorScheme: const ShadZincColorScheme.light(),
            brightness: Brightness.light,
          ),
          home: ButtonPage(style: style),
        ),
      );
      // No pumpAndSettle: the `loading` style hosts a perpetual
      // CircularProgressIndicator, which never settles.
      await tester.pump();
      expect(find.byType(ButtonPage), findsOneWidget);
    }
  });
}
