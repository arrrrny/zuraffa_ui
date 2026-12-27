// Issue #429 (bug): `LiveUiScreenRenderer` must resolve `local:` bindings in
// X-Ray capture even when a host `widget.resolver` is supplied.
//
// Bug: `_captureXrayTree` used `widget.resolver ?? _xrayResolver`, so a host
// resolver bypassed the document-scoped fallback and `local:` bindings (which
// the host may not own, e.g. it has no `initialLocalParams`) captured with a
// null `resolvedText`. After the fix the capture routes `local:` to the
// document-scoped fallback and every other scheme to the host resolver.
//
// The host resolver here handles `store:` (so a store-bound node still resolves
// through it) but has empty local params (so it cannot resolve `local:`), which
// is exactly the case the bug got wrong.
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_seam.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/widgets/live_ui_screen_renderer.dart';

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

/// The document under test: a `store:`-bound metric and a
/// `local:`-bound metric.
UiScreenDocument _document() => UiScreenDocument.fromTrusted(
  screenId: 'home',
  title: 'Store Bound',
  schemaVersion: 1,
  initialLocalParams: const <String, Object?>{
    'score': <String, Object?>{'total': '82 / 100'},
  },
  root: ZfaColumnNode.fromTrusted(
    contractId: 'root',
    children: [
      // Resolves through the host resolver's store (`store:UiScreenDocument/home/title`).
      const ZfaMetricNode.fromTrusted(
        contractId: 'store.metric',
        label: 'store bound',
        bind: 'store:UiScreenDocument/home/title',
      ),
      // Resolves through the document-scoped fallback (`local:/score/total`).
      const ZfaMetricNode.fromTrusted(
        contractId: 'local.metric',
        label: 'local bound',
        bind: 'local:/score/total',
      ),
    ],
  ),
);

void main() {
  testWidgets(
    'capture resolves store: and local: nodes when a host resolver is supplied',
    (WidgetTester tester) async {
      final store = ZfaStore(
        registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
          UiScreenDocument.descriptor,
        ]),
      );
      final document = _document();
      store.upsert(UiScreenDocument.descriptor, document);

      // Host resolver: owns the store (resolves store:) but has empty local
      // params (cannot resolve local:) — the case the bug got wrong.
      final hostResolver =
          ZfaBindingResolver(
            owner: Object(),
            store: store,
            localParams: () => const <String, Object?>{},
          )..registerType(
            UiScreenDocument.descriptor,
            resolvePath: UiScreenDocument.resolvePath,
          );

      // Precondition: the fixture itself must resolve through the host
      // resolver, so a red here isolates the `local:` bug and not a broken
      // `store:` key.
      expect(
        store.document(UiScreenDocument.descriptor, 'home'),
        isNotNull,
        reason: 'document must be stored under its screenId key',
      );
      expect(
        hostResolver.bind('store:UiScreenDocument/home/title').value,
        'Store Bound',
        reason: 'host resolver must resolve store:UiScreenDocument/home/title',
      );

      await tester.pumpWidget(
        ShadTheme(
          data: ShadThemeData(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(),
              child: LiveUiScreenRenderer(
                screenId: document.screenId,
                controller: _TestController(),
                store: store,
                resolver: hostResolver,
              ),
            ),
          ),
        ),
      );

      final probe = ZfaXraySeam.activeProbe;
      expect(
        probe,
        isNotNull,
        reason: 'the renderer must install an xray probe',
      );
      final json = probe!.treeJson();
      expect(json, isNotNull, reason: 'capture must produce a tree');

      final root =
          (jsonDecode(json!) as Map<String, Object?>)['root']!
              as Map<String, Object?>;
      final storeNode = _findById(root, 'store.metric')!;
      final localNode = _findById(root, 'local.metric')!;

      // The store: node resolves through the host resolver.
      expect(
        storeNode['resolvedText'],
        'Store Bound',
        reason: 'store: must still resolve through the host resolver',
      );

      // The local: node resolves through the document-scoped fallback even
      // though the host resolver does not own the local params (issue #429).
      expect(
        localNode['resolvedText'],
        '82 / 100',
        reason:
            'local: must resolve via the document-scoped fallback when a '
            'host resolver is supplied (was null before the fix)',
      );
    },
  );
}

Map<String, Object?>? _findById(Map<String, Object?> node, String id) {
  if (node['id'] == id) return node;
  final children = node['children'];
  if (children is List) {
    for (final child in children) {
      if (child is Map<String, Object?>) {
        final found = _findById(child, id);
        if (found != null) return found;
      }
    }
  }
  return null;
}
