// MediaQuery.disableAnimations is honored uniformly by the overlays and
// toasts: the transitions still happen, they just take no time.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/zfa.dart';

/// Turns the platform's "reduce motion" accessibility flag on for one test.
void reduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

void main() {
  testWidgets('a dialog route has no transition duration', (tester) async {
    reduceMotion(tester);
    Duration? transition;
    await tester.pumpWidget(
      ShadApp(
        home: Builder(
          builder: (context) => ShadButton(
            onPressed: () => showShadDialog<void>(
              context: context,
              builder: (dialogContext) {
                transition = ModalRoute.of(dialogContext)!.transitionDuration;
                return const Text('dialog');
              },
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pump();

    expect(find.text('dialog'), findsOneWidget);
    expect(transition, Duration.zero);
  });

  testWidgets('a sheet route has no transition duration', (tester) async {
    reduceMotion(tester);
    Duration? transition;
    await tester.pumpWidget(
      ShadApp(
        home: Builder(
          builder: (context) => ShadButton(
            onPressed: () => showShadSheet<void>(
              context: context,
              builder: (sheetContext) {
                transition = ModalRoute.of(sheetContext)!.transitionDuration;
                return const ShadSheet(child: Text('sheet'));
              },
            ),
            child: const Text('open sheet'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open sheet'));
    await tester.pump();

    expect(find.text('sheet'), findsOneWidget);
    expect(transition, Duration.zero);
  });

  testWidgets('a popover jumps open without animating', (tester) async {
    reduceMotion(tester);
    final controller = ShadPopoverController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      ShadApp(
        home: Center(
          child: ShadPopover(
            controller: controller,
            popover: (_) => const Text('menu'),
            child: ShadButton(
              onPressed: controller.show,
              child: const Text('trigger'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('trigger'));
    await tester.pump();
    await tester.pump();

    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a toast appears without animating', (tester) async {
    reduceMotion(tester);
    await tester.pumpWidget(
      ShadApp(
        home: Builder(
          builder: (context) => ShadButton(
            onPressed: () =>
                ShadToaster.of(context)
                    .show(const ShadToast(title: Text('saved'))),
            child: const Text('toast'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('toast'));
    await tester.pump();
    await tester.pump();

    expect(find.text('saved'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a sonner toast appears without animating', (tester) async {
    reduceMotion(tester);
    await tester.pumpWidget(
      ShadApp(
        home: Builder(
          builder: (context) => ShadButton(
            onPressed: () =>
                ShadSonner.of(context)
                    .show(const ShadToast(title: Text('ping'))),
            child: const Text('sonner'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('sonner'));
    await tester.pump();
    await tester.pump();

    expect(find.text('ping'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
