// Regression tests for the v8 render-time caches.
//
// The render context used to be allocated fresh on every build, so every
// identity-keyed cache downstream (the `visibleWhen` resolver, the frame cache
// keyed on local parameters) missed; `isNodeVisible` also minted its own empty
// resolver and leaked one bound signal per frame.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/widgets/layout/layout_node_builders.dart';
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

ZfaStore _store() => ZfaStore(
  registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
    UiScreenDocument.descriptor,
  ]),
);

UiScreenDocument _document({
  UiNode? root,
  String title = 'Home',
  Map<String, Object?> initialLocalParams = const <String, Object?>{},
}) => UiScreenDocument.fromTrusted(
  screenId: 'home',
  title: title,
  schemaVersion: 1,
  root: root ?? const ZfaTextNode.fromTrusted(contractId: 'display', text: 'x'),
  initialLocalParams: initialLocalParams,
);

void main() {
  group('UiRenderContext caches', () {
    test('localParams returns the same view on every read', () {
      final context = UiRenderContext(
        controller: _TestController(),
        store: _store(),
        registry: ZfaWidgetRegistry.defaultRegistry(),
        document: _document(initialLocalParams: {'show': true}),
      );

      expect(context.localParams, {'show': true});
      expect(identical(context.localParams, context.localParams), isTrue);
    });

    test(
      'bindingResolver prefers the host resolver and caches the fallback',
      () {
        final resolver = ZfaBindingResolver(owner: Object(), store: _store());
        final withResolver = UiRenderContext(
          controller: _TestController(),
          store: _store(),
          registry: ZfaWidgetRegistry.defaultRegistry(),
          resolver: resolver,
        );
        expect(identical(withResolver.bindingResolver, resolver), isTrue);

        final without = UiRenderContext(
          controller: _TestController(),
          store: _store(),
          registry: ZfaWidgetRegistry.defaultRegistry(),
        );
        expect(
          identical(without.bindingResolver, without.bindingResolver),
          isTrue,
        );
      },
    );
  });

  group('isNodeVisible', () {
    test('resolves store: references through the context resolver', () {
      final store = _store();
      store.upsert(UiScreenDocument.descriptor, _document());
      final resolver = ZfaBindingResolver(owner: Object(), store: store)
        ..registerType(
          UiScreenDocument.descriptor,
          resolvePath: UiScreenDocument.resolvePath,
        );
      final context = UiRenderContext(
        controller: _TestController(),
        store: store,
        registry: ZfaWidgetRegistry.defaultRegistry(),
        resolver: resolver,
      );

      const visible = ZfaTextNode.fromTrusted(
        contractId: 'display.visible',
        text: 'visible',
        visibleWhen: "store:UiScreenDocument/home/title == 'Home'",
      );
      const hidden = ZfaTextNode.fromTrusted(
        contractId: 'display.hidden',
        text: 'hidden',
        visibleWhen: "store:UiScreenDocument/home/title == 'Away'",
      );

      expect(isNodeVisible(context, visible), isTrue);
      expect(isNodeVisible(context, hidden), isFalse);
    });

    test('resolves ui: references through local params', () {
      final context = UiRenderContext(
        controller: _TestController(),
        store: _store(),
        registry: ZfaWidgetRegistry.defaultRegistry(),
        document: _document(initialLocalParams: {'show': true}),
      );

      expect(
        isNodeVisible(
          context,
          const ZfaTextNode.fromTrusted(
            contractId: 'display.shown',
            text: 'shown',
            visibleWhen: 'ui:/show == true',
          ),
        ),
        isTrue,
      );
    });
  });

  group('UiRenderContext.dispose', () {
    const node = ZfaTextNode.fromTrusted(
      contractId: 'display.visible',
      text: 'visible',
      visibleWhen: 'ui:/show == true',
    );

    UiRenderContext context() => UiRenderContext(
      controller: _TestController(),
      store: _store(),
      registry: ZfaWidgetRegistry.defaultRegistry(),
      document: _document(initialLocalParams: {'show': true}),
    );

    test('tears down the ZfaComputed of every cached visibility', () {
      final render = context();
      expect(render.isNodeVisible(node), isTrue);
      final expression = render.cachedVisibilityExpressions.single;

      render.dispose();

      expect(
        () => expression.value.value,
        throwsStateError,
        reason: 'a disposed context must dispose the computed it minted',
      );
    });

    test('repeated lifecycles leave no live computed behind', () {
      for (var lifecycle = 0; lifecycle < 3; lifecycle++) {
        final render = context();
        expect(render.isNodeVisible(node), isTrue);
        final expression = render.cachedVisibilityExpressions.single;

        render.dispose();
        render.dispose(); // idempotent

        expect(
          () => expression.value.value,
          throwsStateError,
          reason: 'lifecycle $lifecycle leaked its ZfaComputed',
        );
      }
    });
  });

  group('ZfaBindingResolver', () {
    test('dispose drops every cache and is idempotent', () {
      final store = _store();
      final resolver = ZfaBindingResolver(owner: Object(), store: store)
        ..registerType(
          UiScreenDocument.descriptor,
          resolvePath: UiScreenDocument.resolvePath,
        );

      final before = resolver.documentFor('UiScreenDocument', 'home');
      expect(before, isNotNull);
      resolver.dispose();
      resolver.dispose();
      expect(resolver.documentFor('UiScreenDocument', 'home'), isNull);
      expect(resolver.bindingType('UiScreenDocument'), isNull);

      // Re-registering the type proves the document cache itself was dropped:
      // a surviving entry would hand back the pre-dispose instance, while a
      // rebuilt one is a new instance.
      resolver.registerType(
        UiScreenDocument.descriptor,
        resolvePath: UiScreenDocument.resolvePath,
      );
      final after = resolver.documentFor('UiScreenDocument', 'home');
      expect(after, isNotNull);
      expect(identical(before, after), isFalse);
    });
  });

  group('UiScreenRenderer', () {
    testWidgets('reuses its render context across rebuilds', (tester) async {
      final identities = <int>[];
      final registry = ZfaWidgetRegistry.defaultRegistry()
        ..registerSlot('test.probe', (context, node) {
          identities.add(identityHashCode(context.localParams));
          return const SizedBox.shrink();
        });
      final document = _document(
        root: SlotUiNode.fromTrusted(
          contractId: 'slot.probe',
          slotName: 'test.probe',
        ),
      );
      final controller = _TestController();
      final store = _store();

      Widget build() => Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: UiScreenRenderer.fromDocument(
            document,
            controller: controller,
            store: store,
            registry: registry,
          ),
        ),
      );

      await tester.pumpWidget(build());
      await tester.pumpWidget(build());

      expect(identities.length, 2);
      // localParams is cached per context: an identical id proves the same
      // context served both builds.
      expect(identities.first, identities.last);
    });
  });
}
