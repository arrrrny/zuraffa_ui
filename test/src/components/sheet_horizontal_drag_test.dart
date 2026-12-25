// A left/right sheet travels along its WIDTH: the dismiss drag must divide by
// the width and read the horizontal fling velocity, not the height and `dy`.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/zfa.dart';

void main() {
  testWidgets('a left sheet drag advances by dx / width', (tester) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = AnimationController(
      vsync: const TestVSync(),
      value: 0.5,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ShadApp(
        home: Builder(
          builder: (context) => ShadButton(
            onPressed: () {
              unawaited(
                showShadSheet<void>(
                  context: context,
                  side: ShadSheetSide.left,
                  builder: (_) => ShadSheet(
                    draggable: true,
                    animationController: controller,
                    child: const SizedBox(width: 400, height: 200),
                  ),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final sheet = find.byType(ShadSheet);
    final width = tester.getSize(find.byType(ShadDialog)).width;
    expect(width, greaterThan(0));

    final gesture = await tester.startGesture(
      tester.getTopLeft(sheet) + const Offset(50, 50),
    );
    // Cross the drag threshold first: the update that accepts the gesture is
    // the start, not a delta.
    await gesture.moveBy(const Offset(20, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(100, 0));
    await tester.pump();

    // A left sheet grows when dragged right: +100 logical pixels over its
    // WIDTH. The old math divided by the height (600 here), landing near
    // 0.667 instead of 0.75 for a 400-wide sheet.
    expect(controller.value, closeTo(0.5 + 100 / width, 0.05));
    expect(controller.value, greaterThan(0.5 + 100 / 600));

    await gesture.up();
    await tester.pumpAndSettle();
  });
}
