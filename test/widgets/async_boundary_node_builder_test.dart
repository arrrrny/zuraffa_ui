// ZUI-013 regression: ZfaAsyncBoundaryNode must select its binding resolver
// through UiRenderContext.bindingResolverFor(node.bind), not the host's
// [resolver] directly. Otherwise a `local:` async boundary is stuck on the
// loading placeholder whenever the host supplies no resolver (issue #512).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/widgets/async_slot/async_boundary_node_builder.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';

final class _Owner {}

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

DisplayUiNode _text(String contractId, String text) =>
    ZfaTextNode.fromTrusted(contractId: contractId, text: text);

AsyncBoundaryUiNode _asyncBoundary({
  required String bind,
  UiNode? loadingNode,
  UiNode? errorNode,
  UiNode? contentNode,
}) => AsyncBoundaryUiNode.fromTrusted(
  contractId: 'async.test',
  bind: bind,
  loadingNode: loadingNode ?? _text('async.loading', 'loading'),
  errorNode: errorNode ?? _text('async.error', 'failed'),
  contentNode: contentNode ?? _text('async.content', 'content'),
);

UiScreenDocument _document(UiNode root, Map<String, Object?> localParams) =>
    UiScreenDocument.fromTrusted(
      screenId: 'home',
      title: 'Home',
      schemaVersion: 1,
      root: root,
      initialLocalParams: localParams,
    );

/// Pumps [root] with NO host resolver — the exact shape of the defect, where
/// every non-`local:` scheme must stay unresolved.
Future<void> pumpWithoutHostResolver(
  WidgetTester tester,
  UiNode root, {
  Map<String, Object?> localParams = const <String, Object?>{},
}) async {
  final store = ZfaStore(
    registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
      UiScreenDocument.descriptor,
    ]),
  );
  final registry = ZfaWidgetRegistry.defaultRegistry();
  await tester.pumpWidget(
    ShadTheme(
      data: ShadThemeData(),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: UiScreenRenderer.fromDocument(
            _document(root, localParams),
            controller: _TestController(),
            store: store,
            registry: registry,
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('ZfaAsyncBoundaryNode resolver selection (issue #512)', () {
    testWidgets(
      'a local: boundary resolves from the document when the host resolver is '
      'null instead of staying on the loading placeholder',
      (tester) async {
        await pumpWithoutHostResolver(
          tester,
          _asyncBoundary(
            bind: 'local:/greeting',
            contentNode: _text('async.content', 'from local binding'),
          ),
          localParams: <String, Object?>{'greeting': 'hi'},
        );

        // Before the fix the node read the null host resolver and rendered the
        // loading placeholder forever; the local: binding must resolve through
        // the document-scoped resolver and render the content template.
        expect(find.byType(ZfaAsyncBoundaryNode), findsOneWidget);
        expect(find.text('from local binding'), findsOneWidget);
        expect(find.text('loading'), findsNothing);
      },
    );

    testWidgets(
      'a domain: binding stays on loading with no host resolver (negative '
      'control: the fix does not over-reach into schemes the host owns)',
      (tester) async {
        await pumpWithoutHostResolver(
          tester,
          _asyncBoundary(
            bind: 'domain:/listIds',
            contentNode: _text('async.content', 'content'),
          ),
        );

        // Non-local schemes still need the host resolver; without one the
        // boundary must not start resolving them out from under the host.
        expect(find.text('loading'), findsOneWidget);
        expect(find.text('content'), findsNothing);
      },
    );

    testWidgets(
      'a host resolver with localParams still resolves a local: boundary '
      '(negative control: the host-priority path is intact after the fix)',
      (tester) async {
        final store = ZfaStore(
          registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
            UiScreenDocument.descriptor,
          ]),
        );
        final host = ZfaBindingResolver(
          owner: _Owner(),
          store: store,
          localParams: () => <String, Object?>{'greeting': 'from host'},
        );
        final registry = ZfaWidgetRegistry.defaultRegistry();
        await tester.pumpWidget(
          ShadTheme(
            data: ShadThemeData(),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: MediaQuery(
                data: const MediaQueryData(),
                child: UiScreenRenderer.fromDocument(
                  _document(
                    _asyncBoundary(
                      bind: 'local:/greeting',
                      // The content template is BOUND to the resolved local:
                      // value so this control observes WHICH resolver won. The
                      // host resolver answers 'greeting' -> 'from host'; the
                      // document fallback (empty local params) would render the
                      // static text instead. A static content template cannot
                      // tell the two apart, which is what made the previous
                      // version vacuous.
                      contentNode: const ZfaTextNode.fromTrusted(
                        contractId: 'async.content',
                        bind: 'local:/greeting',
                        text: 'from local binding',
                      ),
                    ),
                    const <String, Object?>{},
                  ),
                  controller: _TestController(),
                  store: store,
                  registry: registry,
                  resolver: host,
                ),
              ),
            ),
          ),
        );

        // Host priority: the boundary and its bound content resolve through
        // the host resolver, so the host's localParams value is what renders.
        expect(find.text('from host'), findsOneWidget);
        expect(find.text('loading'), findsNothing);
        // The static fallback must not appear — the binding resolved, it did
        // not fall back to the unresolvable default.
        expect(find.text('from local binding'), findsNothing);
      },
    );
  });
}
