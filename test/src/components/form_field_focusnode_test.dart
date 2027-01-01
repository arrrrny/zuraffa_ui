// Regression guard for ShadFormBuilderField focusNode ownership (issue #531:
// the unused internal _focusNode must be disposed on internal->external, and
// the external node must never be disposed). The disposal itself is pinned at
// the mixin level in test/utils/focus_node_owner_test.dart; these assert the
// real component handles the hand-offs cleanly and keeps the caller's node.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_ui/zfa.dart';

class _SpyFocusNode extends FocusNode {
  bool disposed = false;

  @override
  void dispose() {
    disposed = true;
    super.dispose();
  }
}

Widget _host(Widget child) => ShadApp(home: Scaffold(body: child));

Widget _field([FocusNode? focusNode]) => ShadFormBuilderField<String>(
  focusNode: focusNode,
  builder: (state) => const Text('field'),
);

void main() {
  group('ShadFormBuilderField focusNode ownership (#531)', () {
    testWidgets(
      'internal -> external is clean and the external node survives',
      (tester) async {
        final external = _SpyFocusNode();
        await tester.pumpWidget(_host(_field())); // internal first
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(
          _host(_field(external)),
        ); // hand off to external
        expect(tester.takeException(), isNull);
        final state = tester
            .state<
              ShadFormBuilderFieldState<ShadFormBuilderField<String>, String>
            >(
              find.byType(ShadFormBuilderField<String>),
            );
        state.focus();
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(
          external.disposed,
          isFalse,
          reason: 'the caller-owned external node is never disposed',
        );
        external.dispose();
      },
    );

    testWidgets(
      'external -> external swap is clean and keeps the new node usable',
      (tester) async {
        final a = _SpyFocusNode();
        final b = _SpyFocusNode();
        await tester.pumpWidget(_host(_field(a)));
        await tester.pumpWidget(_host(_field(b)));
        expect(tester.takeException(), isNull);
        final state = tester
            .state<
              ShadFormBuilderFieldState<ShadFormBuilderField<String>, String>
            >(
              find.byType(ShadFormBuilderField<String>),
            );
        state.focus();
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(a.disposed, isFalse, reason: 'old external not disposed');
        expect(b.disposed, isFalse, reason: 'new external not disposed');
        a.dispose();
        b.dispose();
      },
    );

    testWidgets('unmounting with an external node does not dispose it', (
      tester,
    ) async {
      final external = _SpyFocusNode();
      await tester.pumpWidget(_host(_field(external)));
      await tester.pumpWidget(const SizedBox.shrink()); // unmount
      expect(
        external.disposed,
        isFalse,
        reason: 'caller-owned external survives unmount',
      );
      external.dispose();
    });
  });
}
