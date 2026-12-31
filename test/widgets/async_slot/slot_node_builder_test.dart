// Regression for #513: a synchronous throw from a registered native slot builder
// must be contained by a diagnostic fallback carrying the contract id, instead
// of propagating out of ZfaSlotNode.build and crashing the whole screen.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/widgets/async_slot/slot_node_builder.dart';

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

ZfaStore _store() => ZfaStore(
  registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
    UiScreenDocument.descriptor,
  ]),
);

void main() {
  testWidgets(
    'a throwing slot builder is contained; the fallback carries the contract id',
    (tester) async {
      final registry = ZfaWidgetRegistry.defaultRegistry()
        ..registerSlot('boom.slot', (context, node) => throw StateError('boom'));
      final context = UiRenderContext(
        controller: _TestController(),
        store: _store(),
        registry: registry,
      );
      final node = SlotUiNode.fromTrusted(
        contractId: 'contract.slot',
        slotName: 'boom.slot',
      );

      // On the unfixed tree pumping this throws StateError('boom') out of
      // ZfaSlotNode.build — the reported defect. After the fix the build
      // returns a diagnostic fallback and the pump stays clean.
      final widget = ZfaSlotNode(renderContext: context, node: node);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: widget,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.textContaining('contract.slot'), findsOneWidget);
    },
  );

  testWidgets('a healthy slot builder still renders normally (no drift)', (
    tester,
  ) async {
    final registry = ZfaWidgetRegistry.defaultRegistry()
      ..registerSlot('ok.slot', (context, node) => const Text('slot-ok'));
    final context = UiRenderContext(
      controller: _TestController(),
      store: _store(),
      registry: registry,
    );
    final node = SlotUiNode.fromTrusted(
      contractId: 'contract.ok',
      slotName: 'ok.slot',
    );

    final widget = ZfaSlotNode(renderContext: context, node: node);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: widget,
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('slot-ok'), findsOneWidget);
  });
}
