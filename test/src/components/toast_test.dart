import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_ui/src/app.dart';
import 'package:zuraffa_ui/src/components/toast.dart';

void main() {
  // Helper method to create a test widget wrapped in ShadApp and Scaffold
  Widget createTestWidget(Widget child) {
    return ShadApp(home: Scaffold(body: child));
  }

  group('ShadToast', () {
    testWidgets('ShadToast matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const ShadToast(
            title: Text('Title'),
            description: Text('Description'),
            action: Icon(Icons.create),
            closeIconData: Icons.close,
          ),
        ),
      );

      expect(
        find.byType(ShadToast),
        matchesGoldenFile('goldens/toast.png'),
      );
    });
  });

  group('ShadToaster', () {
    late ShadToasterState toaster;

    Widget createToasterWidget() {
      return ShadApp(
        home: Scaffold(
          body: ShadToaster(
            child: Builder(
              builder: (context) {
                toaster = ShadToaster.of(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
    }

    testWidgets('unmounting during hide() animation does not throw', (
      tester,
    ) async {
      await tester.pumpWidget(createToasterWidget());
      toaster.show(const ShadToast(title: Text('A')));
      await tester.pump();

      var settled = false;
      Object? error;
      unawaited(
        toaster.hide().then<void>(
          (_) => settled = true,
          onError: (Object e) {
            error = e;
            settled = true;
          },
        ),
      );

      // Unmount while the exit animation is still running.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));

      expect(error, isNull);
      expect(settled, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('show() during hide() keeps the newly shown toast', (
      tester,
    ) async {
      await tester.pumpWidget(createToasterWidget());
      toaster.show(const ShadToast(title: Text('A')));
      await tester.pump();

      var settled = false;
      unawaited(toaster.hide().then<void>((_) => settled = true));
      toaster.show(const ShadToast(title: Text('B')));

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('B'), findsOneWidget);
      expect(settled, isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('hide() removes the toast after the exit animation', (
      tester,
    ) async {
      await tester.pumpWidget(createToasterWidget());
      toaster.show(const ShadToast(title: Text('A')));
      await tester.pump();

      unawaited(toaster.hide());
      await tester.pumpAndSettle();

      expect(find.text('A'), findsNothing);
    });

    testWidgets('hide() clears the toast when the exit animation restarts the '
        'controller', (tester) async {
      await tester.pumpWidget(createToasterWidget());
      // Differing in/out durations make ShadAnimate re-init the controller
      // when hide() swaps the effects in, cancelling the awaited ticker.
      toaster.show(
        const ShadToast(
          title: Text('A'),
          animateIn: [FadeEffect(duration: Duration(milliseconds: 100))],
          animateOut: [FadeEffect(duration: Duration(milliseconds: 400))],
        ),
      );
      await tester.pump();

      unawaited(toaster.hide());
      await tester.pumpAndSettle();

      expect(find.text('A'), findsNothing);
    });

    testWidgets('show() after unmount is a safe no-op', (tester) async {
      await tester.pumpWidget(createToasterWidget());
      await tester.pumpWidget(const SizedBox.shrink());

      expect(
        () => toaster.show(const ShadToast(title: Text('A'))),
        returnsNormally,
      );
    });
  });
}
