// Issue #266: live Element-tree X-Ray capture.
//
// The AST capture knows the static template; these tests assert the live
// walk: rendered values instead of binding URIs, overlay entries with real
// bounds and the `overlay` layer, row-qualified contract ids, native slot
// subtrees, and the release guard that retains nothing.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/zfa.dart';

Widget _app(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: MediaQuery(
    data: const MediaQueryData(size: Size(400, 600)),
    child: Align(alignment: Alignment.topLeft, child: child),
  ),
);

ZfaXrayTreeSnapshot _capture(
  WidgetTester tester,
  Finder anchor, {
  ZfaXrayCaptureContext context = const ZfaXrayCaptureContext(locale: 'en'),
}) => ZfaXrayElementCapture.capture(
  tester.element(anchor),
  context: context,
);

void main() {
  group('ZfaXrayElementCapture', () {
    testWidgets('captures live text, bounds and hit-testability', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const ZfaContractMarker(
            contractId: 'greeting',
            child: Text('Hello live'),
          ),
        ),
      );

      final snapshot = _capture(tester, find.byType(ZfaContractMarker));
      final node = snapshot.byContractId['greeting']!;

      expect(node.resolvedText, 'Hello live');
      expect(node.text, isNull, reason: 'no AST node was attached');
      expect(node.bounds, isNotNull);
      expect(node.bounds!.width, greaterThan(0));
      expect(node.bounds!.height, greaterThan(0));
      expect(node.hitTestable, isTrue);
      expect(node.layer, 'root');
      expect(node.visible, isTrue);
    });

    testWidgets('row scope qualifies every marker and records its template', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const ZfaRowScopeData(
            rowPrefix: '42',
            rowKey: '42',
            templateContractId: 'row.template',
            child: Column(
              children: <Widget>[
                ZfaContractMarker(
                  contractId: 'row.title',
                  child: Text('Widget 42'),
                ),
                ZfaContractMarker(
                  contractId: 'row.price',
                  child: Text('19.90'),
                ),
              ],
            ),
          ),
        ),
      );

      final snapshot = _capture(tester, find.byType(ZfaRowScopeData));

      expect(
        snapshot.byContractId.keys,
        containsAll(<String>['row.title[42]', 'row.price[42]']),
      );
      final title = snapshot.byContractId['row.title[42]']!;
      expect(title.templateContractId, 'row.template');
      expect(title.rowKey, '42');
      expect(title.resolvedText, 'Widget 42');
    });

    testWidgets('nested row scopes compose their prefixes', (tester) async {
      await tester.pumpWidget(
        _app(
          const ZfaRowScopeData(
            rowPrefix: 'a',
            rowKey: 'a',
            templateContractId: 'outer',
            child: ZfaRowScopeData(
              rowPrefix: 'a/b',
              rowKey: 'b',
              templateContractId: 'inner',
              child: ZfaContractMarker(
                contractId: 'inner.cell',
                child: Text('cell'),
              ),
            ),
          ),
        ),
      );

      final snapshot = _capture(tester, find.byType(ZfaRowScopeData).first);

      expect(snapshot.byContractId.keys, ['inner.cell[a/b]']);
      expect(snapshot.byContractId['inner.cell[a/b]']!.rowKey, 'b');
    });

    testWidgets('captures overlay entries with the overlay layer and bounds', (
      tester,
    ) async {
      final first = OverlayEntry(
        builder: (_) => const Align(
          alignment: Alignment.topLeft,
          child: ZfaContractMarker(
            contractId: 'base.screen',
            child: Text('Base'),
          ),
        ),
      );
      final second = OverlayEntry(
        builder: (_) => const Align(
          alignment: Alignment.topLeft,
          child: ZfaContractMarker(
            contractId: 'dialog.title',
            child: Text('Dialog title'),
          ),
        ),
      );
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Overlay(initialEntries: <OverlayEntry>[first, second]),
        ),
      );

      // Anchor inside the first entry: the capture must still climb to the
      // Overlay and see its sibling.
      final snapshot = _capture(tester, find.text('Base'));

      final entry = snapshot.byContractId['overlay.entry@1']!;
      expect(entry.layer, 'overlay');
      expect(entry.bounds, isNotNull);
      expect(entry.bounds!.width, greaterThan(0));
      expect(entry.resolvedText, 'Dialog title');
      final dialog = snapshot.byContractId['dialog.title']!;
      expect(dialog.layer, 'overlay');
      expect(
        snapshot.byContractId['base.screen']!.layer,
        'root',
        reason: 'the first entry is the base surface',
      );
    });

    testWidgets('resolves captured ids and labels back to their elements', (
      tester,
    ) async {
      final first = OverlayEntry(
        builder: (_) => const Align(
          alignment: Alignment.topLeft,
          child: ZfaContractMarker(
            contractId: 'base.screen',
            child: Text('Base'),
          ),
        ),
      );
      final second = OverlayEntry(
        builder: (_) => const Align(
          alignment: Alignment.topLeft,
          child: ZfaContractMarker(
            contractId: 'dialog.title',
            child: Text('Dialog title'),
          ),
        ),
      );
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Overlay(initialEntries: <OverlayEntry>[first, second]),
        ),
      );

      final anchor = tester.element(find.text('Base'));
      expect(
        ZfaXrayElementCapture.elementFor(anchor, contractId: 'dialog.title'),
        same(tester.element(find.byType(ZfaContractMarker).last)),
      );
      expect(
        ZfaXrayElementCapture.elementFor(
          anchor,
          contractId: 'overlay.entry@1',
        ),
        isNotNull,
        reason: 'query reports overlay ids, so acts must address them',
      );
      expect(
        ZfaXrayElementCapture.elementFor(
          anchor,
          semanticsLabel: 'Dialog title',
        ),
        isNotNull,
      );
      expect(
        ZfaXrayElementCapture.elementFor(anchor, contractId: 'missing'),
        isNull,
      );
    });

    testWidgets('resolves a template id to its row-scoped marker', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const ZfaRowScopeData(
            rowPrefix: '42',
            rowKey: '42',
            templateContractId: 'row.template',
            child: ZfaContractMarker(
              contractId: 'row.title',
              child: Text('Widget 42'),
            ),
          ),
        ),
      );

      expect(
        ZfaXrayElementCapture.elementFor(
          tester.element(find.byType(ZfaRowScopeData)),
          contractId: 'row.title',
        ),
        same(tester.element(find.byType(ZfaContractMarker))),
      );
    });

    testWidgets('captures a ShadDialog overlay with real bounds', (
      tester,
    ) async {
      await tester.pumpWidget(
        ShadApp(
          home: Builder(
            builder: (context) => ShadButton(
              onPressed: () => showShadDialog<void>(
                context: context,
                builder: (_) => const ShadDialog(
                  title: Text('Dialog title'),
                  description: Text('Dialog body'),
                ),
              ),
              child: const Text('open dialog'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open dialog'));
      await tester.pumpAndSettle();

      final snapshot = _capture(tester, find.text('open dialog'));
      final overlays = snapshot.nodes
          .where((node) => node.layer == 'overlay')
          .toList();

      expect(overlays, isNotEmpty);
      expect(
        overlays.any(
          (node) => (node.resolvedText ?? '').contains('Dialog title'),
        ),
        isTrue,
        reason: 'the dialog content must be reachable from the capture',
      );
      expect(
        overlays.any(
          (node) =>
              (node.bounds?.width ?? 0) > 0 && (node.bounds?.height ?? 0) > 0,
        ),
        isTrue,
        reason: 'an overlay node must carry real bounds',
      );
    });

    testWidgets('captures a ShadSheet overlay', (tester) async {
      await tester.pumpWidget(
        ShadApp(
          home: Builder(
            builder: (context) => ShadButton(
              onPressed: () => showShadSheet<void>(
                context: context,
                builder: (_) => const ShadSheet(child: Text('sheet body')),
              ),
              child: const Text('open sheet'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open sheet'));
      await tester.pumpAndSettle();

      final snapshot = _capture(tester, find.text('open sheet'));
      final overlays = snapshot.nodes.where((node) => node.layer == 'overlay');

      expect(overlays, isNotEmpty);
      expect(
        overlays.map((node) => node.resolvedText).whereType<String>().join(' '),
        contains('sheet body'),
      );
    });

    testWidgets('captures a ShadSelect dropdown through its portal', (
      tester,
    ) async {
      await tester.pumpWidget(
        ShadApp(
          home: Center(
            child: ShadSelect<String>(
              placeholder: const Text('pick'),
              options: <Widget>[
                for (final fruit in <String>['apple', 'banana'])
                  ShadOption<String>(value: fruit, child: Text(fruit)),
              ],
              selectedOptionBuilder: (context, value) => Text(value),
            ),
          ),
        ),
      );
      tester
          .state<ShadSelectState<String>>(find.byType(ShadSelect<String>))
          .popoverController
          .show();
      await tester.pumpAndSettle();

      final snapshot = _capture(tester, find.byType(ShadSelect<String>));
      final overlayTexts = snapshot.nodes
          .where((node) => node.layer == 'overlay')
          .map((node) => node.resolvedText)
          .whereType<String>()
          .join(' ');

      expect(overlayTexts, contains('banana'));
      expect(
        snapshot.nodes.any(
          (node) =>
              node.layer == 'overlay' &&
              (node.bounds?.width ?? 0) > 0 &&
              (node.bounds?.height ?? 0) > 0,
        ),
        isTrue,
        reason: 'an overlay node must carry real bounds',
      );
    });

    testWidgets('folds a native slot subtree into resolved text and actions', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          ZfaContractMarker(
            contractId: 'slot.native',
            child: GestureDetector(
              onTap: () => taps++,
              child: const Text('Native 7'),
            ),
          ),
        ),
      );

      final snapshot = _capture(tester, find.byType(ZfaContractMarker));
      final node = snapshot.byContractId['slot.native']!;

      expect(node.resolvedText, 'Native 7');
      expect(node.interactiveActions, contains('tap'));
      expect(node.bounds, isNotNull);
      expect(taps, 0, reason: 'capturing must never act');
    });

    testWidgets('a release-mode capture retains nothing', (tester) async {
      await tester.pumpWidget(
        _app(
          const ZfaContractMarker(
            contractId: 'greeting',
            child: Text('Hello live'),
          ),
        ),
      );

      final snapshot = _capture(
        tester,
        find.byType(ZfaContractMarker),
        context: const ZfaXrayCaptureContext(
          mode: ZfaXrayBuildMode.release,
        ),
      );

      expect(snapshot.isEnabled, isFalse);
      expect(snapshot.root, isNull);
      expect(snapshot.byContractId, isEmpty);
      expect(snapshot.debugJson(), <String, Object?>{
        'enabled': false,
        'root': null,
      });
    });
  });
}
