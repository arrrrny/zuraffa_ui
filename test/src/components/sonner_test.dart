// Regression tests for ShadSonnerState's toast lifecycle (issue #233):
// concurrent hide(id) must dispose a toast's controller exactly once,
// show() must survive a non-positive visibleToastsAmount, and hover
// enter/exit must own exactly one timer per toast (cancelling the previous
// one and skipping toasts that are already hiding).
//
// A leaked timer is asserted by flutter_test itself: at the end of a
// testWidgets the tree is unmounted and any timer still pending fails the
// test with "A Timer is still pending even after the widget tree was
// disposed." ShadSonnerState.dispose only cancels the timer it holds a
// reference to, so an overwritten-and-leaked timer is exactly what that
// check catches.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_ui/zfa.dart';

Widget _host(Widget child) => ShadApp(home: Scaffold(body: child));

const _sonnerKey = ValueKey('sonner-under-test');

/// Mounts a ShadSonner and returns its state.
Future<ShadSonnerState> _pumpSonner(
  WidgetTester tester, {
  int? visibleToastsAmount,
}) async {
  await tester.pumpWidget(
    _host(
      ShadSonner(
        key: _sonnerKey,
        visibleToastsAmount: visibleToastsAmount,
        child: const SizedBox(),
      ),
    ),
  );
  return tester.state<ShadSonnerState>(find.byKey(_sonnerKey));
}

void main() {
  testWidgets(
    'concurrent hide(id) disposes the AnimationController exactly once',
    (tester) async {
      final state = await _pumpSonner(tester);
      final id = state.show(
        const ShadToast(
          title: Text('one'),
          duration: Duration(seconds: 30),
        ),
      );
      await tester.pump();

      // Two overlapping hides for the same toast: a timer firing right as
      // the user taps dismiss used to reach dispose() twice and throw
      // "AnimationController.dispose() called more than once".
      final first = state.hide(id);
      final second = state.hide(id);
      await tester.pumpAndSettle();

      await expectLater(Future.wait([first, second]), completes);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('show() does not throw when visibleToastsAmount is 0', (
    tester,
  ) async {
    final state = await _pumpSonner(tester, visibleToastsAmount: 0);

    // The empty _toasts list used to be read with _toasts.first, throwing
    // StateError: No element.
    expect(
      () => state.show(
        const ShadToast(
          title: Text('one'),
          duration: Duration(seconds: 30),
        ),
      ),
      returnsNormally,
    );
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('hover exit cancels the timer armed while hovered', (
    tester,
  ) async {
    final state = await _pumpSonner(tester);
    state.onEnter(const PointerEnterEvent());
    state.show(
      const ShadToast(
        title: Text('one'),
        duration: Duration(seconds: 30),
      ),
    );
    await tester.pump();

    // onExit re-arms the toast's timer; the timer armed by show() must be
    // cancelled first, or it leaks past dispose() (which only cancels the
    // timer it holds a reference to).
    state.onExit(const PointerExitEvent());

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('hover exit skips toasts that are already hiding', (
    tester,
  ) async {
    final state = await _pumpSonner(tester);
    final id = state.show(
      const ShadToast(
        title: Text('one'),
        duration: Duration(seconds: 30),
      ),
    );
    await tester.pump();

    final hiding = state.hide(id); // visible = false, reverse in flight
    state.onEnter(const PointerEnterEvent());
    state.onExit(
      const PointerExitEvent(),
    ); // must not arm a timer on a hiding toast

    await tester.pumpAndSettle();
    await hiding;

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('reshown toast stays hideable after an interrupted hide', (
    tester,
  ) async {
    final state = await _pumpSonner(tester, visibleToastsAmount: 1);
    final first = state.show(
      const ShadToast(title: Text('one'), duration: Duration(seconds: 30)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350)); // fully shown

    // hide()'s Future is the reverse animation the pump below settles, so not
    // awaiting it is intentional here.
    // ignore: unawaited_futures
    state.hide(first); // visible=false, reverse in flight
    await tester.pump(const Duration(milliseconds: 50));

    final second = state.show(
      const ShadToast(title: Text('two'), duration: Duration(seconds: 30)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400)); // first is hidden

    final hideSecond = state.hide(second); // reshows first
    await tester.pumpAndSettle();
    await hideSecond;
    expect(find.text('one'), findsOneWidget);

    final hideFirst = state.hide(first); // must actually hide
    await tester.pumpAndSettle();
    await hideFirst;
    expect(find.text('one'), findsNothing);
  });
}
