// Unit tests for the internal ShadFocusNodeOwnerMixin (issue #526). Paired
// test for lib/src/utils/focus_node_owner.dart. These pin the ownership
// transition matrix the five component states rely on: the listener follows the
// effective node, an internal node is disposed on handover to an external one
// (#531), an external node is never disposed, and an external->external swap
// moves the listener instead of leaking it (#520/#516/#521).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/src/utils/focus_node_owner.dart';

class _SpyFocusNode extends FocusNode {
  int added = 0;
  int removed = 0;
  bool disposed = false;

  @override
  void addListener(VoidCallback listener) {
    added++;
    super.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    removed++;
    super.removeListener(listener);
  }

  @override
  void dispose() {
    disposed = true;
    super.dispose();
  }
}

class _Harness extends StatefulWidget {
  const _Harness({this.external});

  final FocusNode? external;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness>
    with ShadFocusNodeOwnerMixin<_Harness> {
  _SpyFocusNode? internalSpy;

  @override
  FocusNode? get externalFocusNode => widget.external;

  @override
  FocusNode createOwnedFocusNode() {
    final node = _SpyFocusNode();
    internalSpy = node;
    return node;
  }

  @override
  void didUpdateWidget(covariant _Harness oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncFocusNodeOwner(oldWidget.external);
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

void main() {
  testWidgets(
    'internal -> external disposes the internal node and borrows the external',
    (tester) async {
      final external = _SpyFocusNode();
      await tester.pumpWidget(const _Harness()); // internal
      final internal = tester
          .state<_HarnessState>(find.byType(_Harness))
          .internalSpy!;
      expect(internal.added, greaterThan(0)); // listener attached internally

      await tester.pumpWidget(_Harness(external: external)); // hand off
      expect(
        internal.disposed,
        isTrue,
        reason: 'internal node disposed on handover (#531)',
      );
      expect(
        internal.removed,
        greaterThan(0),
        reason: 'listener detached from the internal node',
      );
      expect(
        external.added,
        greaterThan(0),
        reason: 'listener attached to the external node',
      );
      expect(external.disposed, isFalse, reason: 'external never disposed');
    },
  );

  testWidgets(
    'external -> internal detaches from external and creates a fresh internal',
    (tester) async {
      final external = _SpyFocusNode();
      await tester.pumpWidget(_Harness(external: external));
      expect(external.added, greaterThan(0));

      await tester.pumpWidget(const _Harness()); // back to internal
      expect(
        external.removed,
        greaterThan(0),
        reason: 'listener detached from the external node',
      );
      expect(external.disposed, isFalse, reason: 'external never disposed');

      final state = tester.state<_HarnessState>(find.byType(_Harness));
      expect(state.internalSpy, isNotNull);
      expect(
        state.internalSpy!.added,
        greaterThan(0),
        reason: 'new internal node has the listener',
      );
    },
  );

  testWidgets(
    'external -> external swap moves the listener, disposes neither (#520)',
    (tester) async {
      final a = _SpyFocusNode();
      final b = _SpyFocusNode();
      await tester.pumpWidget(_Harness(external: a));
      expect(a.added, greaterThan(0));

      await tester.pumpWidget(_Harness(external: b));
      expect(
        b.added,
        greaterThan(0),
        reason: 'listener attached to the new external node',
      );
      expect(
        a.removed,
        greaterThan(0),
        reason: 'listener detached from the old external node',
      );
      expect(a.disposed, isFalse);
      expect(b.disposed, isFalse);
    },
  );

  testWidgets(
    'unmount disposes an owned internal node and never the external',
    (tester) async {
      final external = _SpyFocusNode();
      await tester.pumpWidget(_Harness(external: external));
      await tester.pumpWidget(const SizedBox.shrink()); // unmount
      expect(
        external.disposed,
        isFalse,
        reason: 'caller-owned external survives unmount',
      );
    },
  );

  testWidgets('unmount disposes an owned internal node', (tester) async {
    await tester.pumpWidget(const _Harness()); // internal
    final internal = tester
        .state<_HarnessState>(find.byType(_Harness))
        .internalSpy!;
    await tester.pumpWidget(const SizedBox.shrink()); // unmount
    expect(
      internal.disposed,
      isTrue,
      reason: 'owned internal disposed on unmount',
    );
  });

  // The gap the PR matrix never covers: null -> null (internal -> internal
  // rebuild) must keep the live owned node. See review on #597.
  Future<void> pumpHarness(WidgetTester tester) async {
    // Non-const on purpose: a const instance would short-circuit the update, so
    // didUpdateWidget must fire with a fresh instance. See #597.
    // ignore: prefer_const_constructors
    await tester.pumpWidget(_Harness());
  }

  testWidgets(
    'internal -> internal rebuild keeps the same owned node (no dispose/replace)',
    (tester) async {
      await pumpHarness(tester); // internal
      final first = tester
          .state<_HarnessState>(find.byType(_Harness))
          .internalSpy!;
      expect(first.added, greaterThan(0)); // listener attached internally

      await pumpHarness(tester); // rebuild, still internal
      final second = tester
          .state<_HarnessState>(find.byType(_Harness))
          .internalSpy!;
      expect(
        identical(first, second),
        isTrue,
        reason:
            'an internal->internal rebuild must not dispose/replace '
            'the live node',
      );
      expect(first.disposed, isFalse, reason: 'the live node is not disposed');
      expect(
        second.added,
        greaterThan(first.added - 1),
        reason: 'no double-attach churn',
      );
    },
  );
}
