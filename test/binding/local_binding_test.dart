// #267: the `local:` binding scheme.
//
// Local parameters are the screen document's own inline JSON, so a binding
// resolves an agent-synthesized value without any compiled entity type. The
// resolver reads them through a provider; a provider backed by a signal makes
// the binding reactive.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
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

void main() {
  group('local: resolution', () {
    test('reads a JSON pointer out of the local parameters', () {
      final resolver = ZfaBindingResolver(
        owner: Object(),
        localParams: () => <String, Object?>{
          'title': 'Score card',
          'criteria': <Object?>[
            <String, Object?>{'label': 'Battery', 'score': 0.92},
          ],
        },
      );

      expect(resolver.bind('local:/title').value, 'Score card');
      expect(resolver.bind('local:/criteria/0/score').value, 0.92);
      expect(resolver.bind('local:/nope/deep').value, isNull);
      expect(
        resolver.bind('local:').value,
        isA<Map<String, Object?>>(),
        reason: 'the empty pointer addresses the root',
      );
    });

    test('without local parameters the fault is a missing source', () {
      final resolver = ZfaBindingResolver(owner: Object());
      final bound = resolver.bind('local:/title');
      expect(bound.diagnostic?.fault, ZfaBindingFault.missingSource);
      expect(bound.diagnostic?.binding, 'local:/title');
    });

    test('follows a signal the provider reads', () {
      final owner = Object();
      final params = ZfaSignal<Map<String, Object?>>(owner, <String, Object?>{
        'title': 'first',
      });
      final resolver = ZfaBindingResolver(
        owner: owner,
        localParams: () => params.value,
      );
      final bound = resolver.bind('local:/title');
      var notified = 0;
      final detach = bound.observe(owner, () => notified++);

      expect(bound.value, 'first');
      params.value = <String, Object?>{'title': 'second'};
      expect(bound.value, 'second');
      expect(notified, 1);
      detach();
      bound.dispose();
    });

    test('an unregistered scheme stays an invalid URI', () {
      final resolver = ZfaBindingResolver(owner: Object());
      final bound = resolver.bind('widgets:/card');
      expect(bound.diagnostic?.fault, ZfaBindingFault.unknownScheme);
    });
  });

  group('the render context', () {
    testWidgets('resolves local: from the document when no resolver is given', (
      tester,
    ) async {
      final store = ZfaStore(
        registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
          UiScreenDocument.descriptor,
        ]),
      );
      UiScreenDocument document({required bool show}) =>
          UiScreenDocument.fromTrusted(
            screenId: 'home',
            title: 'Home',
            schemaVersion: 8,
            root: ZfaColumnNode.fromTrusted(
              contractId: 'root',
              children: const <UiNode>[
                ZfaTextNode.fromTrusted(
                  contractId: 'child',
                  text: 'visible',
                  visibleWhen: 'local:/show',
                ),
              ],
            ),
            initialLocalParams: <String, Object?>{'show': show},
          );

      Future<void> pump(UiScreenDocument document) => tester.pumpWidget(
        ShadTheme(
          data: ShadThemeData(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(),
              child: UiScreenRenderer.fromDocument(
                document,
                controller: _TestController(),
                store: store,
                registry: ZfaWidgetRegistry.defaultRegistry(),
              ),
            ),
          ),
        ),
      );

      await pump(document(show: true));
      expect(find.text('visible'), findsOneWidget);

      await pump(document(show: false));
      expect(find.text('visible'), findsNothing);
    });
  });
}
