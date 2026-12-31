// ZUI-009: dynamic renderers for every typed layout node.
//
// Every assertion drives the real render path: a UiScreenDocument is rendered
// through UiScreenRenderer with the default registry, so the test proves both
// the builder and its registration. No assertion reads a dynamic property map.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/app.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/ast/ui_style.dart';
import 'package:zuraffa_ui/src/boundary/ui_screen_boundary_parser.dart';
import 'package:zuraffa_ui/src/components/card.dart';
import 'package:zuraffa_ui/src/components/tabs.dart' show ShadTabs;
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';

final class _TestController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _TestController() : _state = ZfaSignal<Object>(Object(), Object());

  final ZfaSignal<Object> _state;

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async => throw UnimplementedError();

  @override
  void dispose() {}
}

ZfaStore _store() => ZfaStore(registry: ZfaTypeRegistry());

UiNode _text(String text, {String? visibleWhen}) => ZfaTextNode.fromTrusted(
  contractId: 'display.$text',
  text: text,
  visibleWhen: visibleWhen,
);

Future<void> _pump(
  WidgetTester tester,
  UiNode root, {
  Size size = const Size(390, 844),
  Map<String, Object?> params = const <String, Object?>{},
  bool withScaffold = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final document = UiScreenDocument.fromTrusted(
    screenId: 'layout',
    title: 'Layout',
    schemaVersion: 1,
    root: root,
    initialLocalParams: params,
  );
  final renderer = UiScreenRenderer.fromDocument(
    document,
    controller: _TestController(),
    store: _store(),
  );
  await tester.pumpWidget(
    ShadApp(home: withScaffold ? Scaffold(body: renderer) : renderer),
  );
}

void main() {
  group('ZfaColumnNode', () {
    testWidgets('renders children with alignment and gap', (tester) async {
      await _pump(
        tester,
        ZfaColumnNode.fromTrusted(
          contractId: 'layout.column',
          mainAxisAlignment: 'center',
          crossAxisAlignment: 'stretch',
          gap: 8,
          children: [_text('a'), _text('b'), _text('c')],
        ),
      );

      final column = tester.widget<Column>(
        find.ancestor(of: find.text('a'), matching: find.byType(Column)).first,
      );
      expect(column.mainAxisAlignment, MainAxisAlignment.center);
      expect(column.crossAxisAlignment, CrossAxisAlignment.stretch);
      expect(column.children.whereType<SizedBox>(), hasLength(2));
    });

    testWidgets('baseline cross alignment carries a text baseline', (
      tester,
    ) async {
      await _pump(
        tester,
        ZfaColumnNode.fromTrusted(
          contractId: 'layout.column',
          crossAxisAlignment: 'baseline',
          children: [_text('a')],
        ),
      );

      final column = tester.widget<Column>(
        find.ancestor(of: find.text('a'), matching: find.byType(Column)).first,
      );
      expect(column.crossAxisAlignment, CrossAxisAlignment.baseline);
      expect(column.textBaseline, TextBaseline.alphabetic);
    });

    testWidgets('visibleWhen hides a child without a dead gap', (
      tester,
    ) async {
      await _pump(
        tester,
        ZfaColumnNode.fromTrusted(
          contractId: 'layout.column',
          gap: 8,
          children: [
            _text('hidden', visibleWhen: 'false'),
            _text('b'),
            _text('c'),
          ],
        ),
      );

      expect(find.text('hidden'), findsNothing);
      final column = tester.widget<Column>(
        find.ancestor(of: find.text('b'), matching: find.byType(Column)).first,
      );
      // Two visible children, one gap spacer, and none left by the hidden one.
      expect(column.children.whereType<SizedBox>(), hasLength(1));
    });

    testWidgets('visibleWhen resolves ui: local params', (tester) async {
      await _pump(
        tester,
        ZfaColumnNode.fromTrusted(
          contractId: 'layout.column',
          children: [
            _text('shown', visibleWhen: 'ui:/show == true'),
            _text('gone', visibleWhen: 'ui:/show == false'),
          ],
        ),
        params: const <String, Object?>{'show': true},
      );

      expect(find.text('shown'), findsOneWidget);
      expect(find.text('gone'), findsNothing);
    });
  });

  group('ZfaRowNode', () {
    testWidgets('renders horizontally and wraps flex children', (tester) async {
      await _pump(
        tester,
        ZfaRowNode.fromTrusted(
          contractId: 'layout.row',
          mainAxisAlignment: 'spaceBetween',
          crossAxisAlignment: 'center',
          gap: 4,
          children: [
            _text('a'),
            ZfaColumnNode.fromTrusted(
              contractId: 'layout.flex',
              flex: 2,
              children: [_text('b')],
            ),
          ],
        ),
      );

      final row = tester.widget<Row>(
        find.ancestor(of: find.text('a'), matching: find.byType(Row)).first,
      );
      expect(row.mainAxisAlignment, MainAxisAlignment.spaceBetween);
      expect(row.crossAxisAlignment, CrossAxisAlignment.center);
      expect(row.children.whereType<SizedBox>(), hasLength(1));
      expect(
        tester.widget<Flexible>(find.byType(Flexible).first).flex,
        2,
      );
    });

    testWidgets('a breakpoint override of style flex applies', (tester) async {
      final row = ZfaRowNode.fromTrusted(
        contractId: 'layout.row',
        children: [
          const ZfaTextNode.fromTrusted(
            contractId: 'layout.flex',
            text: 'a',
            style: UiStyle.fromTrusted(
              flex: 2,
              breakpoints: UiBreakpointStyles.fromTrusted(
                compact: UiStyle.fromTrusted(flex: 0),
              ),
            ),
          ),
        ],
      );

      await _pump(tester, row);
      expect(find.byType(Flexible), findsNothing);

      await _pump(tester, row, size: const Size(900, 844));
      expect(tester.widget<Flexible>(find.byType(Flexible)).flex, 2);
    });
  });

  group('ZfaStackNode', () {
    testWidgets('maps alignment and fit', (tester) async {
      await _pump(
        tester,
        ZfaStackNode.fromTrusted(
          contractId: 'layout.stack',
          alignment: 'bottomRight',
          fit: 'expand',
          children: [_text('a'), _text('b')],
        ),
      );

      final stack = tester.widget<Stack>(
        find.ancestor(of: find.text('a'), matching: find.byType(Stack)).first,
      );
      expect(stack.alignment, AlignmentDirectional.bottomEnd);
      expect(stack.fit, StackFit.expand);
      expect(stack.children, hasLength(2));
    });
  });

  group('ZfaGridNode', () {
    testWidgets('maps the grid delegate', (tester) async {
      await _pump(
        tester,
        ZfaGridNode.fromTrusted(
          contractId: 'layout.grid',
          crossAxisCount: 3,
          mainAxisSpacing: 6,
          crossAxisSpacing: 4,
          childAspectRatio: 1.5,
          children: [
            _text('a'),
            _text('b'),
            _text('c'),
            _text('d'),
          ],
        ),
      );

      final grid = tester.widget<GridView>(find.byType(GridView).first);
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 3);
      expect(delegate.mainAxisSpacing, 6);
      expect(delegate.crossAxisSpacing, 4);
      expect(delegate.childAspectRatio, 1.5);
    });

    testWidgets('clamps non-positive spacing and aspect ratio', (
      tester,
    ) async {
      await _pump(
        tester,
        ZfaGridNode.fromTrusted(
          contractId: 'layout.grid',
          mainAxisSpacing: -6,
          crossAxisSpacing: -4,
          childAspectRatio: 0,
          padding: -8,
          children: [_text('a')],
        ),
      );

      final grid = tester.widget<GridView>(find.byType(GridView).first);
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.mainAxisSpacing, 0);
      expect(delegate.crossAxisSpacing, 0);
      expect(delegate.childAspectRatio, 1);
      expect(grid.padding, EdgeInsets.zero);
    });

    testWidgets('a bounded viewport is virtualized', (tester) async {
      await _pump(
        tester,
        ZfaGridNode.fromTrusted(
          contractId: 'layout.grid',
          children: [_text('a'), _text('b')],
        ),
      );

      final grid = tester.widget<GridView>(find.byType(GridView).first);
      expect(grid.shrinkWrap, isFalse);
      expect(grid.physics, isNot(isA<NeverScrollableScrollPhysics>()));
    });

    testWidgets('an unbounded viewport keeps the shrink-wrap fallback', (
      tester,
    ) async {
      await _pump(
        tester,
        ZfaColumnNode.fromTrusted(
          contractId: 'layout.column',
          children: [
            ZfaGridNode.fromTrusted(
              contractId: 'layout.grid',
              children: [_text('a'), _text('b')],
            ),
          ],
        ),
      );

      final grid = tester.widget<GridView>(find.byType(GridView).first);
      expect(grid.shrinkWrap, isTrue);
      expect(grid.physics, isA<NeverScrollableScrollPhysics>());
    });
  });

  group('ZfaCardNode', () {
    testWidgets('renders a themed card with elevation and padding', (
      tester,
    ) async {
      await _pump(
        tester,
        ZfaCardNode.fromTrusted(
          contractId: 'layout.card',
          elevation: 8,
          padding: 12,
          children: [_text('inside')],
        ),
      );

      final card = tester.widget<ShadCard>(find.byType(ShadCard).first);
      expect(card.padding, const EdgeInsets.all(12));
      expect(card.shadows, isNotNull);
      expect(card.shadows!.single.blurRadius, 8);
      expect(find.text('inside'), findsOneWidget);
    });
  });

  group('ZfaScrollNode', () {
    testWidgets('vertical is the default axis', (tester) async {
      await _pump(
        tester,
        ZfaScrollNode.fromTrusted(
          contractId: 'layout.scroll',
          children: [_text('a')],
        ),
      );

      final scroll = tester.widget<SingleChildScrollView>(
        find.byType(SingleChildScrollView).first,
      );
      expect(scroll.scrollDirection, Axis.vertical);
    });

    testWidgets('horizontal lays children out in a Row', (tester) async {
      await _pump(
        tester,
        ZfaScrollNode.fromTrusted(
          contractId: 'layout.scroll',
          axis: 'horizontal',
          gap: 6,
          children: [_text('a'), _text('b')],
        ),
      );

      final scroll = tester.widget<SingleChildScrollView>(
        find.byType(SingleChildScrollView).first,
      );
      expect(scroll.scrollDirection, Axis.horizontal);
      expect(
        find.descendant(
          of: find.byType(SingleChildScrollView),
          matching: find.byType(Row),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a flex child is not wrapped in Flexible', (tester) async {
      await _pump(
        tester,
        ZfaScrollNode.fromTrusted(
          contractId: 'layout.scroll',
          children: [
            ZfaColumnNode.fromTrusted(
              contractId: 'layout.flex',
              flex: 2,
              children: [_text('a')],
            ),
          ],
        ),
      );

      expect(find.byType(Flexible), findsNothing);
      expect(find.text('a'), findsOneWidget);
    });
  });

  group('ZfaResponsiveScaffoldNode', () {
    ZfaResponsiveScaffoldNode node() => ZfaResponsiveScaffoldNode.fromTrusted(
      contractId: 'layout.scaffold',
      appBar: _text('header'),
      bottomBar: _text('bottom'),
      rail: _text('rail'),
      children: [_text('body')],
    );

    testWidgets('compact width uses the bottom bar, not the rail', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        node(),
        withScaffold: false,
      );

      expect(find.text('header'), findsOneWidget);
      expect(find.text('body'), findsOneWidget);
      expect(find.text('bottom'), findsOneWidget);
      expect(find.text('rail'), findsNothing);
      expect(find.bySemanticsLabel('Bottom navigation'), findsOneWidget);
      expect(find.bySemanticsLabel('Navigation rail'), findsNothing);
      handle.dispose();
    });

    testWidgets('expanded width uses the rail, not the bottom bar', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        node(),
        size: const Size(1280, 800),
        withScaffold: false,
      );

      expect(find.text('header'), findsOneWidget);
      expect(find.text('body'), findsOneWidget);
      expect(find.text('rail'), findsOneWidget);
      expect(find.text('bottom'), findsNothing);
      expect(find.bySemanticsLabel('Navigation rail'), findsOneWidget);
      expect(find.bySemanticsLabel('Bottom navigation'), findsNothing);
      handle.dispose();
    });

    testWidgets('medium width is not compact', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        node(),
        size: const Size(700, 800),
        withScaffold: false,
      );

      expect(find.bySemanticsLabel('Navigation rail'), findsOneWidget);
      expect(find.bySemanticsLabel('Bottom navigation'), findsNothing);
      handle.dispose();
    });

    testWidgets('body slot wins over children', (tester) async {
      await _pump(
        tester,
        ZfaResponsiveScaffoldNode.fromTrusted(
          contractId: 'layout.scaffold',
          body: _text('slot body'),
          children: [_text('child body')],
        ),
        withScaffold: false,
      );

      expect(find.text('slot body'), findsOneWidget);
      expect(find.text('child body'), findsNothing);
    });

    testWidgets('children fallback honours gap and flex', (tester) async {
      await _pump(
        tester,
        ZfaResponsiveScaffoldNode.fromTrusted(
          contractId: 'layout.scaffold',
          gap: 8,
          children: [
            _text('a'),
            ZfaColumnNode.fromTrusted(
              contractId: 'layout.flex',
              flex: 2,
              children: [_text('b')],
            ),
          ],
        ),
        withScaffold: false,
      );

      final column = tester.widget<Column>(
        find.ancestor(of: find.text('a'), matching: find.byType(Column)).first,
      );
      expect(column.children.whereType<SizedBox>(), hasLength(1));
      expect(find.byType(Flexible), findsOneWidget);
    });
  });

  testWidgets('negative padding is clamped to zero', (tester) async {
    await _pump(
      tester,
      ZfaColumnNode.fromTrusted(
        contractId: 'layout.column',
        padding: -10,
        children: [_text('a')],
      ),
    );

    final padding = tester.widget<Padding>(
      find.ancestor(of: find.text('a'), matching: find.byType(Padding)).first,
    );
    expect(padding.padding, EdgeInsets.zero);
  });

  testWidgets('padding wraps the layout', (tester) async {
    await _pump(
      tester,
      ZfaColumnNode.fromTrusted(
        contractId: 'layout.column',
        padding: 10,
        children: [_text('a')],
      ),
    );

    final padding = tester.widget<Padding>(
      find.ancestor(of: find.text('a'), matching: find.byType(Padding)).first,
    );
    expect(padding.padding, const EdgeInsets.all(10));
  });

  test('every layout variant round-trips through the wire codec', () {
    final nodes = <UiNode>[
      ZfaColumnNode.fromTrusted(contractId: 'c', children: const []),
      ZfaRowNode.fromTrusted(contractId: 'r', children: const []),
      ZfaStackNode.fromTrusted(contractId: 's', children: const []),
      ZfaGridNode.fromTrusted(contractId: 'g', children: const []),
      ZfaCardNode.fromTrusted(contractId: 'k', children: const []),
      ZfaScrollNode.fromTrusted(contractId: 'l', children: const []),
      ZfaResponsiveScaffoldNode.fromTrusted(
        contractId: 'p',
        children: const [],
      ),
    ];

    for (final node in nodes) {
      final decoded = UiNode.fromWire(node.toWire());
      expect(decoded.isOk, isTrue, reason: node.runtimeType.toString());
      expect(decoded.valueOrNull.runtimeType, node.runtimeType);
    }
  });

  test('scaffold slots are part of the boundary tree', () {
    final document = UiScreenDocument.fromTrusted(
      screenId: 'layout',
      title: 'Layout',
      schemaVersion: 1,
      root: ZfaResponsiveScaffoldNode.fromTrusted(
        contractId: 'layout.scaffold',
        appBar: _text('same'),
        children: [_text('same')],
      ),
      initialLocalParams: const <String, Object?>{},
    );

    final result = const UiScreenBoundaryParser().parse(document.toWire());

    expect(result.isOk, isFalse);
  });

  group('ZfaTabsNode', () {
    UiNode tabsNode({
      bool showA = true,
      bool showC = true,
      int initialIndex = 0,
    }) => ZfaTabsNode.fromTrusted(
      contractId: 'tabs',
      initialIndex: initialIndex,
      labels: const ['A', 'B', 'C'],
      children: [
        _text('panel-a body', visibleWhen: 'ui:/showA == true'),
        _text('panel-b body'),
        _text('panel-c body', visibleWhen: 'ui:/showC == true'),
      ],
    );

    testWidgets(
      'hiding the selected tab falls back and notifies listeners',
      (tester) async {
        await _pump(
          tester,
          tabsNode(),
          params: {'showA': true, 'showC': true},
        );
        final controller = tester
            .widget<ShadTabs<int>>(find.byType(ShadTabs<int>).first)
            .controller!;
        expect(controller.selected, 0);

        var notifications = 0;
        controller.addListener(() => notifications++);

        // Live patch hides the selected panel A: the fallback to the first
        // remaining visible tab (B) must go through the controller's notify
        // path, not a silent build-time field assignment.
        await _pump(
          tester,
          tabsNode(showA: false),
          params: {'showA': false, 'showC': true},
        );
        await tester.pump();
        await tester.pump();

        expect(
          controller.selected,
          1,
          reason: 'falls back to first remaining visible tab B',
        );
        expect(
          notifications,
          greaterThan(0),
          reason: 'listener must learn the fallback via select() notify',
        );
        expect(find.text('panel-b body'), findsOneWidget);
        expect(find.text('panel-a body'), findsNothing);
      },
    );

    testWidgets('hiding a non-selected tab leaves the selection alone', (
      tester,
    ) async {
      await _pump(tester, tabsNode(), params: {'showA': true, 'showC': true});
      final controller = tester
          .widget<ShadTabs<int>>(find.byType(ShadTabs<int>).first)
          .controller!;
      expect(controller.selected, 0);

      await _pump(
        tester,
        tabsNode(showC: false),
        params: {'showA': true, 'showC': false},
      );
      await tester.pump();
      await tester.pump();

      expect(
        controller.selected,
        0,
        reason: 'selection unchanged when another tab is hidden',
      );
    });
  });

  group('ZfaAccordionNode', () {
    UiNode accordionNode({List<int> initialOpen = const <int>[0]}) =>
        ZfaColumnNode.fromTrusted(
          contractId: 'col',
          children: [
            ZfaAccordionNode.fromTrusted(
              contractId: 'acc',
              initialOpen: initialOpen,
              allowMultiple: false,
              labels: const ['Panel 0', 'Panel 1'],
              children: [_text('panel-0 body'), _text('panel-1 body')],
            ),
          ],
        );

    testWidgets('patching initialOpen opens the newly selected panel', (
      tester,
    ) async {
      await _pump(tester, accordionNode());
      expect(find.text('panel-0 body'), findsOneWidget);
      expect(find.text('panel-1 body'), findsNothing);

      // Live patch initialOpen [0] -> [1]: the accordion must remount with the
      // new initial panels and open panel 1.
      await _pump(tester, accordionNode(initialOpen: const [1]));
      await tester.pumpAndSettle();

      expect(
        find.text('panel-1 body'),
        findsOneWidget,
        reason: 'patched initialOpen [1] opens panel 1',
      );
      expect(find.text('panel-0 body'), findsNothing);
    });

    testWidgets(
      'rebuilding with unchanged initialOpen preserves the user toggle',
      (tester) async {
        await _pump(tester, accordionNode());
        expect(find.text('panel-0 body'), findsOneWidget);

        // User toggles panel 0 closed.
        await tester.tap(find.text('Panel 0'));
        await tester.pumpAndSettle();
        expect(find.text('panel-0 body'), findsNothing);

        // Rebuild with the SAME initialOpen [0]: the stable key must preserve
        // the closed state and NOT reopen panel 0.
        await _pump(tester, accordionNode());
        await tester.pumpAndSettle();

        expect(
          find.text('panel-0 body'),
          findsNothing,
          reason: 'unchanged initialOpen must preserve the closed panel 0',
        );
        expect(find.text('panel-1 body'), findsNothing);
      },
    );
  });
}
