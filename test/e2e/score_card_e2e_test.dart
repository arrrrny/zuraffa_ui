// #267: end-to-end agent-synthesized Score Card.
//
// A standalone raw JSON document carries its scored criteria rows in
// `initialLocalParams`; no Dart entity is compiled for them and the store's
// registry holds only the screen type. The document goes through the real
// boundary parser, renders through UiScreenRenderer.fromWire, morphs through
// LiveUiScreenRenderer when a patch replaces its local parameters, and its
// buttons dispatch intents scoped to the inline rows.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/boundary/ui_screen_boundary_parser.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/widgets/live_ui_screen_renderer.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';

Map<String, Object?> _scoreCardWire() =>
    jsonDecode(
          File(
            'test/schema/fixtures/score_card_screen.json',
          ).readAsStringSync(),
        )
        as Map<String, Object?>;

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

  final List<String> dispatched = <String>[];

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async {
    dispatched.add((intent as _TestIntent).id);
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

/// One raw Score Card: a store with only the screen type, a resolver whose
/// `local:` provider reads the live document, and an action dispatcher.
final class _Harness {
  _Harness(this.wire) {
    _owner = Object();
    store = ZfaStore(
      registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
        UiScreenDocument.descriptor,
      ]),
    );
    final parsed = const UiScreenBoundaryParser().parse(wire);
    document = switch (parsed) {
      BoundaryOk<UiScreenDocument>(:final value) => value,
      BoundaryErr<UiScreenDocument>(:final violations) => throw StateError(
        'score card rejected: ${violations.first.path} expected '
        '${violations.first.expected}, got ${violations.first.actual}',
      ),
    };
    store.upsert(UiScreenDocument.descriptor, document);
    screen = store.document<UiScreenDocument>(
      UiScreenDocument.descriptor,
      document.screenId,
    );
    resolver = ZfaBindingResolver(
      owner: _owner,
      store: store,
      // Reading the document's computed inside the binding effect subscribes
      // it to the screen's revision, so a patch re-reads the pointer.
      localParams: () =>
          screen.value?.initialLocalParams ?? const <String, Object?>{},
    );
    intents = _TestIntentController();
    actions = UiActionDispatcher(
      codecs: ZfaIntentCodecRegistry(
        decoders: <String, ZfaIntentDecoder>{'test_intent': _testDecoder},
      ),
      controller: intents,
    );
  }

  final Map<String, Object?> wire;
  late final Object _owner;
  late final ZfaStore store;
  late final UiScreenDocument document;
  late final ZfaDocument<UiScreenDocument> screen;
  late final ZfaBindingResolver resolver;
  late final _TestIntentController intents;
  late final UiActionDispatcher actions;

  Future<void> pumpStatic(WidgetTester tester) async {
    _size(tester);
    await tester.pumpWidget(
      ShadTheme(
        data: ShadThemeData(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(),
            child: UiScreenRenderer.fromWire(
              wire,
              controller: _TestController(),
              store: store,
              resolver: resolver,
              actions: actions,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> pumpLive(WidgetTester tester) async {
    _size(tester);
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
              resolver: resolver,
              actions: actions,
            ),
          ),
        ),
      ),
    );
  }

  /// Replaces the document's local parameters the way a live frame patches
  /// them: through the store, never by reaching into the rendered widgets.
  void patchLocalParams(Map<String, Object?> params) {
    store.patch<UiScreenDocument>(
      UiScreenDocument.descriptor,
      document.screenId,
      UiScreenDocumentPatch().withInitialLocalParams(params),
    );
  }

  static void _size(WidgetTester tester) {
    tester.view.physicalSize = const Size(480, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
}

Map<String, Object?> _params({
  String title = 'Aurora Headphones',
  String label = 'Strong buy',
  double summary = 0.76,
  List<Map<String, Object?>> criteria = const <Map<String, Object?>>[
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
    <String, Object?>{
      'id': 'price',
      'label': 'Price',
      'score': 0.55,
      'verdict': 'Fair',
    },
  ],
}) => <String, Object?>{
  'title': title,
  'summary': <String, Object?>{'score': summary, 'label': label},
  'criteria': criteria,
};

void main() {
  group('score card boundary', () {
    test('the standalone raw JSON parses with no compiled entity', () {
      final wire = _scoreCardWire();
      final parsed = const UiScreenBoundaryParser().parse(wire);

      expect(parsed, isA<BoundaryOk<UiScreenDocument>>());
      final document = (parsed as BoundaryOk<UiScreenDocument>).value;
      final criteria = document.initialLocalParams['criteria'];
      expect(criteria, isA<List<Object?>>());
      final rows = criteria! as List<Object?>;
      expect(rows, hasLength(3));
      // The AST sees plain JSON maps: nothing turned a row into an entity.
      expect(rows.first, isA<Map<String, Object?>>());
    });

    test('the boundary accepts local: bindings and rejects a bad scheme', () {
      expect(
        const UiScreenBoundaryParser().parse(_scoreCardWire()).isOk,
        isTrue,
      );

      final broken = _scoreCardWire();
      final root = broken['root']! as Map<String, Object?>;
      final children = (root['children']! as List)
          .whereType<Map<String, Object?>>();
      final criteria = children.firstWhere(
        (child) => child['contractId'] == 'score.criteria',
      );
      criteria['bind'] = 'widgets:/criteria';
      final parsed = const UiScreenBoundaryParser().parse(broken);
      expect(parsed.isOk, isFalse);
      final violations = (parsed as BoundaryErr<UiScreenDocument>).violations;
      expect(
        violations.map((violation) => violation.code),
        contains('unknown_binding_scheme'),
      );
    });
  });

  group('score card rendering', () {
    testWidgets('renders the inline rows and local templates', (tester) async {
      final harness = _Harness(_scoreCardWire());
      await harness.pumpStatic(tester);

      // local: template spans
      expect(find.text('Aurora Headphones'), findsOneWidget);
      expect(find.text('Strong buy (0.76)'), findsOneWidget);
      // One row per inline map, scoped by ${item.<field>}
      expect(find.text('Battery — Best in class'), findsOneWidget);
      expect(find.text('Display — Excellent'), findsOneWidget);
      expect(find.text('Price — Fair'), findsOneWidget);
      expect(find.text('score 0.92'), findsOneWidget);
      expect(find.text('Details'), findsNWidgets(3));
      // Deterministic row keys: the map id, never a store key.
      expect(find.byKey(const ValueKey<Object>('battery')), findsOneWidget);
      expect(find.byKey(const ValueKey<Object>('display')), findsOneWidget);
      expect(find.byKey(const ValueKey<Object>('price')), findsOneWidget);
    });

    testWidgets('triggers actions scoped to the inline rows', (tester) async {
      final harness = _Harness(_scoreCardWire());
      await harness.pumpStatic(tester);

      await tester.tap(find.text('Details').first);
      await tester.pump();
      expect(harness.intents.dispatched, <String>['battery']);

      await tester.tap(find.text('Compare'));
      await tester.pump();
      expect(harness.intents.dispatched, <String>['battery', 'overall']);
    });

    testWidgets('updates live when a patch replaces its local parameters', (
      tester,
    ) async {
      final harness = _Harness(_scoreCardWire());
      await harness.pumpLive(tester);
      expect(find.text('Battery — Best in class'), findsOneWidget);

      harness.patchLocalParams(
        _params(
          title: 'Aurora Headphones Pro',
          label: 'Exceptional',
          summary: 0.9,
          criteria: <Map<String, Object?>>[
            <String, Object?>{
              'id': 'battery',
              'label': 'Battery',
              'score': 0.98,
              'verdict': 'Exceptional',
            },
            <String, Object?>{
              'id': 'display',
              'label': 'Display',
              'score': 0.84,
              'verdict': 'Excellent',
            },
            <String, Object?>{
              'id': 'price',
              'label': 'Price',
              'score': 0.55,
              'verdict': 'Fair',
            },
            <String, Object?>{
              'id': 'design',
              'label': 'Design',
              'score': 0.9,
              'verdict': 'Gorgeous',
            },
          ],
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.text('Aurora Headphones Pro'), findsOneWidget);
      expect(find.text('Exceptional (0.9)'), findsOneWidget);
      expect(find.text('Battery — Exceptional'), findsOneWidget);
      expect(find.text('Battery — Best in class'), findsNothing);
      expect(find.text('Design — Gorgeous'), findsOneWidget);
      expect(find.text('Details'), findsNWidgets(4));
      // Same ids keep the same deterministic row keys across the patch.
      expect(find.byKey(const ValueKey<Object>('design')), findsOneWidget);
    });
  });
}
