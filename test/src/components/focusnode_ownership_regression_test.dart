// Regression tests for the FocusNode ownership transitions standardized by
// issue #526 (and the underlying open bugs #516/#520/#521).
//
// Each test hands a component an externally-owned spy FocusNode and swaps it
// (or nulls it) in didUpdateWidget, then asserts the listener followed the
// effective node and the caller-owned node was never disposed. These FAIL on
// current master (divergent hand-rolled ownership that crashes or leaks) and
// pass once the states route through ShadFocusNodeOwnerMixin.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_ui/zfa.dart';

/// FocusNode that counts listener attach/detach and disposal, so a leaked or
/// wrongly-disposed node is observable without touching the component.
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

Widget _host(Widget child) => ShadApp(home: Scaffold(body: child));

void main() {
  group('ShadTab focusNode ownership (#516)', () {
    Widget build(FocusNode? fn) => _host(
      ShadTabs<String>(
        value: 'a',
        tabs: [
          ShadTab<String>(
            value: 'a',
            focusNode: fn,
            child: const Text('A'),
          ),
        ],
      ),
    );

    testWidgets('external -> null does not crash and detaches the old node', (
      tester,
    ) async {
      final external = _SpyFocusNode();
      await tester.pumpWidget(build(external));
      expect(external.added, greaterThan(0));
      // Buggy #516: didUpdateWidget null-crashes here (_focusNode is null).
      await tester.pumpWidget(build(null));
      expect(tester.takeException(), isNull);
      expect(
        external.removed,
        greaterThan(0),
        reason: 'listener detached from the external node',
      );
      expect(
        external.disposed,
        isFalse,
        reason: 'a caller-owned node is never disposed by the state',
      );
    });

    testWidgets('external -> external swap moves the listener (#516/#520)', (
      tester,
    ) async {
      final a = _SpyFocusNode();
      final b = _SpyFocusNode();
      await tester.pumpWidget(build(a));
      // Buggy: the swap is ignored, the listener stays on `a`.
      await tester.pumpWidget(build(b));
      expect(tester.takeException(), isNull);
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
      a.dispose();
      b.dispose();
    });
  });

  group('ShadAccordionItem focusNode ownership (#520)', () {
    Widget build(FocusNode? fn) => _host(
      ShadAccordion<String>(
        children: [
          ShadAccordionItem<String>(
            value: 'a',
            title: const Text('A'),
            focusNode: fn,
            child: const Text('ca'),
          ),
        ],
      ),
    );

    testWidgets('external -> external swap moves the listener (issue #520)', (
      tester,
    ) async {
      final a = _SpyFocusNode();
      final b = _SpyFocusNode();
      await tester.pumpWidget(build(a));
      expect(a.added, greaterThan(0));
      // Buggy #520: the external->external branch is missing, so the listener
      // leaks on `a` and never moves to `b`.
      await tester.pumpWidget(build(b));
      expect(tester.takeException(), isNull);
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
      expect(a.disposed, isFalse, reason: 'external never disposed');
      a.dispose();
      b.dispose();
    });
  });

  group('ShadTextarea focusNode ownership (#521)', () {
    Widget build(FocusNode? fn) =>
        _host(ShadTextarea(focusNode: fn, initialValue: 'x'));

    testWidgets('external -> null does not crash the focusNode getter', (
      tester,
    ) async {
      final external = _SpyFocusNode();
      await tester.pumpWidget(build(external));
      // Buggy #521: didUpdateWidget ignores the swap, leaving _focusNode null,
      // and the next build reads `widget.focusNode ?? _focusNode!` -> crash.
      await tester.pumpWidget(build(null));
      expect(tester.takeException(), isNull);
      // Round-trip back to an external node must also be clean.
      await tester.pumpWidget(build(external));
      expect(tester.takeException(), isNull);
      expect(external.disposed, isFalse);
      external.dispose();
    });

    // The #597 finding: a parent rebuild that keeps the default internal
    // focusNode (null) must not dispose/replace the live node — focus survives.
    testWidgets('default internal focusNode survives a parent rebuild', (
      tester,
    ) async {
      // Non-const on purpose: a const instance would short-circuit the rebuild,
      // so didUpdateWidget must fire with a fresh instance. See #597.
      Widget build() {
        // Non-const on purpose: a const instance would short-circuit the
        // rebuild, so didUpdateWidget must fire with a fresh instance. #597.
        // ignore: prefer_const_constructors
        return _host(KeyedSubtree(child: ShadTextarea(initialValue: 'x')));
      }

      await tester.pumpWidget(build());
      await tester.tap(find.byType(ShadTextarea));
      await tester.pump();
      final primary = FocusManager.instance.primaryFocus!;
      expect(primary.hasFocus, isTrue, reason: 'the textarea is focused');

      await tester.pumpWidget(build()); // new instance, still internal (null)
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(
        FocusManager.instance.primaryFocus,
        same(primary),
        reason: 'focus stays on the live internal node across a rebuild',
      );
      expect(
        primary.hasFocus,
        isTrue,
        reason: 'the live internal node is not disposed and still focused',
      );
    });
  });
}
