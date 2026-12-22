// #267: a collection iterating an inline JSON array.
//
// The rows come from `local:` over the document's own parameters: no entity is
// compiled or registered, the template scopes `${item.<field>}` to each JSON
// map, and the row key is the map's `id` (or its position when it has none).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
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

final class _TestIntent implements ZorphyIntentBase {
  const _TestIntent(this.id);

  final String id;

  String intentDigest() => 'test_intent:$id';
}

final class _TestIntentController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _TestIntentController() : _state = ZfaSignal<Object>(Object(), 0);

  final ZfaSignal<Object> _state;

  final List<ZorphyIntentBase> dispatched = <ZorphyIntentBase>[];

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async {
    dispatched.add(intent);
    return const Result<Object?, AppFailure>.ok(null);
  }

  @override
  void dispose() {}
}

ZfaIntentDecoder _testDecoder = (payload) {
  final id = payload['id'];
  if (id is! String) {
    return BoundaryErr<ZorphyIntentBase>(
      targetType: 'ZorphyIntentBase',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/id',
          expected: 'String',
          actual: id == null ? 'null' : '${id.runtimeType}',
        ),
      ],
    );
  }
  return BoundaryOk<ZorphyIntentBase>(_TestIntent(id));
};

DisplayUiNode _text(String template) => ZfaTextNode.fromTrusted(
  contractId: 'row.text',
  template: template,
);

CollectionUiNode _collection({
  String? collectionType,
  String? bind,
  String? entityType,
  UiNode? itemTemplate,
  List<String>? columns,
  Map<String, Object?>? onRowTapIntent,
}) => CollectionUiNode.fromTrusted(
  contractId: 'collection.${collectionType ?? 'plain'}',
  items: const <UiNode>[],
  collectionType: collectionType,
  bind: bind,
  entityType: entityType,
  itemTemplate: itemTemplate,
  columns: columns,
  onRowTapIntent: onRowTapIntent,
);

const List<Map<String, Object?>> _criteria = <Map<String, Object?>>[
  <String, Object?>{
    'id': 'battery',
    'label': 'Battery',
    'score': 0.92,
    'verdict': 'Best in class',
  },
  <String, Object?>{
    'id': 'display',
    'label': 'Display',
    'score': 0.81,
    'verdict': 'Excellent',
  },
  // No id: the row key is its position.
  <String, Object?>{'label': 'Price', 'score': 0.55, 'verdict': 'Fair'},
];

UiScreenDocument _document(UiNode root) => UiScreenDocument.fromTrusted(
  screenId: 'score-card',
  title: 'Score Card',
  schemaVersion: 8,
  root: root,
  initialLocalParams: const <String, Object?>{'criteria': _criteria},
);

void main() {
  late ZfaStore store;

  setUp(() {
    store = ZfaStore(
      registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
        UiScreenDocument.descriptor,
      ]),
    );
  });

  Future<void> pump(
    WidgetTester tester,
    UiNode root, {
    UiActionDispatcher? actions,
    Size size = const Size(400, 1200),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ShadTheme(
        data: ShadThemeData(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(),
            child: UiScreenRenderer.fromDocument(
              _document(root),
              controller: _TestController(),
              store: store,
              actions: actions,
            ),
          ),
        ),
      ),
    );
  }

  group('local listView', () {
    testWidgets('iterates the inline array with no compiled entity', (
      tester,
    ) async {
      await pump(
        tester,
        _collection(
          collectionType: 'listView',
          bind: 'local:/criteria',
          itemTemplate: _text(r'${item.label}: ${item.score}'),
        ),
      );

      expect(find.text('Battery: 0.92'), findsOneWidget);
      expect(find.text('Display: 0.81'), findsOneWidget);
      expect(find.text('Price: 0.55'), findsOneWidget);
      // Deterministic keys: the map id when present, the position otherwise.
      expect(find.byKey(const ValueKey<Object>('battery')), findsOneWidget);
      expect(find.byKey(const ValueKey<Object>('display')), findsOneWidget);
      expect(find.byKey(const ValueKey<Object>(2)), findsOneWidget);
    });

    testWidgets('a row tap dispatches the template scoped to its map', (
      tester,
    ) async {
      final controller = _TestIntentController();
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry(
          decoders: <String, ZfaIntentDecoder>{'test_intent': _testDecoder},
        ),
        controller: controller,
      );
      await pump(
        tester,
        _collection(
          collectionType: 'listView',
          bind: 'local:/criteria',
          itemTemplate: ZfaColumnNode.fromTrusted(
            contractId: 'row.column',
            children: <UiNode>[
              _text(r'${item.verdict}'),
              InteractiveUiNode.fromTrusted(
                contractId: 'row.button',
                enabled: true,
                interactiveType: 'button',
                label: 'Pick',
                onTapIntent: <String, Object?>{
                  'kind': 'test_intent',
                  'id': r'${item.id}',
                },
              ),
            ],
          ),
        ),
        actions: dispatcher,
      );

      await tester.tap(find.text('Pick').first);
      await tester.pump();
      expect(
        controller.dispatched.map((intent) => (intent as _TestIntent).id),
        <String>['battery'],
      );
    });
  });

  group('local dataTable', () {
    testWidgets('columns read the inline row maps', (tester) async {
      await pump(
        tester,
        _collection(
          collectionType: 'dataTable',
          bind: 'local:/criteria',
          columns: const <String>['/label', '/score'],
        ),
      );

      expect(find.text('Battery'), findsOneWidget);
      expect(find.text('0.92'), findsOneWidget);
      expect(find.text('Display'), findsOneWidget);
      expect(find.text('Fair'), findsNothing);
    });
  });
}
