import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/zfa.dart';
// The certified barrel is the surface under test (it re-exports through
// zfa.dart, hence the analyzer's "unnecessary" hint).
// ignore: unnecessary_import
import 'package:zuraffa_ui/zuraffa_ui.dart';

// The desktop widget surface: the tab strip, command palette, tree view /
// sidebar, title bar / toolbar, split panes and the keyboard-accessible
// context menu. Every test drives the certified API from the package barrel.

Widget wrap(Widget child) => ShadApp(home: Center(child: child));

void main() {
  group('ZfaTabStrip', () {
    testWidgets('renders tabs, selects, closes and pins', (tester) async {
      Object? selected;
      Object? closed;
      (Object, bool)? pinned;
      await tester.pumpWidget(
        wrap(
          SizedBox(
            width: 500,
            child: ZfaTabStrip(
              selectedId: 'a',
              tabs: const [
                ZfaTabStripTab(id: 'a', label: Text('Alpha')),
                ZfaTabStripTab(id: 'b', label: Text('Beta'), closable: false),
              ],
              onSelected: (id) => selected = id,
              onClosed: (id) => closed = id,
              onPinnedChanged: (id, value) => pinned = (id, value),
            ),
          ),
        ),
      );

      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Beta'), findsOneWidget);

      await tester.tap(find.text('Beta'));
      // The tab also listens for double-taps, so the single tap resolves
      // after the double-tap timeout.
      await tester.pump(const Duration(milliseconds: 400));
      expect(selected, 'b');

      await tester.tap(find.byIcon(LucideIcons.x));
      await tester.pump(const Duration(milliseconds: 400));
      expect(closed, 'a');

      await tester.tap(find.text('Alpha'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('Alpha'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(pinned, ('a', true));
    });

    testWidgets('a drop on another tab reports the reorder', (tester) async {
      (int, int)? reordered;
      await tester.pumpWidget(
        wrap(
          SizedBox(
            width: 500,
            child: ZfaTabStrip(
              tabs: const [
                ZfaTabStripTab(id: 'a', label: Text('Alpha')),
                ZfaTabStripTab(id: 'b', label: Text('Beta')),
              ],
              onReordered: (from, to) => reordered = (from, to),
            ),
          ),
        ),
      );

      final target = tester.widget<DragTarget<int>>(
        find.byType(DragTarget<int>).at(1),
      );
      target.onAcceptWithDetails!(
        DragTargetDetails<int>(data: 0, offset: Offset.zero),
      );
      expect(reordered, (0, 1));
    });
  });

  group('ZfaCommandPalette', () {
    testWidgets('Cmd+K opens, filters and runs with Enter', (tester) async {
      ZfaCommand? chosen;
      await tester.pumpWidget(
        wrap(
          ZfaCommandPalette(
            autofocus: true,
            commands: const [
              ZfaCommand(id: 'open', label: 'Open file'),
              ZfaCommand(id: 'save', label: 'Save file'),
              ZfaCommand(id: 'close', label: 'Close window'),
            ],
            onSelected: (command) => chosen = command,
            child: const SizedBox(width: 200, height: 100),
          ),
        ),
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      expect(find.text('Open file'), findsOneWidget);
      expect(find.text('Save file'), findsOneWidget);

      await tester.enterText(find.byType(ShadInput), 'save');
      await tester.pump();

      expect(find.text('Save file'), findsOneWidget);
      expect(find.text('Open file'), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(chosen?.id, 'save');
    });

    testWidgets('arrow keys move the highlight before Enter', (tester) async {
      ZfaCommand? chosen;
      await tester.pumpWidget(
        wrap(
          ZfaCommandPalette(
            autofocus: true,
            commands: const [
              ZfaCommand(id: 'one', label: 'One'),
              ZfaCommand(id: 'two', label: 'Two'),
            ],
            onSelected: (command) => chosen = command,
            child: const SizedBox(width: 200, height: 100),
          ),
        ),
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(chosen?.id, 'two');
    });

    testWidgets('Escape closes the palette', (tester) async {
      await tester.pumpWidget(
        wrap(
          const ZfaCommandPalette(
            autofocus: true,
            commands: [ZfaCommand(id: 'one', label: 'One')],
            child: SizedBox(width: 200, height: 100),
          ),
        ),
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
      expect(find.text('One'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('One'), findsNothing);
    });
  });

  group('ZfaTreeView', () {
    const nodes = [
      ZfaTreeNode(
        id: 'root',
        label: Text('Root'),
        children: [
          ZfaTreeNode(id: 'child', label: Text('Child')),
        ],
      ),
    ];

    testWidgets('tapping a chevron expands and a row selects', (tester) async {
      Object? selected;
      await tester.pumpWidget(
        wrap(
          SizedBox(
            height: 300,
            child: ZfaTreeView(
              nodes: nodes,
              onSelected: (id) => selected = id,
            ),
          ),
        ),
      );

      expect(find.text('Child'), findsNothing);

      await tester.tap(find.byIcon(LucideIcons.chevronRight));
      await tester.pumpAndSettle();
      expect(find.text('Child'), findsOneWidget);

      await tester.tap(find.text('Child'));
      expect(selected, 'child');
    });

    testWidgets('arrow keys expand, descend and collapse', (tester) async {
      Object? selected;
      Set<Object>? expanded;
      await tester.pumpWidget(
        wrap(
          SizedBox(
            height: 300,
            child: ZfaTreeView(
              nodes: nodes,
              onSelected: (id) => selected = id,
              onExpandedChanged: (ids) => expanded = ids,
              autofocus: true,
            ),
          ),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(expanded, {'root'});
      expect(find.text('Child'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(selected, 'child');

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(expanded, isEmpty);
      expect(find.text('Child'), findsNothing);
    });

    testWidgets('arrow keys skip disabled nodes and never select them', (
      tester,
    ) async {
      Object? selected;
      await tester.pumpWidget(
        wrap(
          SizedBox(
            height: 300,
            child: ZfaTreeView(
              nodes: const [
                ZfaTreeNode(
                  id: 'root',
                  label: Text('Root'),
                  children: [
                    ZfaTreeNode(
                      id: 'off',
                      label: Text('Off'),
                      enabled: false,
                    ),
                    ZfaTreeNode(id: 'on', label: Text('On')),
                  ],
                ),
              ],
              expandedIds: const <Object>{'root'},
              onSelected: (id) => selected = id,
              autofocus: true,
            ),
          ),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();

      expect(selected, 'on');
    });

    testWidgets('a rebuild with an equal set keeps the chevron expansion', (
      tester,
    ) async {
      var rebuilds = 0;
      late StateSetter setState;
      await tester.pumpWidget(
        wrap(
          SizedBox(
            height: 300,
            child: StatefulBuilder(
              builder: (context, setter) {
                setState = setter;
                // A fresh set with the same (empty) contents on every
                // rebuild: identity differs, contents do not.
                return ZfaTreeView(
                  nodes: nodes,
                  expandedIds: Set<Object>.from(const <Object>{}),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(LucideIcons.chevronRight));
      await tester.pumpAndSettle();
      expect(find.text('Child'), findsOneWidget);

      setState(() => rebuilds++);
      await tester.pumpAndSettle();
      expect(rebuilds, 1);
      expect(find.text('Child'), findsOneWidget);
    });
  });

  group('ZfaTitleBar / ZfaToolbar', () {
    testWidgets('renders the title, toolbar and an enabled action', (
      tester,
    ) async {
      var tapped = 0;
      await tester.pumpWidget(
        wrap(
          SizedBox(
            width: 700,
            child: ZfaTitleBar(
              title: const Text('Zuraffa Browser'),
              subtitle: const Text('zuraffa.com'),
              toolbar: ZfaToolbar(
                items: [
                  ZfaToolbarItem(
                    icon: const Icon(LucideIcons.plus),
                    label: const Text('New tab'),
                    onPressed: () => tapped++,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Zuraffa Browser'), findsOneWidget);
      expect(find.text('zuraffa.com'), findsOneWidget);

      await tester.tap(find.text('New tab'));
      expect(tapped, 1);
    });
  });

  group('ZfaSidebar', () {
    testWidgets('collapses to the rail and reports the state', (tester) async {
      bool? collapsed;
      await tester.pumpWidget(
        wrap(
          SizedBox(
            height: 400,
            child: ZfaSidebar(
              onCollapsedChanged: (value) => collapsed = value,
              child: const Text('Navigation'),
            ),
          ),
        ),
      );

      expect(find.text('Navigation'), findsOneWidget);
      expect(tester.getSize(find.byType(ZfaSidebar)).width, 260);

      await tester.tap(find.byIcon(LucideIcons.panelLeftClose));
      await tester.pumpAndSettle();

      expect(collapsed, isTrue);
      expect(find.text('Navigation'), findsNothing);
      expect(tester.getSize(find.byType(ZfaSidebar)).width, 48);
    });
  });

  group('ZfaSplitPane', () {
    testWidgets('a pixel-locked pane keeps its exact extent', (tester) async {
      await tester.pumpWidget(
        wrap(
          const SizedBox(
            width: 600,
            height: 400,
            child: ZfaSplitPane(
              panels: [
                ZfaSplitPanePanel(
                  id: 'main',
                  defaultSize: 0.7,
                  child: Text('main'),
                ),
                ZfaSplitPanePanel(
                  id: 'inspector',
                  defaultSize: 0.3,
                  pixelSize: 180,
                  child: Text('inspector'),
                ),
              ],
            ),
          ),
        ),
      );

      final panels = find.byType(ShadResizablePanel);
      expect(tester.getSize(panels.at(1)).width, 180);
      expect(tester.getSize(panels.at(0)).width, greaterThan(300));
    });

    testWidgets('a collapsible pane collapses on a divider double-tap', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const SizedBox(
            width: 600,
            height: 400,
            child: ZfaSplitPane(
              panels: [
                ZfaSplitPanePanel(
                  id: 'main',
                  defaultSize: 0.7,
                  child: Text('main'),
                ),
                ZfaSplitPanePanel(
                  id: 'inspector',
                  defaultSize: 0.3,
                  collapsible: true,
                  child: Text('inspector'),
                ),
              ],
            ),
          ),
        ),
      );

      final panels = find.byType(ShadResizablePanel);
      expect(tester.getSize(panels.at(1)).width, greaterThan(0));

      // The divider sits between the two panes; double-tap it.
      final divider = find.byWidgetPredicate(
        (widget) => widget is GestureDetector && widget.onDoubleTap != null,
      );
      await tester.tap(divider);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(divider);
      await tester.pumpAndSettle();

      expect(find.text('inspector'), findsNothing);
    });
  });

  group('ZfaContextMenuSurface', () {
    testWidgets('arrow keys move the highlight and a shortcut fires', (
      tester,
    ) async {
      var pressed = 0;
      await tester.pumpWidget(
        wrap(
          ZfaContextMenuSurface(
            items: [
              ZfaContextMenuEntry(
                shortcut: const SingleActivator(
                  LogicalKeyboardKey.keyC,
                  meta: true,
                ),
                onPressed: () => pressed++,
                child: const Text('Copy'),
              ),
              ZfaContextMenuEntry(
                onPressed: () => pressed++,
                child: const Text('Paste'),
              ),
            ],
            visible: true,
            child: const SizedBox(width: 200, height: 100),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('⌘C'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pump();

      expect(pressed, 1);
    });

    testWidgets('keyboard navigation survives a close and reopen', (
      tester,
    ) async {
      var pressed = 0;
      var visible = true;
      late StateSetter setState;
      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setter) {
              setState = setter;
              return ZfaContextMenuSurface(
                visible: visible,
                items: [
                  ZfaContextMenuEntry(
                    shortcut: const SingleActivator(
                      LogicalKeyboardKey.keyC,
                      meta: true,
                    ),
                    onPressed: () => pressed++,
                    child: const Text('Copy'),
                  ),
                ],
                child: const SizedBox(width: 200, height: 100),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> pressShortcut() async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await tester.pump();
      }

      await pressShortcut();
      expect(pressed, 1);

      setState(() => visible = false);
      await tester.pumpAndSettle();
      setState(() => visible = true);
      await tester.pumpAndSettle();

      await pressShortcut();
      expect(pressed, 2);
    });

    testWidgets('right-click opens the menu and shows its entries', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const ZfaContextMenuSurface(
            items: [ZfaContextMenuEntry(child: Text('Run File'))],
            child: Text('Target'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tapAt(tester.getCenter(find.text('Target')), buttons: 2);
      await tester.pumpAndSettle();

      expect(find.text('Run File'), findsOneWidget);
    });

    testWidgets('explicit visible true/false drives the menu', (tester) async {
      var visible = true;
      late StateSetter setState;
      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setter) {
              setState = setter;
              return ZfaContextMenuSurface(
                visible: visible,
                items: const [ZfaContextMenuEntry(child: Text('Run File'))],
                child: const SizedBox(width: 200, height: 100),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Run File'), findsOneWidget);

      setState(() => visible = false);
      await tester.pumpAndSettle();

      expect(find.text('Run File'), findsNothing);
    });
  });

  group('issue 486 regressions', () {
    const treeNodes = [
      ZfaTreeNode(
        id: 'root',
        label: Text('Root'),
        children: [ZfaTreeNode(id: 'child', label: Text('Child'))],
      ),
    ];

    testWidgets('ZfaSidebar border is directional: end edge in RTL', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              height: 400,
              child: ZfaSidebar(child: Text('Navigation')),
            ),
          ),
        ),
      );

      final container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      final decoration = container.decoration;
      expect(decoration, isA<BoxDecoration>());
      final border = (decoration! as BoxDecoration).border;
      expect(border, isA<BorderDirectional>());
      final directional = border! as BorderDirectional;
      expect(directional.end, isNotNull);
      expect(directional.start, BorderSide.none);
    });

    testWidgets('ZfaTabStrip drop highlight is on the start edge in RTL', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              width: 500,
              child: ZfaTabStrip(
                tabs: [
                  ZfaTabStripTab(id: 'a', label: Text('Alpha')),
                  ZfaTabStripTab(id: 'b', label: Text('Beta')),
                ],
              ),
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Alpha')),
      );
      await gesture.moveBy(const Offset(30, 0));
      await tester.pump();
      await gesture.moveBy(const Offset(120, 0));
      await tester.pump();
      await gesture.moveTo(tester.getCenter(find.text('Beta')));
      await tester.pump();

      DecoratedBox? highlighted;
      for (final element
          in find
              .ancestor(
                of: find.text('Beta'),
                matching: find.byType(DecoratedBox),
              )
              .evaluate()) {
        final candidate = element.widget as DecoratedBox;
        final decoration = candidate.decoration;
        if (decoration is BoxDecoration && decoration.border != null) {
          highlighted = candidate;
        }
      }
      expect(
        highlighted,
        isNotNull,
        reason: 'no drag highlight on the target tab',
      );
      final border = (highlighted!.decoration as BoxDecoration).border;
      expect(border, isA<BorderDirectional>());
      final directional = border! as BorderDirectional;
      expect(directional.start, isNotNull);
      expect(directional.end, BorderSide.none);

      await gesture.up();
    });

    testWidgets(
      'ZfaTreeView chevron rotation is instant when animations are disabled',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            const MediaQuery(
              data: MediaQueryData(disableAnimations: true),
              child: SizedBox(
                height: 300,
                child: ZfaTreeView(nodes: treeNodes),
              ),
            ),
          ),
        );

        final rotation = tester.widget<AnimatedRotation>(
          find.byType(AnimatedRotation),
        );
        expect(rotation.duration, Duration.zero);
      },
    );

    testWidgets('ZfaTreeView chevron rotation animates at 120ms by default', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const SizedBox(
            height: 300,
            child: ZfaTreeView(nodes: treeNodes),
          ),
        ),
      );

      final rotation = tester.widget<AnimatedRotation>(
        find.byType(AnimatedRotation),
      );
      expect(rotation.duration, const Duration(milliseconds: 120));
    });

    testWidgets('ZfaSidebar AnimatedContainer is instant when animations are '
        'disabled', (tester) async {
      await tester.pumpWidget(
        wrap(
          const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: SizedBox(
              height: 400,
              child: ZfaSidebar(child: Text('Navigation')),
            ),
          ),
        ),
      );

      final container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect(container.duration, Duration.zero);
    });

    testWidgets('ZfaSidebar AnimatedContainer animates at 150ms by default', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const SizedBox(
            height: 400,
            child: ZfaSidebar(child: Text('Navigation')),
          ),
        ),
      );

      final container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect(container.duration, const Duration(milliseconds: 150));
    });

    testWidgets('ZfaCommandPalette opens on Ctrl+K as well as Cmd+K', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          ZfaCommandPalette(
            autofocus: true,
            commands: const [ZfaCommand(id: 'one', label: 'One')],
            child: const SizedBox(width: 200, height: 100),
          ),
        ),
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(find.text('One'), findsOneWidget);
    });

    testWidgets(
      'mounting the palette, strip shortcuts and tree together does not '
      'autofocus by default',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ZfaCommandPalette(
                  commands: [ZfaCommand(id: 'one', label: 'One')],
                  child: SizedBox(width: 200, height: 100),
                ),
                ZfaTabStripShortcuts(
                  onClose: () {},
                  onNext: () {},
                  onPrevious: () {},
                  child: const Text('tabs'),
                ),
                const SizedBox(
                  height: 300,
                  child: ZfaTreeView(nodes: treeNodes),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        // With the new defaults none of the three autofocuses, so the
        // primary focus stays the root focus scope rather than a widget
        // focus node owned by one of them.
        expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
      },
    );
  });
}
