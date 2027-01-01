import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_ui/src/app.dart';
import 'package:zuraffa_ui/src/components/context_menu.dart';

void main() {
  // Helper method to create a test widget wrapped in ShadApp and Scaffold
  Widget createTestWidget(Widget child) {
    return ShadApp(home: Scaffold(body: child));
  }

  group('ShadContextMenuRegion tapEnabled', () {
    Widget buildRegion({
      ShadContextMenuController? controller,
      bool? tapEnabled,
    }) {
      return ShadApp(
        home: Scaffold(
          body: ShadContextMenuRegion(
            controller: controller,
            tapEnabled: tapEnabled,
            items: const [ShadContextMenuItem(child: Text('Item'))],
            child: const SizedBox(width: 200, height: 200, key: Key('target')),
          ),
        ),
      );
    }

    testWidgets(
      'tap opens menu by default on mobile platforms',
      (tester) async {
        final controller = ShadContextMenuController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(buildRegion(controller: controller));
        await tester.pumpAndSettle();

        expect(controller.isOpen, false);
        await tester.tap(
          find.byKey(const Key('target')),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
        expect(controller.isOpen, true);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );

    testWidgets(
      'tap does not open menu by default on desktop platforms',
      (tester) async {
        final controller = ShadContextMenuController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(buildRegion(controller: controller));
        await tester.pumpAndSettle();

        expect(controller.isOpen, false);
        await tester.tap(
          find.byKey(const Key('target')),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
        expect(controller.isOpen, false);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.linux,
        TargetPlatform.windows,
      }),
    );

    testWidgets(
      'tapEnabled: true opens menu on desktop',
      (tester) async {
        final controller = ShadContextMenuController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          buildRegion(controller: controller, tapEnabled: true),
        );
        await tester.pumpAndSettle();

        expect(controller.isOpen, false);
        await tester.tap(
          find.byKey(const Key('target')),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
        expect(controller.isOpen, true);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.linux,
        TargetPlatform.windows,
      }),
    );

    testWidgets(
      'tapEnabled: false prevents tap from opening menu on mobile',
      (tester) async {
        final controller = ShadContextMenuController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          buildRegion(controller: controller, tapEnabled: false),
        );
        await tester.pumpAndSettle();

        expect(controller.isOpen, false);
        await tester.tap(
          find.byKey(const Key('target')),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
        expect(controller.isOpen, false);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );

    group('ShadContextMenu', () {
      testWidgets('ShadContextMenu matches goldens', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            ShadContextMenuRegion(
              constraints: const BoxConstraints(minWidth: 300),
              items: [
                const ShadContextMenuItem.inset(
                  child: Text('Back'),
                ),
                const ShadContextMenuItem.inset(
                  enabled: false,
                  child: Text('Forward'),
                ),
                const ShadContextMenuItem.inset(
                  child: Text('Reload'),
                ),
                const ShadContextMenuItem.inset(
                  trailing: Icon(LucideIcons.chevronRight),
                  items: [
                    ShadContextMenuItem(
                      child: Text('Save Page As...'),
                    ),
                    ShadContextMenuItem(
                      child: Text('Create Shortcut...'),
                    ),
                    ShadContextMenuItem(
                      child: Text('Name Window...'),
                    ),
                    ShadContextMenuItem(
                      child: Text('Developer Tools'),
                    ),
                  ],
                  child: Text('More Tools'),
                ),
                const ShadContextMenuItem(
                  leading: Icon(LucideIcons.check),
                  child: Text('Show Bookmarks Bar'),
                ),
                const ShadContextMenuItem.inset(child: Text('Show Full URLs')),
                const Padding(
                  padding: EdgeInsets.fromLTRB(36, 8, 8, 8),
                  child: Text('People'),
                ),
                ShadContextMenuItem(
                  leading: SizedBox.square(
                    dimension: 16,
                    child: Center(
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  child: const Text('Pedro Duarte'),
                ),
                const ShadContextMenuItem.inset(child: Text('Colm Tuite')),
              ],
              child: Container(
                width: 300,
                height: 200,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.red),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('Right click here'),
              ),
            ),
          ),
        );

        expect(
          find.byType(ShadContextMenuRegion),
          matchesGoldenFile('goldens/context_menu_region.png'),
        );
      });

      // Regression test for #728.
      testWidgets('opening another menu closes the open one', (tester) async {
        final controllerA = ShadContextMenuController();
        final controllerB = ShadContextMenuController();
        addTearDown(controllerA.dispose);
        addTearDown(controllerB.dispose);

        Widget menu(String label, ShadContextMenuController controller) {
          return ShadContextMenu(
            controller: controller,
            items: [ShadContextMenuItem(child: Text('$label item'))],
            child: GestureDetector(
              onTap: controller.toggle,
              child: Text(label),
            ),
          );
        }

        await tester.pumpWidget(
          createTestWidget(
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 200,
                children: [menu('A', controllerA), menu('B', controllerB)],
              ),
            ),
          ),
        );

        await tester.tap(find.text('A'));
        await tester.pumpAndSettle();
        expect(find.text('A item'), findsOneWidget);

        await tester.tap(find.text('B'));
        await tester.pumpAndSettle();
        expect(find.text('B item'), findsOneWidget);
        expect(find.text('A item'), findsNothing);
      });

      testWidgets('tapping a submenu item keeps the parent menu open', (
        tester,
      ) async {
        final controller = ShadContextMenuController(isOpen: true);
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          createTestWidget(
            Center(
              child: ShadContextMenu(
                controller: controller,
                items: const [
                  ShadContextMenuItem(
                    items: [
                      ShadContextMenuItem(
                        closeOnTap: false,
                        child: Text('Sub item'),
                      ),
                    ],
                    child: Text('More'),
                  ),
                ],
                child: const Text('Trigger'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final gesture = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        addTearDown(gesture.removePointer);
        await gesture.addPointer(location: Offset.zero);
        await gesture.moveTo(tester.getCenter(find.text('More')));
        await tester.pumpAndSettle();
        expect(find.text('Sub item'), findsOneWidget);

        await gesture.moveTo(tester.getCenter(find.text('Sub item')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sub item'));
        await tester.pumpAndSettle();
        expect(controller.isOpen, true);
        expect(find.text('More'), findsOneWidget);
      });
    });
  });

  group('ShadContextMenu #522 regression', () {
    Widget regressionMenu({
      ShadContextMenuController? controller,
      bool? visible,
      List<Widget> items = const [],
      Widget? child,
    }) {
      return createTestWidget(
        ShadContextMenu(
          controller: controller,
          visible: visible,
          items: items,
          child:
              child ??
              const SizedBox(width: 120, height: 80, key: Key('target')),
        ),
      );
    }

    testWidgets(
      'bug1: arrowDown with all items disabled does not focus an item',
      (tester) async {
        final controller = ShadContextMenuController(isOpen: true);
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          regressionMenu(
            controller: controller,
            items: [
              const ShadContextMenuItem(
                enabled: false,
                child: Text('Disabled A'),
              ),
              const ShadContextMenuItem(
                enabled: false,
                child: Text('Disabled B'),
              ),
              const ShadContextMenuItem(
                enabled: false,
                child: Text('Disabled C'),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        final menuFocus = FocusManager.instance.primaryFocus;
        expect(
          menuFocus,
          isNotNull,
          reason: 'the open menu should hold focus for keyboard navigation',
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();

        expect(
          FocusManager.instance.primaryFocus,
          same(menuFocus),
          reason:
              'with every item disabled the highlight must not move onto a '
              'disabled item (issue #522)',
        );
      },
    );

    testWidgets(
      'control: arrowDown skips disabled items and lands on enabled ones',
      (tester) async {
        final activated = <String>[];
        ShadContextMenuItem item(
          String label, {
          bool enabled = true,
          bool closeOnTap = false,
        }) => ShadContextMenuItem(
          enabled: enabled,
          closeOnTap: closeOnTap,
          onPressed: () => activated.add(label),
          child: Text(label),
        );

        final controller = ShadContextMenuController(isOpen: true);
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          regressionMenu(
            controller: controller,
            items: [item('A'), item('B', enabled: false), item('C')],
          ),
        );
        await tester.pumpAndSettle();

        final menuFocus = FocusManager.instance.primaryFocus;
        expect(menuFocus, isNotNull);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(FocusManager.instance.primaryFocus, isNot(same(menuFocus)));
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(activated, [
          'A',
        ], reason: 'first arrowDown lands on A (skips B)');

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(activated, [
          'A',
          'C',
        ], reason: 'second arrowDown skips B and lands on C');
      },
    );

    testWidgets(
      'bug2: _highlighted is clamped when the items list shrinks',
      (tester) async {
        var lastActivated = -1;
        ShadContextMenuItem item(int i, {VoidCallback? onPressed}) =>
            ShadContextMenuItem(
              key: ValueKey('item$i'),
              onPressed: onPressed,
              child: Text('Item $i'),
            );

        final controller = ShadContextMenuController(isOpen: true);
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          regressionMenu(
            controller: controller,
            items: [item(0), item(1), item(2), item(3), item(4)],
          ),
        );
        await tester.pumpAndSettle();

        // move the highlight to the last item (index 4) from -1: five steps
        for (var i = 0; i < 5; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
        }

        // shrink to two items; the stale index 4 must clamp to index 1
        await tester.pumpWidget(
          regressionMenu(
            controller: controller,
            items: [
              item(0),
              item(1, onPressed: () => lastActivated = 1),
            ],
          ),
        );
        await tester.pumpAndSettle();

        // Enter activates the clamped item, not the stale index 4
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();

        expect(
          lastActivated,
          1,
          reason:
              'after shrink the highlight must be clamped to the last '
              'valid index so Enter still activates it (issue #522)',
        );
      },
    );

    testWidgets(
      'bug3: returning to internal after an external controller took over '
      'does not resurrect the disposed internal controller',
      (tester) async {
        final external = ShadContextMenuController();
        addTearDown(external.dispose);

        // 1. internal controller (none passed), open via visible:true
        await tester.pumpWidget(
          regressionMenu(
            visible: true,
            items: const [ShadContextMenuItem(child: Text('Item'))],
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Item'),
          findsOneWidget,
          reason: 'internal menu should be open',
        );

        // 2. switch to an external controller (internal->external transition);
        //    the external controller starts closed, so the menu closes
        await tester.pumpWidget(
          regressionMenu(
            controller: external,
            items: const [ShadContextMenuItem(child: Text('Item'))],
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Item'),
          findsNothing,
          reason: 'external controller is closed -> menu closed',
        );

        // 3. back to internal (external->internal); visible null so
        // didUpdateWidget does not force-setOpen and mask a stale controller
        await tester.pumpWidget(
          regressionMenu(
            items: const [ShadContextMenuItem(child: Text('Item'))],
          ),
        );
        await tester.pumpAndSettle();

        // fixed: the internal controller was disposed+nulled on the
        // internal->external transition, so a fresh internal controller
        // (closed) is used -> menu closed; unfixed: the stale internal
        // controller (still open) is resurrected -> menu open
        expect(
          find.text('Item'),
          findsNothing,
          reason:
              'after an external controller took over, returning to internal '
              'must not reuse the disposed internal controller (issue #522)',
        );
      },
    );
  });
}
