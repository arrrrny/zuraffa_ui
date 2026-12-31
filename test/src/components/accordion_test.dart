import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_ui/src/app.dart';
import 'package:zuraffa_ui/src/components/accordion.dart';

void main() {
  /// Wraps a widget with necessary providers and material app structure for
  /// testing.
  Widget createTestWidget(Widget child) {
    return ShadApp(
      home: Scaffold(
        body: child,
      ),
    );
  }

  /// The item's title underline tracks its focusNode (`hovered ===
  /// focusNode.hasFocus`), so it is the observable for focus tracking.
  bool hasUnderlineTitle(WidgetTester tester) => find
      .descendant(
        of: find.byType(ShadAccordionItem<String>),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DefaultTextStyle &&
              widget.style.decoration == TextDecoration.underline,
        ),
      )
      .evaluate()
      .isNotEmpty;

  group('ShadAccordion', () {
    testWidgets('renders single variant correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadAccordion<String>(
            initialValue: 'item1',
            children: const [
              ShadAccordionItem(
                value: 'item1',
                title: Text('Item 1'),
                child: Text('Content 1'),
              ),
              ShadAccordionItem(
                value: 'item2',
                title: Text('Item 2'),
                child: Text('Content 2'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check initial state
      expect(find.text('Item 1'), findsOneWidget);
      expect(find.text('Content 1'), findsOneWidget);
      expect(find.text('Content 2'), findsNothing);

      // Tap to collapse
      await tester.tap(find.text('Item 1'));
      await tester.pumpAndSettle();
      expect(find.text('Content 1'), findsNothing);

      // Tap second item
      await tester.tap(find.text('Item 2'));
      await tester.pumpAndSettle();
      expect(find.text('Content 2'), findsOneWidget);
    });

    testWidgets('renders multiple variant correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadAccordion.multiple(
            initialValue: const ['item1'],
            children: const [
              ShadAccordionItem(
                value: 'item1',
                title: Text('Item 1'),
                child: Text('Content 1'),
              ),
              ShadAccordionItem(
                value: 'item2',
                title: Text('Item 2'),
                child: Text('Content 2'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check initial state
      expect(find.text('Item 1'), findsOneWidget);
      expect(find.text('Content 1'), findsOneWidget);
      expect(find.text('Content 2'), findsNothing);

      // Expand second item
      await tester.tap(find.text('Item 2'));
      await tester.pumpAndSettle();
      expect(find.text('Content 1'), findsOneWidget);
      expect(find.text('Content 2'), findsOneWidget);

      // Collapse first item
      await tester.tap(find.text('Item 1'));
      await tester.pumpAndSettle();
      expect(find.text('Content 1'), findsNothing);
      expect(find.text('Content 2'), findsOneWidget);
    });

    /// Tests that custom styles are applied correctly to the accordion item.
    testWidgets('applies custom styles correctly', (WidgetTester tester) async {
      const customPadding = EdgeInsets.all(20);
      const customColor = Colors.red;

      await tester.pumpWidget(
        createTestWidget(
          ShadAccordion<String>(
            children: const [
              ShadAccordionItem(
                value: 'item1',
                title: Text('Item 1'),
                padding: customPadding,
                icon: Icon(Icons.star, color: customColor),
                titleStyle: TextStyle(fontSize: 20),
                child: Text('Content 1'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Find the ShadAccordionItem
      final itemFinder = find.byType(ShadAccordionItem<String>);
      expect(itemFinder, findsOneWidget);

      // Check padding - look for the Padding widget that wraps the Row
      final paddingFinder = find.descendant(
        of: itemFinder,
        matching: find.byWidgetPredicate(
          (widget) => widget is Padding && widget.padding == customPadding,
        ),
      );
      expect(
        paddingFinder,
        findsOneWidget,
        reason: 'Should find Padding with custom padding',
      );
      final padding = tester.widget<Padding>(paddingFinder);
      expect(padding.padding, customPadding);

      // Check icon color
      final iconFinder = find.descendant(
        of: itemFinder,
        matching: find.byType(Icon),
      );
      expect(iconFinder, findsOneWidget, reason: 'Should find the custom Icon');
      final icon = tester.widget<Icon>(iconFinder);
      expect(icon.color, customColor);

      // Check title style
      final defaultTextStyleFinder = find.descendant(
        of: itemFinder,
        matching: find.byWidgetPredicate(
          (widget) => widget is DefaultTextStyle && widget.style.fontSize == 20,
        ),
      );
      expect(
        defaultTextStyleFinder,
        findsOneWidget,
        reason: 'Should find DefaultTextStyle with fontSize 20',
      );
    });

    /// Tests the hover effect on the title, ensuring underline appears when
    /// hovered.
    testWidgets('handles hover effect correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadAccordion<String>(
            children: const [
              ShadAccordionItem(
                value: 'item1',
                title: Text('Item 1'),
                underlineTitleOnHover: true,
                child: Text('Content 1'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Find the ShadAccordionItem
      final itemFinder = find.byType(ShadAccordionItem<String>);
      expect(itemFinder, findsOneWidget);

      // Initial state - no underline
      final textStyleFinder = find.descendant(
        of: itemFinder,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DefaultTextStyle &&
              widget.child is Text &&
              (widget.child as Text).data == 'Item 1',
        ),
      );
      expect(
        textStyleFinder,
        findsOneWidget,
        reason: 'Should find DefaultTextStyle wrapping title',
      );
      final initialTextStyle = tester.widget<DefaultTextStyle>(textStyleFinder);
      expect(
        initialTextStyle.style.decoration,
        TextDecoration.none,
        reason: 'No underline initially',
      );

      // Simulate hover by entering pointer
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await tester.pump();
      await gesture.moveTo(tester.getCenter(find.text('Item 1')));
      await tester.pumpAndSettle();

      final hoverTextStyle = tester.widget<DefaultTextStyle>(textStyleFinder);
      expect(
        hoverTextStyle.style.decoration,
        TextDecoration.underline,
        reason: 'Underline should appear on hover',
      );

      // Exit hover
      await gesture.moveTo(Offset.infinite);
      await tester.pumpAndSettle();
      final exitTextStyle = tester.widget<DefaultTextStyle>(textStyleFinder);
      expect(
        exitTextStyle.style.decoration,
        TextDecoration.none,
        reason: 'Underline should disappear after hover',
      );
    });

    testWidgets('ShadAccordion matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadAccordion<String>(
            children: List.generate(2, (index) {
              return ShadAccordionItem(
                value: 'item$index',
                title: Text('Item $index'),
                child: Text('Content $index'),
              );
            }),
          ),
        ),
      );

      expect(
        find.byType(ShadAccordion<String>),
        matchesGoldenFile('goldens/accordion.png'),
      );
    });

    /// Regression #520: `didUpdateWidget` never handled an external -> external
    /// `focusNode` swap, so the item kept listening on the old node and never
    /// attached to the new one. The title underline tracks the item's
    /// `focusNode.hasFocus`, which makes the leak observable. The current node
    /// is focused after every swap (a detached old node cannot be refocused),
    /// so the swap cycle pins the listener to the live `focusNode`.
    testWidgets(
      'tracks focus across repeated external focusNode swaps (regression #520)',
      (WidgetTester tester) async {
        final nodeA = FocusNode();
        final nodeB = FocusNode();
        final nodeC = FocusNode();
        addTearDown(nodeA.dispose);
        addTearDown(nodeB.dispose);
        addTearDown(nodeC.dispose);

        Widget build(FocusNode focusNode) => createTestWidget(
          ShadAccordion<String>(
            children: [
              ShadAccordionItem<String>(
                value: 'item1',
                title: const Text('Item 1'),
                focusNode: focusNode,
                child: const Text('Content 1'),
              ),
            ],
          ),
        );

        Future<void> swapAndFocus(FocusNode target) async {
          await tester.pumpWidget(build(target));
          await tester.pumpAndSettle();
          target.requestFocus();
          await tester.pumpAndSettle();
          expect(target.hasFocus, isTrue);
          expect(
            hasUnderlineTitle(tester),
            isTrue,
            reason:
                'focus on the current focusNode must be tracked '
                'after an external swap',
          );
        }

        await tester.pumpWidget(build(nodeA));
        await tester.pumpAndSettle();
        expect(
          hasUnderlineTitle(tester),
          isFalse,
          reason: 'unfocused item shows no title underline',
        );

        await swapAndFocus(nodeB); // A -> B
        await swapAndFocus(nodeC); // B -> C
        await swapAndFocus(nodeB); // C -> B
      },
    );

    /// Negative control for the same fix: swapping in the identical node
    /// instance must not disturb focus tracking (the `!=` guard must hold).
    testWidgets(
      'swapping the identical focusNode keeps focus tracking (#520 guard)',
      (WidgetTester tester) async {
        final node = FocusNode();
        addTearDown(node.dispose);

        Widget build() => createTestWidget(
          ShadAccordion<String>(
            children: [
              ShadAccordionItem<String>(
                value: 'item1',
                title: const Text('Item 1'),
                focusNode: node,
                child: const Text('Content 1'),
              ),
            ],
          ),
        );

        await tester.pumpWidget(build());
        await tester.pumpAndSettle();
        node.requestFocus();
        await tester.pumpAndSettle();
        expect(node.hasFocus, isTrue);
        expect(hasUnderlineTitle(tester), isTrue);

        await tester.pumpWidget(build());
        await tester.pumpAndSettle();
        expect(
          hasUnderlineTitle(tester),
          isTrue,
          reason: 'rebuilding with the same node must not drop the listener',
        );

        node.unfocus();
        await tester.pumpAndSettle();
        expect(node.hasFocus, isFalse);
        expect(hasUnderlineTitle(tester), isFalse);
      },
    );
  });
}
