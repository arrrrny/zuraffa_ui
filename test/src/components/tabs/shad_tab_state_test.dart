import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_ui/src/app.dart';
import 'package:zuraffa_ui/src/components/tabs.dart';

Widget _host(Widget child) => ShadApp(home: Scaffold(body: child));

Widget _build({FocusNode? focusNode}) => _host(
  ShadTabs<String>(
    value: 'a',
    tabs: [
      ShadTab<String>(
        value: 'a',
        focusNode: focusNode,
        child: const Text('A'),
      ),
    ],
  ),
);

void main() {
  group('ShadTab focusNode ownership', () {
    testWidgets('survives the focusNode swap from external to null', (
      tester,
    ) async {
      final external = FocusNode();
      addTearDown(external.dispose);

      await tester.pumpWidget(_build(focusNode: external));
      // external -> internal: the old code called
      // focusNode.removeListener(...) on the null _focusNode and crashed.
      await tester.pumpWidget(_build());

      expect(tester.takeException(), isNull);
    });

    testWidgets('survives an external->external swap followed by null', (
      tester,
    ) async {
      final first = FocusNode();
      final second = FocusNode();
      addTearDown(first.dispose);
      addTearDown(second.dispose);

      await tester.pumpWidget(_build(focusNode: first));
      // The swap was ignored (listener stayed on `first`).
      await tester.pumpWidget(_build(focusNode: second));
      // external -> null now reads the null _focusNode and crashes.
      await tester.pumpWidget(_build());

      expect(tester.takeException(), isNull);
    });

    testWidgets('survives a full internal/external cycle', (tester) async {
      final external = FocusNode();
      addTearDown(external.dispose);

      await tester.pumpWidget(_build()); // internal
      await tester.pumpWidget(_build(focusNode: external)); // external
      await tester.pumpWidget(_build()); // internal again
      await tester.pumpWidget(_build(focusNode: external)); // external again

      expect(tester.takeException(), isNull);
    });

    testWidgets('detaches its listener from the caller-owned node on dispose', (
      tester,
    ) async {
      final external = FocusNode();
      addTearDown(external.dispose);

      await tester.pumpWidget(_build(focusNode: external));
      external.requestFocus();
      await tester.pumpAndSettle();
      expect(external.hasFocus, isTrue);

      // Unmount: dispose() must drop the listener from the external node,
      // so a later focus change on it cannot touch the disposed state.
      await tester.pumpWidget(const SizedBox());
      external.unfocus();

      expect(tester.takeException(), isNull);
    });
  });
}
