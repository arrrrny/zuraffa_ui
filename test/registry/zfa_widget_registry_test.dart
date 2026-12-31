// Regression for #513: a synchronous throw from a registered node builder must
// be contained by a diagnostic fallback carrying the contract id, instead of
// propagating out of ZfaWidgetRegistry.build and crashing the whole screen.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';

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
    'a throwing node builder is contained; the fallback carries the contract id',
    (tester) async {
      final registry = ZfaWidgetRegistry.defaultRegistry()
        ..register<ZfaTextNode>(
          (context, node) => throw StateError('boom'),
        );
      final context = UiRenderContext(
        controller: _TestController(),
        store: _store(),
        registry: registry,
      );
      const node = ZfaTextNode.fromTrusted(
        contractId: 'contract.boom',
        text: 'x',
      );

      // On the unfixed tree this line throws StateError('boom') out of
      // ZfaWidgetRegistry.build — the reported defect. After the fix it returns
      // a marker around a diagnostic fallback and the pump stays clean.
      final widget = registry.build(context, node);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: widget,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.textContaining('contract.boom'), findsOneWidget);
    },
  );

  testWidgets('a healthy node builder still renders normally (no drift)', (
    tester,
  ) async {
    final registry = ZfaWidgetRegistry.defaultRegistry();
    final context = UiRenderContext(
      controller: _TestController(),
      store: _store(),
      registry: registry,
    );
    const node = ZfaTextNode.fromTrusted(
      contractId: 'contract.ok',
      text: 'healthy',
    );

    final widget = registry.build(context, node);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: widget,
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('healthy'), findsOneWidget);
  });
}
