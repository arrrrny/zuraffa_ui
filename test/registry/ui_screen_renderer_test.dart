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

UiScreenDocument _document({UiNode? root}) => UiScreenDocument.fromTrusted(
  screenId: 'home',
  title: 'Home',
  schemaVersion: 1,
  root:
      root ??
      LayoutUiNode.fromTrusted(
        contractId: 'layout.page',
        children: [
          const DisplayUiNode.fromTrusted(
            contractId: 'display.title',
            text: 'Hello',
          ),
        ],
      ),
  initialLocalParams: const <String, Object?>{},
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
                const DisplayUiNode.fromTrusted(
                  contractId: 'display.first',
                  text: 'first',
                ),
                const InteractiveUiNode.fromTrusted(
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
            root: const SlotUiNode.fromTrusted(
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
            root: const SlotUiNode.fromTrusted(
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
            root: const DisplayUiNode.fromTrusted(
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
  });
}
