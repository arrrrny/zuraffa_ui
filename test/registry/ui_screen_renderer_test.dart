// ZUI-008: the widget registry and the root screen renderer.
//
// Every assertion runs on the public rendering surface: a node is
// discoverable by its contractId in the widget tree and the semantics tree,
// `fromWire` never throws on corrupt JSON (it renders the boundary card),
// and native slots resolve only from the explicit registry allowlist.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/boundary/ui_boundary_error_card.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';

/// The smallest real [ZfaController]: this issue renders the tree, it never
/// dispatches, so the transition itself is out of scope here (ZUI-007).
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

UiScreenDocument _document({
  UiNode? root,
  Map<String, Object?> initialLocalParams = const <String, Object?>{},
}) => UiScreenDocument.fromTrusted(
  screenId: 'home',
  title: 'Home',
  schemaVersion: 1,
  root:
      root ??
      ZfaColumnNode.fromTrusted(
        contractId: 'layout.page',
        children: [
          const ZfaTextNode.fromTrusted(
            contractId: 'display.title',
            text: 'Hello',
          ),
        ],
      ),
  initialLocalParams: initialLocalParams,
);

Widget _harness(Widget child) =>
    Directionality(textDirection: TextDirection.ltr, child: child);

Future<void> _pump(WidgetTester tester, Widget widget) =>
    tester.pumpWidget(_harness(widget));

