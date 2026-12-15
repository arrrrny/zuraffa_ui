// Regression tests for the controller / notifier / animation lifecycles.
//
// Each test swaps the externally-owned pieces of a component (controller,
// focus node, scroll controller, popover controller) with the component's own
// internal ones and back. Before the didUpdateWidget/dispose fixes the swap
// crashed on a null internal field or leaked the internal object; a leaked
// timer or controller also fails the test at teardown.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_ui/zfa.dart';

Widget _host(Widget child) => ShadApp(home: Scaffold(body: child));

/// A controller that exposes whether anything still listens to it.
final class _ProbeController extends ShadTextEditingController {
  bool get isListened => hasListeners;
}

void main() {
  group('ShadSelect lifecycle', () {
    testWidgets('swaps controller, focus, scroll and popover controllers', (
      tester,
    ) async {
      final external = ShadSelectController<String>(initialValue: {'a'});
      final focus = FocusNode();
      final scroll = ScrollController();
      final popover = ShadPopoverController();

      Widget build({
        ShadSelectController<String>? controller,
        FocusNode? focusNode,
        ScrollController? scrollController,
        ShadPopoverController? popoverController,
      }) {
        return _host(
          ShadSelect<String>(
            controller: controller,
            focusNode: focusNode,
            scrollController: scrollController,
            popoverController: popoverController,
            placeholder: const Text('pick'),
            options: const [
              ShadOption(value: 'a', child: Text('a')),
              ShadOption(value: 'b', child: Text('b')),
            ],
            selectedOptionBuilder: (context, value) => Text(value),
          ),
        );
      }

      // internal -> external
      await tester.pumpWidget(build());
      await tester.pumpWidget(
        build(
          controller: external,
          focusNode: focus,
          scrollController: scroll,
          popoverController: popover,
        ),
      );
      expect(external.value, {'a'});

      // external -> internal (the old code null-crashed here)
      await tester.pumpWidget(build());

      // internal -> external again
      await tester.pumpWidget(build(controller: external));

      expect(tester.takeException(), isNull);
      // The caller-owned controllers survive the internal round-trips.
      expect(() => external.addListener(() {}), returnsNormally);
      expect(() => popover.addListener(() {}), returnsNormally);

      await tester.pumpWidget(const SizedBox());
      external.dispose();
      popover.dispose();
      focus.dispose();
      scroll.dispose();
    });
  });

  group('ShadInput lifecycle', () {
    testWidgets('swaps focus and scroll controllers and unmounts cleanly', (
      tester,
    ) async {
      final focus = FocusNode();
      final scroll = ScrollController();

      Widget build({FocusNode? focusNode, ScrollController? scrollController}) {
        return _host(
          ShadInput(
            focusNode: focusNode,
            scrollController: scrollController,
            maxLines: 3,
            initialValue: 'one\ntwo\nthree',
          ),
        );
      }

      await tester.pumpWidget(build());
      await tester.pumpWidget(
        build(focusNode: focus, scrollController: scroll),
      );
      // external -> internal: the old code read `_scrollController!` here.
      await tester.pumpWidget(build());
      await tester.pumpWidget(
        build(focusNode: focus, scrollController: scroll),
      );

      for (var i = 0; i < 5; i++) {
        await tester.pumpWidget(build());
        await tester.pumpWidget(const SizedBox());
      }

      expect(tester.takeException(), isNull);
      focus.dispose();
      scroll.dispose();
    });
  });

  group('ShadButton lifecycle', () {
    testWidgets('swaps statesController and focusNode without disposing the '
        'caller-owned ones', (tester) async {
      final states = ShadStatesController();
      final focus = FocusNode();

      Widget build({
        ShadStatesController? statesController,
        FocusNode? focusNode,
      }) {
        return _host(
          ShadButton(
            statesController: statesController,
            focusNode: focusNode,
            onPressed: () {},
            child: const Text('go'),
          ),
        );
      }

      await tester.pumpWidget(
        build(statesController: states, focusNode: focus),
      );
      // external -> internal
      await tester.pumpWidget(build());
      // internal -> external
      await tester.pumpWidget(
        build(statesController: states, focusNode: focus),
      );
      await tester.pumpWidget(const SizedBox());

      expect(tester.takeException(), isNull);
      expect(states.value.contains(ShadState.disabled), isFalse);
      expect(() => states.addListener(() {}), returnsNormally);
      states.dispose();
      focus.dispose();
    });
  });

  group('ShadPopover lifecycle', () {
    testWidgets('swaps an external controller for the internal one', (
      tester,
    ) async {
      final external = ShadPopoverController();

      Widget build({ShadPopoverController? controller, bool? visible}) {
        return _host(
          ShadPopover(
            controller: controller,
            visible: visible,
            child: const Text('open'),
            popover: (context) => const Text('content'),
          ),
        );
      }

      // The widget requires exactly one of controller/visible, so the swap
      // between the two is external -> internal.
      await tester.pumpWidget(build(controller: external));
      await tester.pumpWidget(build(visible: false));
      await tester.pumpWidget(build(controller: external));
      await tester.pumpWidget(const SizedBox());

      expect(tester.takeException(), isNull);
      expect(() => external.addListener(() {}), returnsNormally);
      external.dispose();
    });
  });

  group('ShadInputOTP lifecycle', () {
    testWidgets('reuses slot registrations across remounts', (tester) async {
      Widget build(int seed) => _host(
        ShadInputOTP(
          maxLength: 4,
          children: [
            for (var i = 0; i < 4; i++)
              ShadInputOTPSlot(key: ValueKey('$seed-$i')),
          ],
        ),
      );

      await tester.pumpWidget(build(0));
      final state = tester.state<ShadInputOTPState>(find.byType(ShadInputOTP));

      for (var seed = 1; seed <= 5; seed++) {
        await tester.pumpWidget(build(seed));
      }

      expect(tester.takeException(), isNull);
      // A slot mounts before its predecessor is disposed, so one remount can
      // double the list once; after that, retired indices are reused and the
      // list must not keep growing.
      expect(state.registeredOTPs.length, lessThanOrEqualTo(8));
    });

    testWidgets('removes its slot listener from an external controller', (
      tester,
    ) async {
      final probe = _ProbeController();

      await tester.pumpWidget(
        _host(
          ShadInputOTP(
            maxLength: 1,
            children: [ShadInputOTPSlot(controller: probe)],
          ),
        ),
      );
      expect(probe.isListened, isTrue);

      await tester.pumpWidget(
        _host(const ShadInputOTP(maxLength: 1, children: [])),
      );
      expect(probe.isListened, isFalse);
      probe.dispose();
    });
  });

  group('ShadSonner lifecycle', () {
    testWidgets('releases temporarily hidden toasts and their timers', (
      tester,
    ) async {
      const sonnerKey = ValueKey('sonner-under-test');
      await tester.pumpWidget(
        _host(
          const ShadSonner(
            key: sonnerKey,
            visibleToastsAmount: 1,
            child: SizedBox(),
          ),
        ),
      );
      final state = tester.state<ShadSonnerState>(find.byKey(sonnerKey));

      state.show(
        const ShadToast(
          title: Text('one'),
          duration: Duration(seconds: 30),
        ),
      );
      state.show(
        const ShadToast(
          title: Text('two'),
          duration: Duration(seconds: 30),
        ),
      );
      // Let the temporarily-hidden toast finish its forward animation.
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpWidget(const SizedBox());

      // A timer left behind by the hidden toast fails the test at teardown;
      // the dispose also has to reach the hidden list.
      expect(tester.takeException(), isNull);
    });
  });
}
