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
      // double the list once; the disposed entries are then removed and the
      // list must not keep growing.
      expect(state.registeredOTPs.length, lessThanOrEqualTo(8));

      // The registrations must still map onto the value space: type into the
      // first slot and the OTP result has to carry the character. A slot left
      // at an index >= maxLength renders but silently drops its input.
      await tester.enterText(find.byType(ShadInputOTPSlot).first, '7');
      await tester.pump();
      expect(state.result.value.startsWith('7'), isTrue);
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
      // Let the temporarily-hidden toast finish its forward animation. The
      // first pump primes the ticker (its start time is set on the first
      // tick), the second advances the clock past the animation.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final hidden = state.temporarilyHiddenToasts.single;
      final hiddenController = hidden.controller;
      // Hiding cancels the timer, so teardown cannot observe it: the
      // controller is the leak this test must discriminate on.
      expect(hidden.timer, isNull);

      await tester.pumpWidget(const SizedBox());

      // The unmount must dispose the hidden toast's controller. Using a
      // disposed AnimationController trips its debug assertion; a leaked one
      // still animates happily and the test would pass silently.
      expect(hiddenController.forward, throwsAssertionError);
      expect(tester.takeException(), isNull);
    });
  });

  group('ShadFormBuilderTimePicker lifecycle', () {
    const initialValue = ShadTimeOfDay(hour: 5, minute: 6, second: 7);

    Widget build({
      ShadTimePickerController? controller,
      bool? showHours,
      bool? showMinutes,
      bool? showSeconds,
    }) {
      return _host(
        ShadTimePickerFormField(
          controller: controller,
          showHours: showHours,
          showMinutes: showMinutes,
          showSeconds: showSeconds,
          initialValue: initialValue,
        ),
      );
    }

    ShadTimePickerController pickerController(WidgetTester tester) =>
        tester.widget<ShadTimePicker>(find.byType(ShadTimePicker)).controller!;

    testWidgets('disposes the internally created controller on unmount', (
      tester,
    ) async {
      await tester.pumpWidget(build());
      final internal = pickerController(tester);

      await tester.pumpWidget(const SizedBox());

      // A disposed ChangeNotifier rejects new listeners; a leaked one accepts
      // them silently, which is exactly the bug this test discriminates.
      expect(() => internal.addListener(() {}), throwsA(isA<FlutterError>()));
      expect(tester.takeException(), isNull);
    });

    testWidgets('swaps controllers both ways and never disposes the external '
        'one', (tester) async {
      final external = ShadTimePickerController(hour: 1, minute: 2, second: 3);

      // external -> internal: the old code left `_controller` null and the
      // `controller` getter crashed on `_controller!`.
      await tester.pumpWidget(build(controller: external));
      await tester.pumpWidget(build());
      final internal = pickerController(tester);

      // internal -> external: the internal controller is disposed.
      await tester.pumpWidget(build(controller: external));
      expect(() => internal.addListener(() {}), throwsA(isA<FlutterError>()));

      await tester.pumpWidget(const SizedBox());
      // Caller-owned controllers survive every swap and the unmount.
      expect(() => external.addListener(() {}), returnsNormally);
      expect(tester.takeException(), isNull);
      external.dispose();
    });

    testWidgets('keeps propagating edits after a controller swap', (
      tester,
    ) async {
      final external = ShadTimePickerController(hour: 1, minute: 2, second: 3);
      final changes = <ShadTimeOfDay?>[];

      Widget buildWith({ShadTimePickerController? controller}) => _host(
        ShadTimePickerFormField(
          controller: controller,
          initialValue: initialValue,
          onChanged: changes.add,
        ),
      );

      await tester.pumpWidget(buildWith(controller: external));
      // external -> internal: the descendant picker has to re-subscribe to
      // the new controller, otherwise edits mutate it with nobody listening.
      await tester.pumpWidget(buildWith());

      await tester.enterText(find.byType(ShadTimePickerField).first, '10');
      await tester.pump();

      expect(changes, isNotEmpty);
      expect(changes.last?.hour, 10);
      expect(tester.takeException(), isNull);
      external.dispose();
    });

    testWidgets('recreates the internal controller from the current value, '
        'normalized like initState', (tester) async {
      final external = ShadTimePickerController(hour: 1, minute: 2, second: 3);

      Widget buildWith({ShadTimePickerController? controller}) => _host(
        ShadTimePickerFormField(
          controller: controller,
          initialValue: initialValue,
          showSeconds: false,
        ),
      );

      await tester.pumpWidget(buildWith());
      await tester.enterText(find.byType(ShadTimePickerField).first, '11');
      await tester.pump();

      // Drop the internal controller and come back to it.
      await tester.pumpWidget(buildWith(controller: external));
      await tester.pumpWidget(buildWith());

      final internal = pickerController(tester);
      // The current value (11) wins over `initialValue` (5)...
      expect(internal.hour, 11);
      // ...and the hidden component is zeroed exactly as `initState` does.
      expect(internal.second, 0);
      expect(tester.takeException(), isNull);
      external.dispose();
    });

    testWidgets('post-frame callbacks leave the controller alone after '
        'unmount', (tester) async {
      await tester.pumpWidget(
        build(showHours: true, showMinutes: true, showSeconds: true),
      );
      final state = tester.state<ShadFormBuilderTimePickerState>(
        find.byType(ShadTimePickerFormField),
      );
      final controller = pickerController(tester);

      // Schedule the three post-frame callbacks exactly as a widget update
      // does, then unmount before the next frame runs them.
      state.didUpdateWidget(
        ShadTimePickerFormField(
          showHours: false,
          showMinutes: false,
          showSeconds: false,
        ),
      );
      await tester.pumpWidget(const SizedBox());

      expect(tester.takeException(), isNull);
      expect(controller.hour, initialValue.hour);
      expect(controller.minute, initialValue.minute);
      expect(controller.second, initialValue.second);
    });
  });
}