void main() {
  group('UiScreenRenderer.fromDocument', () {
    testWidgets('renders the root and marks every node with its contractId', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();

      await _pump(
        tester,
        UiScreenRenderer.fromDocument(
          _document(),
          controller: _TestController(),
          store: _store(),
        ),
      );

      expect(find.text('Hello'), findsOneWidget);
      expect(find.byType(ZfaContractMarker), findsNWidgets(2));
      expect(find.bySemanticsIdentifier('layout.page'), findsOneWidget);
      expect(find.bySemanticsIdentifier('display.title'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('nested children of every AST branch are rendered', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();

      await _pump(
        tester,
        UiScreenRenderer.fromDocument(
          _document(
            root: CollectionUiNode.fromTrusted(
              contractId: 'collection.list',
              items: [
                const ZfaTextNode.fromTrusted(
                  contractId: 'display.first',
                  text: 'first',
                ),
                InteractiveUiNode.fromTrusted(
                  contractId: 'interactive.button',
                  enabled: true,
                ),
              ],
            ),
          ),
          controller: _TestController(),
          store: _store(),
        ),
      );

      expect(find.byType(ZfaContractMarker), findsNWidgets(3));
      expect(find.bySemanticsIdentifier('collection.list'), findsOneWidget);
      expect(find.bySemanticsIdentifier('display.first'), findsOneWidget);
      expect(
        find.bySemanticsIdentifier('interactive.button'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('lays out under an unbounded width (horizontal scroll)', (
      tester,
    ) async {
      await _pump(
        tester,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: UiScreenRenderer.fromDocument(
            _document(),
            controller: _TestController(),
            store: _store(),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Hello'), findsOneWidget);
    });

    testWidgets('a collection lays out under an unbounded width', (
      tester,
    ) async {
      await _pump(
        tester,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: UiScreenRenderer.fromDocument(
            _document(
              root: CollectionUiNode.fromTrusted(
                contractId: 'collection.list',
                items: [
                  const ZfaTextNode.fromTrusted(
                    contractId: 'display.first',
                    text: 'first',
                  ),
                ],
              ),
            ),
            controller: _TestController(),
            store: _store(),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('first'), findsOneWidget);
    });

    test('localParams reflects the document, empty without one', () {
      final withDocument = UiRenderContext(
        controller: _TestController(),
        store: _store(),
        registry: ZfaWidgetRegistry.defaultRegistry(),
        document: _document(
          initialLocalParams: const <String, Object?>{'tab': 2},
        ),
      );
      expect(withDocument.localParams, <String, Object?>{'tab': 2});
      expect(
        () => withDocument.localParams['tab'] = 3,
        throwsUnsupportedError,
      );

      final withoutDocument = UiRenderContext(
        controller: _TestController(),
        store: _store(),
        registry: ZfaWidgetRegistry.defaultRegistry(),
      );
      expect(withoutDocument.localParams, isEmpty);
    });
  });

  group('UiScreenRenderer.fromWire', () {
    testWidgets('decodes valid screen JSON and renders it', (tester) async {
      await _pump(
        tester,
        UiScreenRenderer.fromWire(
          _document().toWire(),
          controller: _TestController(),
          store: _store(),
        ),
      );

      expect(find.text('Hello'), findsOneWidget);
      expect(find.byType(UiBoundaryErrorCard), findsNothing);
    });

    testWidgets('corrupt screen JSON renders the boundary card, never throws', (
      tester,
    ) async {
      await _pump(
        tester,
        UiScreenRenderer.fromWire(
          const <String, Object?>{
            'screenId': 'home',
            'title': 'Home',
            'schemaVersion': 1,
            'root': 42,
            'initialLocalParams': <String, Object?>{},
          },
          controller: _TestController(),
          store: _store(),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(UiBoundaryErrorCard), findsOneWidget);
      expect(find.byType(ZfaContractMarker), findsNothing);
    });
  });

  group('ZfaWidgetRegistry', () {
    testWidgets('a registered native slot mounts the host widget', (
      tester,
    ) async {
      final registry = ZfaWidgetRegistry.defaultRegistry()
        ..registerSlot(
          'webview.main',
          (context, node) => Text('native webview ${node.contractId}'),
        );

      await _pump(
        tester,
        UiScreenRenderer.fromDocument(
          _document(
            root: SlotUiNode.fromTrusted(
              contractId: 'slot.webview',
              slotName: 'webview.main',
            ),
          ),
          controller: _TestController(),
          store: _store(),
          registry: registry,
        ),
      );

      expect(find.text('native webview slot.webview'), findsOneWidget);
      expect(find.byType(ZfaUnknownSlot), findsNothing);
    });

    testWidgets('an unknown slot renders an accessible, diagnosed fallback', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();

      await _pump(
        tester,
        UiScreenRenderer.fromDocument(
          _document(
            root: SlotUiNode.fromTrusted(
              contractId: 'slot.webview',
              slotName: 'webview.missing',
            ),
          ),
          controller: _TestController(),
          store: _store(),
        ),
      );

      final fallback = tester.widget<ZfaUnknownSlot>(
        find.byType(ZfaUnknownSlot),
      );
      expect(fallback.diagnostic.slotName, 'webview.missing');
      expect(fallback.diagnostic.contractId, 'slot.webview');
      expect(fallback.diagnostic.availableSlots, isEmpty);
      expect(
        find.bySemanticsLabel(RegExp('Unknown native slot')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('a custom node builder takes precedence over the branch', (
      tester,
    ) async {
      final registry = ZfaWidgetRegistry.defaultRegistry()
        ..register<DisplayUiNode>(
          (context, node) => Text('custom ${node.contractId}'),
        );

      await _pump(
        tester,
        UiScreenRenderer.fromDocument(
          _document(
            root: const ZfaTextNode.fromTrusted(
              contractId: 'display.title',
              text: 'Hello',
            ),
          ),
          controller: _TestController(),
          store: _store(),
          registry: registry,
        ),
      );

      expect(find.text('custom display.title'), findsOneWidget);
      expect(find.text('Hello'), findsNothing);
    });

    testWidgets('an unregistered node type renders an accessible fallback', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();

      await _pump(
        tester,
        UiScreenRenderer.fromDocument(
          _document(),
          controller: _TestController(),
          store: _store(),
          registry: ZfaWidgetRegistry(),
        ),
      );

      expect(find.byType(ZfaUnknownNode), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Unknown UiNode type')),
        findsOneWidget,
      );
      handle.dispose();
    });

    test('a duplicate slot registration is rejected', () {
      final registry = ZfaWidgetRegistry()
        ..registerSlot(
          'webview.main',
          (context, node) => const SizedBox.shrink(),
        );

      expect(
        () => registry.registerSlot(
          'webview.main',
          (context, node) => const SizedBox.shrink(),
        ),
        throwsArgumentError,
      );
    });

    test('an empty slot id is rejected', () {
      expect(
        () => ZfaWidgetRegistry().registerSlot(
          '',
          (context, node) => const SizedBox.shrink(),
        ),
        throwsArgumentError,
      );
    });

    test('registration listings reflect the registry, unmodifiable', () {
      final registry = ZfaWidgetRegistry.defaultRegistry()
        ..registerSlot(
          'webview.main',
          (context, node) => const SizedBox.shrink(),
        );

      expect(
        registry.registeredNodeTypes,
        containsAll(<Type>[
          LayoutUiNode,
          DisplayUiNode,
          InteractiveUiNode,
          CollectionUiNode,
          SlotUiNode,
        ]),
      );
      expect(registry.registeredSlotNames, <String>['webview.main']);
      expect(
        () => registry.registeredNodeTypes.add(UiNode),
        throwsUnsupportedError,
      );
      expect(
        () => registry.registeredSlotNames.add('other'),
        throwsUnsupportedError,
      );
    });

    test('ZfaSlotDiagnostic renders a message and structured json', () {
      const diagnostic = ZfaSlotDiagnostic(
        slotName: 'webview.missing',
        contractId: 'slot.webview',
      );

      expect(diagnostic.message, contains('webview.missing'));
      expect(diagnostic.message, contains('no slots are registered'));
      expect(diagnostic.toJson(), <String, Object?>{
        'kind': 'unknown-slot',
        'slotName': 'webview.missing',
        'contractId': 'slot.webview',
        'availableSlots': <String>[],
      });

      const withSlots = ZfaSlotDiagnostic(
        slotName: 'b',
        contractId: 'c',
        availableSlots: <String>['a', 'b'],
      );
      expect(withSlots.message, contains('registered slots: a, b'));
    });
  });
}
