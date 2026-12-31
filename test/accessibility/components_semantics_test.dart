import 'dart:ui' show Tristate;
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_ui/zfa.dart';

/// Wraps a widget with the providers every component under test needs.
Widget harness(Widget child) => ShadApp(home: Scaffold(body: child));

void main() {
  group(
    'base components Semantics coverage (issue #527)',
    () {
      testWidgets(
        'ShadDialog: the default close button is labeled, is a button, '
        'and its tap target is >= 36 logical px',
        (WidgetTester tester) async {
          final handle = tester.ensureSemantics();

          await tester.pumpWidget(
            harness(
              ShadDialog(
                title: const Text('Delete item'),
                description: const Text('This cannot be undone.'),
                actions: [
                  TextButton(
                    onPressed: () {},
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
          );
          await tester.pumpAndSettle();

          // The default close button must speak the localized close label and
          // expose the button semantics flag.
          expect(
            find.bySemanticsLabel('Close'),
            findsOneWidget,
            reason: 'the default close button needs a semantic label',
          );
          final close = tester.getSemantics(find.bySemanticsLabel('Close'));
          expect(
            close.getSemanticsData().flagsCollection.isButton,
            isTrue,
            reason: 'the close button must expose SemanticsFlag.isButton',
          );

          // The tap target must be at least 36x36 logical px (44 on touch).
          final size = tester.getSize(find.bySemanticsLabel('Close'));
          expect(
            size.width,
            greaterThanOrEqualTo(36),
            reason: 'close button tap target width ${size.width} < 36',
          );
          expect(
            size.height,
            greaterThanOrEqualTo(36),
            reason: 'close button tap target height ${size.height} < 36',
          );

          await expectLater(
            tester,
            meetsGuideline(labeledTapTargetGuideline),
            reason: 'ShadDialog: labelled tap targets',
          );
          handle.dispose();
        },
      );

      testWidgets(
        'ShadSheet: the default close button is labeled and the surface '
        'meets the labelled tap-target guideline',
        (WidgetTester tester) async {
          final handle = tester.ensureSemantics();

          await tester.pumpWidget(
            harness(
              const ShadSheet(
                title: Text('Sheet title'),
                child: Text('Sheet body'),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            find.bySemanticsLabel('Close'),
            findsOneWidget,
            reason: 'the sheet close button needs a semantic label',
          );
          await expectLater(
            tester,
            meetsGuideline(labeledTapTargetGuideline),
            reason: 'ShadSheet: labelled tap targets',
          );
          handle.dispose();
        },
      );

      testWidgets(
        'ShadSelect: the trigger speaks the selected value and the surface '
        'meets the labelled tap-target guideline',
        (WidgetTester tester) async {
          final handle = tester.ensureSemantics();

          await tester.pumpWidget(
            harness(
              ShadSelect<String>(
                placeholder: const Text('Pick a fruit'),
                options: const [
                  ShadOption(value: 'apple', child: Text('apple')),
                  ShadOption(value: 'banana', child: Text('banana')),
                ],
                selectedOptionBuilder: (context, value) => Text(value),
              ),
            ),
          );
          await tester.pumpAndSettle();

          // Open the popover and choose banana.
          await tester.tap(find.text('Pick a fruit'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('banana'));
          await tester.pumpAndSettle();

          // The closed trigger must speak the selected value as its label.
          expect(
            find.bySemanticsLabel('banana'),
            findsOneWidget,
            reason: 'the select trigger needs a label for the selected value',
          );
          await expectLater(
            tester,
            meetsGuideline(labeledTapTargetGuideline),
            reason: 'ShadSelect: labelled tap targets',
          );
          handle.dispose();
        },
      );

      testWidgets(
        'ShadContextMenu: menu items are labeled and the surface meets the '
        'labelled tap-target guideline',
        (WidgetTester tester) async {
          final handle = tester.ensureSemantics();

          final controller = ShadContextMenuController();
          addTearDown(controller.dispose);

          await tester.pumpWidget(
            harness(
              ShadContextMenuRegion(
                controller: controller,
                items: const [
                  ShadContextMenuItem(child: Text('Item')),
                ],
                child: const SizedBox(
                  width: 200,
                  height: 200,
                  key: Key('target'),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          await tester.tap(find.byKey(const Key('target')));
          await tester.pumpAndSettle();

          expect(
            find.bySemanticsLabel('Item'),
            findsWidgets,
            reason: 'context menu items need semantic labels',
          );
          await expectLater(
            tester,
            meetsGuideline(labeledTapTargetGuideline),
            reason: 'ShadContextMenu: labelled tap targets',
          );
          handle.dispose();
        },
      );

      testWidgets(
        'ShadPopover: the open surface is a labeled region and meets the '
        'labelled tap-target guideline',
        (WidgetTester tester) async {
          final handle = tester.ensureSemantics();

          await tester.pumpWidget(
            harness(
              ShadPopover(
                visible: true,
                popover: (context) => TextButton(
                  onPressed: () {},
                  child: const Text('Popover action'),
                ),
                child: const Text('Child'),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            find.bySemanticsLabel('Popover action'),
            findsOneWidget,
            reason: 'popover content must stay labeled',
          );
          await expectLater(
            tester,
            meetsGuideline(labeledTapTargetGuideline),
            reason: 'ShadPopover: labelled tap targets',
          );
          handle.dispose();
        },
      );

      testWidgets(
        'ShadTabs: the selected tab is labeled and selected and the surface '
        'meets the labelled tap-target guideline',
        (WidgetTester tester) async {
          final handle = tester.ensureSemantics();

          await tester.pumpWidget(
            harness(
              const ShadTabs<String>(
                value: 'account',
                tabs: [
                  ShadTab(
                    value: 'account',
                    content: Text('Account body'),
                    child: Text('Account'),
                  ),
                  ShadTab(
                    value: 'password',
                    content: Text('Password body'),
                    child: Text('Password'),
                  ),
                ],
              ),
            ),
          );
          await tester.pumpAndSettle();

          // The active tab must speak its label and expose the selected flag.
          // Note: ShadTab is generic (ShadTab<T>), and the test pumps two tabs,
          // so the finder must target the selected tab by value (a bare or
          // untyped ShadTab finder either matches nothing or matches both,
          // and getSemantics requires exactly one). Assertions unchanged.
          final tabNodes = tester
              .getSemantics(
                find.byWidgetPredicate(
                  (w) => w is ShadTab<String> && w.value == 'account',
                ),
              )
              .getSemanticsData();
          expect(
            tabNodes.label,
            isNotEmpty,
            reason: 'the active tab needs a semantic label',
          );
          expect(
            tabNodes.flagsCollection.isSelected == Tristate.isTrue,
            isTrue,
            reason: 'the active tab must expose SemanticsFlag.isSelected',
          );
          await expectLater(
            tester,
            meetsGuideline(labeledTapTargetGuideline),
            reason: 'ShadTabs: labelled tap targets',
          );
          handle.dispose();
        },
      );

      testWidgets(
        'ShadSlider: the thumb is labeled and the surface meets the labelled '
        'tap-target guideline',
        (WidgetTester tester) async {
          final handle = tester.ensureSemantics();

          await tester.pumpWidget(
            harness(
              const ShadSlider(
                initialValue: 33,
                max: 100,
              ),
            ),
          );
          await tester.pumpAndSettle();

          final thumb = tester.getSemantics(find.byType(ShadSlider));
          expect(
            thumb.getSemanticsData().label,
            isNotEmpty,
            reason: 'the slider thumb needs a semantic label',
          );
          await expectLater(
            tester,
            meetsGuideline(labeledTapTargetGuideline),
            reason: 'ShadSlider: labelled tap targets',
          );
          handle.dispose();
        },
      );

      testWidgets(
        'ShadSwitch: the switch is labeled and the surface meets the labelled '
        'tap-target guideline',
        (WidgetTester tester) async {
          final handle = tester.ensureSemantics();

          await tester.pumpWidget(
            harness(
              ShadSwitch(
                value: true,
                onChanged: (_) {},
                label: const Text('Airplane mode'),
              ),
            ),
          );
          await tester.pumpAndSettle();

          // The component must expose its label widget to semantics.
          expect(
            find.bySemanticsLabel('Airplane mode'),
            findsOneWidget,
            reason: 'the switch needs its label exposed as a semantic label',
          );
          final switchNode = tester.getSemantics(find.byType(ShadSwitch));
          expect(
            switchNode.getSemanticsData().label,
            isNotEmpty,
            reason: 'the switch needs a semantic label',
          );
          await expectLater(
            tester,
            meetsGuideline(labeledTapTargetGuideline),
            reason: 'ShadSwitch: labelled tap targets',
          );
          handle.dispose();
        },
      );

      testWidgets(
        'ShadSlider: the value is announced by exactly one semantics node',
        (WidgetTester tester) async {
          final handle = tester.ensureSemantics();

          await tester.pumpWidget(
            harness(const ShadSlider(initialValue: 33, max: 100)),
          );
          await tester.pumpAndSettle();

          // The value is announced by exactly one slider node (the root
          // Semantics). The track is a separate labeled tappable surface
          // required by labeledTapTargetGuideline, but it is not a slider
          // node; the thumb is bare.
          var sliderNodes = 0;
          void walk(SemanticsNode n) {
            final d = n.getSemanticsData();
            if (d.flagsCollection.isSlider && d.value == '33.0') {
              sliderNodes++;
            }
            n.visitChildren((c) {
              walk(c);
              return true;
            });
          }

          walk(tester.getSemantics(find.byType(ShadSlider)));
          expect(
            sliderNodes,
            1,
            reason: 'exactly one slider node announces the value',
          );

          final data = tester
              .getSemantics(find.byType(ShadSlider))
              .getSemanticsData();
          expect(
            data.flagsCollection.isSlider,
            isTrue,
            reason: 'the slider node must carry the slider flag',
          );
          expect(data.value, '33.0');

          handle.dispose();
        },
      );
    },
  );
}
