// The render context is reachable through ZfaScope: a renderer mounts the
// context it renders with, and the runtime container can be the source of the
// store a context reads.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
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

UiScreenDocument _document() => UiScreenDocument.fromTrusted(
  screenId: 'home',
  title: 'Home',
  schemaVersion: 1,
  root: const ZfaTextNode.fromTrusted(
    contractId: 'display.title',
    text: 'Hello',
  ),
  initialLocalParams: const <String, Object?>{},
);

/// A container whose registry knows one type, so [ZfaContainer.requireStore]
/// resolves instead of refusing a pre-bootstrap container.
ZfaContainer _container(ZfaStore store) => ZfaContainer(
  registry: ZfaTypeRegistry()..register(UiScreenDocument.descriptor),
  store: store,
  outboxStorage: InMemoryOutboxStorage(),
  reactionBus: ZfaReactionBus(),
);

Widget _harness(Widget child) =>
    Directionality(textDirection: TextDirection.ltr, child: child);

void main() {
  group('UiRenderContext through ZfaScope', () {
    testWidgets('maybeOf is null outside a scope and of reports the miss', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          Builder(
            builder: (context) {
              expect(UiRenderContext.maybeOf(context), isNull);
              expect(() => UiRenderContext.of(context), throwsFlutterError);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
    });

    testWidgets('the renderer mounts the context it renders with', (
      tester,
    ) async {
      UiRenderContext? mounted;
      final store = _store();
      final registry = ZfaWidgetRegistry()
        ..register<ZfaTextNode>(
          (context, node) => Builder(
            builder: (inner) {
              mounted = UiRenderContext.maybeOf(inner);
              return Text(node.text ?? '');
            },
          ),
        );

      await tester.pumpWidget(
        _harness(
          UiScreenRenderer.fromDocument(
            _document(),
            controller: _TestController(),
            store: store,
            registry: registry,
          ),
        ),
      );

      expect(find.text('Hello'), findsOneWidget);
      expect(mounted, isNotNull);
      expect(
        identical(mounted!.store, store),
        isTrue,
        reason: 'the mounted context is the one the tree was rendered with',
      );
    });

    testWidgets('fromContainer takes the store from the runtime container', (
      tester,
    ) async {
      final store = _store();
      final container = _container(store);
      final context = UiRenderContext.fromContainer(
        container,
        controller: _TestController(),
        registry: ZfaWidgetRegistry.defaultRegistry(),
      );

      expect(identical(context.store, store), isTrue);
      expect(
        identical(context.store, container.requireStore()),
        isTrue,
        reason: 'the context and the runtime share one store',
      );
    });
  });
}
