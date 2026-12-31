import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_ui/src/app.dart';
import 'package:zuraffa_ui/src/components/input.dart';
import 'package:zuraffa_ui/src/components/textarea.dart';

Widget _harness(Widget child) => ShadApp(home: Scaffold(body: child));

void main() {
  group('ShadTextarea focusNode ownership transitions (issue #521)', () {
    testWidgets(
      'external -> null transition no longer crashes and owns an internal node',
      (tester) async {
        final external = FocusNode();
        addTearDown(external.dispose);

        await tester.pumpWidget(
          _harness(
            ShadTextarea(focusNode: external, placeholder: const Text('a')),
          ),
        );
        // External -> null: the state must create and own an internal node.
        await tester.pumpWidget(
          _harness(const ShadTextarea(placeholder: Text('a'))),
        );

        // Regression: before the fix, build() resolves
        // `widget.focusNode ?? _focusNode!` and throws a null-check error.
        expect(tester.takeException(), isNull);

        final input = tester.widget<ShadInput>(find.byType(ShadInput));
        expect(input.focusNode, isNotNull);
        expect(input.focusNode, isNot(external));
      },
    );

    testWidgets('null -> external transition adopts the external node', (
      tester,
    ) async {
      final external = FocusNode();
      addTearDown(external.dispose);

      await tester.pumpWidget(
        _harness(const ShadTextarea(placeholder: Text('a'))),
      );
      await tester.pumpWidget(
        _harness(
          ShadTextarea(focusNode: external, placeholder: const Text('a')),
        ),
      );

      expect(tester.takeException(), isNull);

      final input = tester.widget<ShadInput>(find.byType(ShadInput));
      expect(input.focusNode, same(external));
    });
  });
}
