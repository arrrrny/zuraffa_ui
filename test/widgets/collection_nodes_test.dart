// ZUI-012: the collection renderers.
//
// Every assertion drives the real render path through UiScreenRenderer and the
// default registry: rows come from a bound store query or a domain slice of
// principal keys, the item template is scoped per row, a one-entity patch
// rebuilds one row, and a table header sorts through the entity's
// `resolvePath` lens while dispatching its SortSpec intent.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_bound_builder.dart';
import 'package:zuraffa_ui/src/binding/zfa_item_scope.dart';
import 'package:zuraffa_ui/src/components/table.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_element.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_tree.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_template.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';

/// JSON-Pointer unescape (`~0` → `~`, `~1` → `/`) in one RFC 6901 pass.
String _unescapeJsonPointer(String token) => token.replaceAllMapped(
  RegExp('~([01])'),
  (Match m) => m.group(1) == '1' ? '/' : '~',
);

/// Resolves `UiScreenDocument` pointers and, in addition, descends into the
/// `initialLocalParams` map by JSON-Pointer-unescaped key, so a column can aim
/// at a map key containing `~`, `/`, a space or `%` — the special characters
/// the cell-binding encoder has to escape.
ZorphyLens<UiScreenDocument, Object?>? _resolveWithMapKeys(String pointer) {
  const prefix = '/initialLocalParams/';
  if (pointer.startsWith(prefix)) {
    final key = _unescapeJsonPointer(pointer.substring(prefix.length));
    return ZorphyLens<UiScreenDocument, Object?>(
      path: pointer,
      get: (doc) => doc.initialLocalParams[key],
      set: (doc, value) => doc.copyWith(
        initialLocalParams: <String, Object?>{
          ...doc.initialLocalParams,
          key: value,
        },
      ),
    );
  }
  return UiScreenDocument.resolvePath(pointer);
}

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

/// Decodes `{kind: test_intent, id: …}`, or a SortSpec payload
/// (`field` + `direction`) as `<field>:<direction>`.
ZfaIntentDecoder _testDecoder = (payload) {
  final id = payload['id'];
  final field = payload['field'];
  final direction = payload['direction'];
  final resolved = id ?? (field == null ? null : '$field:$direction');
  if (resolved is! String) {
    return BoundaryErr<ZorphyIntentBase>(
      targetType: 'ZorphyIntentBase',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/id',
          expected: 'String',
          actual: resolved == null ? 'null' : '${resolved.runtimeType}',
        ),
      ],
    );
  }
  return BoundaryOk<ZorphyIntentBase>(_TestIntent(resolved));
};

/// Per-row build counts, keyed by the row's `screenId`.
final Map<String, int> _rowBuilds = <String, int>{};

/// A row template that counts its own builds from the item scope.
class _CountingRow extends StatelessWidget {
  const _CountingRow();

  @override
  Widget build(BuildContext context) {
    final item = ZfaItemScope.itemOf(context);
    final id = '${item['screenId']}';
    _rowBuilds[id] = (_rowBuilds[id] ?? 0) + 1;
    return Text('row $id ${item['title']}');
  }
}

UiScreenDocument _entity(String id, {String title = '', int version = 1}) =>
    UiScreenDocument.fromTrusted(
      screenId: id,
      title: title,
      schemaVersion: version,
      root: const ZfaTextNode.fromTrusted(
        contractId: 'root',
        text: 'root',
      ),
      initialLocalParams: const <String, Object?>{},
    );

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
  Map<String, Object?>? sortIntent,
  Map<String, Object?>? onRowTapIntent,
  List<UiNode> items = const <UiNode>[],
}) => CollectionUiNode.fromTrusted(
  contractId: 'collection.${collectionType ?? 'plain'}',
  items: items,
  collectionType: collectionType,
  bind: bind,
  entityType: entityType,
  itemTemplate: itemTemplate,
  columns: columns,
  sortIntent: sortIntent,
  onRowTapIntent: onRowTapIntent,
);

void main() {
  late ZfaStore store;
  late ZfaBindingResolver resolver;

  setUp(() {
    _rowBuilds.clear();
    store = ZfaStore(
      registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
        UiScreenDocument.descriptor,
      ]),
    );
    resolver = ZfaBindingResolver(owner: Object(), store: store);
    resolver.registerType(
      UiScreenDocument.descriptor,
      resolvePath: UiScreenDocument.resolvePath,
    );
  });

  Future<void> pump(
    WidgetTester tester,
    UiNode root, {
    ZfaWidgetRegistry? registry,
    ZfaBindingResolver? bindingResolver,
    UiActionDispatcher? actions,
    Size size = const Size(390, 844),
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
              UiScreenDocument.fromTrusted(
                screenId: 'home',
                title: 'Home',
                schemaVersion: 1,
                root: root,
                initialLocalParams: const <String, Object?>{},
              ),
              controller: _TestController(),
              store: store,
              registry: registry,
              resolver: bindingResolver ?? resolver,
              actions: actions,
            ),
          ),
        ),
      ),
    );
  }

  UiActionDispatcher dispatcher(_TestIntentController controller) =>
      UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry(
          decoders: <String, ZfaIntentDecoder>{'test_intent': _testDecoder},
        ),
        controller: controller,
      );

  group('ZfaListViewNode', () {
    testWidgets('renders the item template once per entity, scoped', (
      tester,
    ) async {
      store.upsert(UiScreenDocument.descriptor, _entity('a', title: 'Alpha'));
      store.upsert(UiScreenDocument.descriptor, _entity('b', title: 'Beta'));
      await pump(
        tester,
        _collection(
          collectionType: 'listView',
          bind: 'store-query:UiScreenDocument',
          itemTemplate: _text(r'${item.screenId}: ${item.title}'),
        ),
      );

      expect(find.text('a: Alpha'), findsOneWidget);
      expect(find.text('b: Beta'), findsOneWidget);
      expect(find.byKey(const ValueKey<Object>('a')), findsOneWidget);
      expect(find.byKey(const ValueKey<Object>('b')), findsOneWidget);
    });

    testWidgets('marks every row with its keyed contract id', (tester) async {
      store.upsert(UiScreenDocument.descriptor, _entity('a', title: 'Alpha'));
      store.upsert(UiScreenDocument.descriptor, _entity('b', title: 'Beta'));
      await pump(
        tester,
        _collection(
          collectionType: 'listView',
          bind: 'store-query:UiScreenDocument',
          itemTemplate: _text(r'${item.screenId}'),
        ),
      );

      final markers = tester
          .widgetList<ZfaContractMarker>(find.byType(ZfaContractMarker))
          .map((marker) => marker.contractId);
      expect(markers, contains('collection.listView[a]'));
      expect(markers, contains('collection.listView[b]'));
    });

    testWidgets('row-qualifies every template marker by principal key', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      store.upsert(UiScreenDocument.descriptor, _entity('a', title: 'Alpha'));
      store.upsert(UiScreenDocument.descriptor, _entity('b', title: 'Beta'));
      await pump(
        tester,
        _collection(
          collectionType: 'listView',
          bind: 'store-query:UiScreenDocument',
          itemTemplate: _text(r'${item.screenId}'),
        ),
      );

      // The template marker repeats per row; the row scope qualifies it, so
      // row N is uniquely addressable instead of every row reusing one id.
      expect(find.bySemanticsIdentifier('row.text[a]'), findsOneWidget);
      expect(find.bySemanticsIdentifier('row.text[b]'), findsOneWidget);
      final rows = tester
          .widgetList<ZfaContractMarker>(find.byType(ZfaContractMarker))
          .where((marker) => marker.templateContractId == 'collection.listView')
          .toList();
      expect(rows.map((marker) => marker.rowKey), ['a', 'b']);
      expect(
        rows.map((marker) => marker.contractId),
        ['collection.listView[a]', 'collection.listView[b]'],
      );
      semantics.dispose();
    });

    testWidgets('xray captures each row with its resolved text', (
      tester,
    ) async {
      store.upsert(UiScreenDocument.descriptor, _entity('a', title: 'Alpha'));
      store.upsert(UiScreenDocument.descriptor, _entity('b', title: 'Beta'));
      await pump(
        tester,
        _collection(
          collectionType: 'listView',
          bind: 'store-query:UiScreenDocument',
          itemTemplate: _text(r'${item.screenId}: ${item.title}'),
        ),
      );

      final snapshot = ZfaXrayElementCapture.capture(
        tester.element(find.byType(UiScreenRenderer)),
        context: const ZfaXrayCaptureContext(locale: 'en'),
      );

      final rowA = snapshot.byContractId['row.text[a]']!;
      expect(rowA.resolvedText, 'a: Alpha');
      expect(rowA.templateContractId, 'collection.listView');
      expect(rowA.rowKey, 'a');
      expect(rowA.bounds, isNotNull);
      final rowB = snapshot.byContractId['row.text[b]']!;
      expect(rowB.resolvedText, 'b: Beta');
      expect(rowA.bounds, isNot(rowB.bounds));
    });

    testWidgets('a one-entity patch rebuilds only that row', (tester) async {
      const count = 100;
      for (var index = 0; index < count; index++) {
        store.upsert(
          UiScreenDocument.descriptor,
          _entity('item-$index', title: 'Title $index'),
        );
      }
      final registry = ZfaWidgetRegistry.defaultRegistry()
        ..registerSlot('row.counter', (context, node) => const _CountingRow());
      await pump(
        tester,
        _collection(
          collectionType: 'listView',
          bind: 'store-query:UiScreenDocument',
          itemTemplate: SlotUiNode.fromTrusted(
            contractId: 'row.slot',
            slotName: 'row.counter',
          ),
        ),
        registry: registry,
        size: const Size(400, 8000),
      );
      expect(_rowBuilds.length, count);
      final before = Map<String, int>.of(_rowBuilds);

      store.patch(
        UiScreenDocument.descriptor,
        'item-42',
        UiScreenDocumentPatch().withTitle('Patched'),
      );
      await tester.pump();

      expect(
        _rowBuilds['item-42'],
        before['item-42']! + 1,
        reason: 'the patched row must rebuild',
      );
      var delta = 0;
      for (final entry in _rowBuilds.entries) {
        delta += entry.value - (before[entry.key] ?? 0);
      }
      expect(delta, 1, reason: 'exactly one row may rebuild');
      expect(find.text('row item-42 Patched'), findsOneWidget);
    });

    testWidgets('a domain slice of principal keys resolves each entity', (
      tester,
    ) async {
      store.upsert(UiScreenDocument.descriptor, _entity('a', title: 'Alpha'));
      store.upsert(UiScreenDocument.descriptor, _entity('b', title: 'Beta'));
      final owner = Object();
      final domainState = ZfaDomainState()
        ..register(
          '/ids',
          ZfaSignal<Object?>(owner, <Object?>['a', 'b']),
        );
      final scoped =
          ZfaBindingResolver(
            owner: owner,
            store: store,
            domainState: domainState,
          )..registerType(
            UiScreenDocument.descriptor,
            resolvePath: UiScreenDocument.resolvePath,
          );

      await pump(
        tester,
        _collection(
          collectionType: 'listView',
          bind: 'domain:/ids',
          entityType: 'UiScreenDocument',
          itemTemplate: _text(r'${item.screenId}: ${item.title}'),
        ),
        bindingResolver: scoped,
      );

      expect(find.text('a: Alpha'), findsOneWidget);
      expect(find.text('b: Beta'), findsOneWidget);
    });

    testWidgets('a duplicated principal key keeps the real store address', (
      tester,
    ) async {
      store.upsert(UiScreenDocument.descriptor, _entity('a', title: 'Alpha'));
      final owner = Object();
      final domainState = ZfaDomainState()
        ..register(
          '/ids',
          ZfaSignal<Object?>(owner, <Object?>['a', 'a']),
        );
      final scoped =
          ZfaBindingResolver(
            owner: owner,
            store: store,
            domainState: domainState,
          )..registerType(
            UiScreenDocument.descriptor,
            resolvePath: UiScreenDocument.resolvePath,
          );

      await pump(
        tester,
        _collection(
          collectionType: 'listView',
          bind: 'domain:/ids',
          entityType: 'UiScreenDocument',
          itemTemplate: _text(r'${item.screenId}: ${item.title}'),
        ),
        bindingResolver: scoped,
      );

      // The disambiguated identity must not replace the store address: both
      // rows resolve the same entity.
      expect(find.text('a: Alpha'), findsNWidgets(2));
      expect(find.byKey(const ValueKey<Object>('a')), findsOneWidget);
      expect(find.byKey(const ValueKey<Object>('a@1')), findsOneWidget);
    });

    testWidgets('the template item map addresses nested dot paths', (
      tester,
    ) async {
      expect(readItemPath(const <String, Object?>{'a': 1}, 'a'), 1);
      expect(
        readItemPath(const <String, Object?>{
          'tags': <Object?>['x', 'y'],
        }, 'tags.1'),
        'y',
      );
      expect(readItemPath(const <String, Object?>{}, 'missing'), isNull);
    });

    testWidgets('a bounded viewport virtualizes instead of shrink-wrapping', (
      tester,
    ) async {
      store.upsert(UiScreenDocument.descriptor, _entity('a', title: 'Alpha'));
      await pump(
        tester,
        _collection(
          collectionType: 'listView',
          bind: 'store-query:UiScreenDocument',
          itemTemplate: _text(r'${item.title}'),
        ),
      );

      final list = tester.widget<ListView>(find.byType(ListView));
      expect(list.shrinkWrap, isFalse);
      expect(list.physics, isNot(isA<NeverScrollableScrollPhysics>()));
    });

    testWidgets('an unbounded viewport keeps the shrink-wrap fallback', (
      tester,
    ) async {
      store.upsert(UiScreenDocument.descriptor, _entity('a', title: 'Alpha'));
      await pump(
        tester,
        ZfaColumnNode.fromTrusted(
          contractId: 'column.root',
          children: [
            _collection(
              collectionType: 'listView',
              bind: 'store-query:UiScreenDocument',
              itemTemplate: _text(r'${item.title}'),
            ),
          ],
        ),
      );

      final list = tester.widget<ListView>(find.byType(ListView));
      expect(list.shrinkWrap, isTrue);
      expect(list.physics, isA<NeverScrollableScrollPhysics>());
    });
  });

  group('ZfaDataTableNode', () {
    testWidgets('renders one cell per column through the row lens', (
      tester,
    ) async {
      store.upsert(UiScreenDocument.descriptor, _entity('a', title: 'Alpha'));
      store.upsert(UiScreenDocument.descriptor, _entity('b', title: 'Beta'));
      await pump(
        tester,
        _collection(
          collectionType: 'dataTable',
          bind: 'store-query:UiScreenDocument',
          columns: const <String>['/title'],
        ),
      );

      expect(find.text('title'), findsOneWidget);
      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Beta'), findsOneWidget);
    });

    testWidgets('xray captures each table row with its resolved cell text', (
      tester,
    ) async {
      store.upsert(UiScreenDocument.descriptor, _entity('a', title: 'Alpha'));
      store.upsert(UiScreenDocument.descriptor, _entity('b', title: 'Beta'));
      await pump(
        tester,
        _collection(
          collectionType: 'dataTable',
          bind: 'store-query:UiScreenDocument',
          columns: const <String>['/title'],
        ),
      );

      final snapshot = ZfaXrayElementCapture.capture(
        tester.element(find.byType(UiScreenRenderer)),
        context: const ZfaXrayCaptureContext(locale: 'en'),
      );

      expect(
        snapshot.byContractId.keys,
        containsAll(<String>[
          'collection.dataTable[a#/title]',
          'collection.dataTable[b#/title]',
        ]),
      );
      final rowA = snapshot.byContractId['collection.dataTable[a#/title]']!;
      final rowB = snapshot.byContractId['collection.dataTable[b#/title]']!;
      expect(rowA.resolvedText, contains('Alpha'));
      expect(rowB.resolvedText, contains('Beta'));
      expect(rowA.rowKey, 'a');
      expect(rowA.bounds, isNotNull);
      expect(rowB.bounds, isNotNull);
    });

    testWidgets('a header tap sorts by the lens and dispatches the SortSpec', (
      tester,
    ) async {
      store.upsert(UiScreenDocument.descriptor, _entity('a', title: 'B'));
      store.upsert(UiScreenDocument.descriptor, _entity('b', title: 'A'));
      store.upsert(UiScreenDocument.descriptor, _entity('c', title: 'C'));
      final controller = _TestIntentController();
      await pump(
        tester,
        _collection(
          collectionType: 'dataTable',
          bind: 'store-query:UiScreenDocument',
          columns: const <String>['/title'],
          sortIntent: const <String, Object?>{
            'kind': 'test_intent',
            'field': r'${sort.field}',
            'direction': r'${sort.direction}',
          },
        ),
        actions: dispatcher(controller),
      );
      await tester.tap(find.text('title'));
      await tester.pump();

      expect(
        intentDigestOf(controller.dispatched.single),
        'test_intent:/title:asc',
      );
      expect(
        tester.getTopLeft(find.text('A')).dy,
        lessThan(tester.getTopLeft(find.text('B')).dy),
      );
      expect(
        tester.getTopLeft(find.text('B')).dy,
        lessThan(tester.getTopLeft(find.text('C')).dy),
      );

      await tester.tap(find.text('title'));
      await tester.pump();

      expect(
        intentDigestOf(controller.dispatched.last),
        'test_intent:/title:desc',
      );
      expect(
        tester.getTopLeft(find.text('C')).dy,
        lessThan(tester.getTopLeft(find.text('B')).dy),
      );
      expect(
        tester.getTopLeft(find.text('B')).dy,
        lessThan(tester.getTopLeft(find.text('A')).dy),
      );
    });

    testWidgets('a patch to the sort field re-orders the table', (
      tester,
    ) async {
      store.upsert(UiScreenDocument.descriptor, _entity('a', title: 'B'));
      store.upsert(UiScreenDocument.descriptor, _entity('b', title: 'A'));
      await pump(
        tester,
        _collection(
          collectionType: 'dataTable',
          bind: 'store-query:UiScreenDocument',
          columns: const <String>['/title'],
        ),
      );
      await tester.tap(find.text('title'));
      await tester.pump();
      expect(
        tester.getTopLeft(find.text('A')).dy,
        lessThan(tester.getTopLeft(find.text('B')).dy),
      );

      store.patch(
        UiScreenDocument.descriptor,
        'a',
        UiScreenDocumentPatch().withTitle('0'),
      );
      await tester.pump();

      // No header tap: the patched sort value alone must re-order the rows.
      expect(
        tester.getTopLeft(find.text('0')).dy,
        lessThan(tester.getTopLeft(find.text('A')).dy),
      );
    });

    testWidgets('a row tap dispatches the selection intent scoped to it', (
      tester,
    ) async {
      store.upsert(UiScreenDocument.descriptor, _entity('a', title: 'Alpha'));
      final controller = _TestIntentController();
      await pump(
        tester,
        _collection(
          collectionType: 'dataTable',
          bind: 'store-query:UiScreenDocument',
          columns: const <String>['/title'],
          onRowTapIntent: const <String, Object?>{
            'kind': 'test_intent',
            'id': r'${item.screenId}',
          },
        ),
        actions: dispatcher(controller),
      );

      await tester.tap(find.text('Alpha'));
      await tester.pump();

      expect(intentDigestOf(controller.dispatched.single), 'test_intent:a');
    });

    testWidgets('an unresolvable column is not a sort target', (tester) async {
      store.upsert(UiScreenDocument.descriptor, _entity('a', title: 'Alpha'));
      final controller = _TestIntentController();
      await pump(
        tester,
        _collection(
          collectionType: 'dataTable',
          bind: 'store-query:UiScreenDocument',
          columns: const <String>['/missing'],
          sortIntent: const <String, Object?>{
            'kind': 'test_intent',
            'field': r'${sort.field}',
            'direction': r'${sort.direction}',
          },
        ),
        actions: dispatcher(controller),
      );

      await tester.tap(find.text('missing'));
      await tester.pump();

      expect(controller.dispatched, isEmpty);
    });

    testWidgets('a bounded viewport renders the virtualized ShadTable', (
      tester,
    ) async {
      store.upsert(UiScreenDocument.descriptor, _entity('a', title: 'Alpha'));
      await pump(
        tester,
        _collection(
          collectionType: 'dataTable',
          bind: 'store-query:UiScreenDocument',
          columns: const <String>['/title'],
        ),
      );

      expect(find.byType(ShadTable), findsOneWidget);
      expect(find.text('Alpha'), findsOneWidget);
    });

    testWidgets('an unbounded viewport keeps the column fallback', (
      tester,
    ) async {
      store.upsert(UiScreenDocument.descriptor, _entity('a', title: 'Alpha'));
      await pump(
        tester,
        ZfaColumnNode.fromTrusted(
          contractId: 'column.root',
          children: [
            _collection(
              collectionType: 'dataTable',
              bind: 'store-query:UiScreenDocument',
              columns: const <String>['/title'],
            ),
          ],
        ),
      );

      expect(find.byType(ShadTable), findsNothing);
      expect(find.text('Alpha'), findsOneWidget);
    });

    testWidgets('a non-String principal key still binds reactively', (
      tester,
    ) async {
      final owner = Object();
      final domainState = ZfaDomainState()
        ..register(
          '/ids',
          ZfaSignal<Object?>(owner, <Object?>[1, 2]),
        );
      final scoped =
          ZfaBindingResolver(
            owner: owner,
            store: store,
            domainState: domainState,
          )..registerType(
            UiScreenDocument.descriptor,
            resolvePath: UiScreenDocument.resolvePath,
          );
      await pump(
        tester,
        _collection(
          collectionType: 'dataTable',
          bind: 'domain:/ids',
          entityType: 'UiScreenDocument',
          columns: const <String>['/title'],
        ),
        bindingResolver: scoped,
      );

      // One bound cell per row: an int key must not fall back to static text.
      expect(find.byType(ZfaBoundBuilder), findsNWidgets(2));
    });

    testWidgets('a non-slash column sorts and matches the slash form', (
      tester,
    ) async {
      // The issue's 'price' is illustrative: the fixture entity has no price
      // field, so the numeric path uses schemaVersion (the string path is
      // covered by the existing '/title' test). The path FORM — no leading
      // '/' — is what is under test, and it must canonicalize identically.
      store.upsert(
        UiScreenDocument.descriptor,
        _entity('a', title: 'C', version: 3),
      );
      store.upsert(
        UiScreenDocument.descriptor,
        _entity('b', title: 'A'),
      );
      store.upsert(
        UiScreenDocument.descriptor,
        _entity('c', title: 'B', version: 2),
      );
      final controller = _TestIntentController();
      final sortIntent = <String, Object?>{
        'kind': 'test_intent',
        'field': r'${sort.field}',
        'direction': r'${sort.direction}',
      };

      await pump(
        tester,
        _collection(
          collectionType: 'dataTable',
          bind: 'store-query:UiScreenDocument',
          columns: const <String>['schemaVersion'],
          sortIntent: sortIntent,
        ),
        actions: dispatcher(controller),
      );
      await tester.tap(find.text('schemaVersion'));
      await tester.pump();

      // Ascending numeric: b(1), c(2), a(3).
      expect(
        tester.getTopLeft(find.text('1')).dy,
        lessThan(tester.getTopLeft(find.text('2')).dy),
      );
      expect(
        tester.getTopLeft(find.text('2')).dy,
        lessThan(tester.getTopLeft(find.text('3')).dy),
      );
      // The non-slash path is canonicalized to '/schemaVersion' in the SortSpec.
      expect(
        intentDigestOf(controller.dispatched.last),
        'test_intent:/schemaVersion:asc',
      );

      await tester.tap(find.text('schemaVersion'));
      await tester.pump();

      // Descending: a(3), c(2), b(1).
      expect(
        tester.getTopLeft(find.text('3')).dy,
        lessThan(tester.getTopLeft(find.text('2')).dy),
      );
      expect(
        intentDigestOf(controller.dispatched.last),
        'test_intent:/schemaVersion:desc',
      );

      // The slash form behaves identically.
      final slashController = _TestIntentController();
      await pump(
        tester,
        _collection(
          collectionType: 'dataTable',
          bind: 'store-query:UiScreenDocument',
          columns: const <String>['/schemaVersion'],
          sortIntent: sortIntent,
        ),
        actions: dispatcher(slashController),
      );
      await tester.tap(find.text('schemaVersion'));
      await tester.pump();
      expect(
        tester.getTopLeft(find.text('1')).dy,
        lessThan(tester.getTopLeft(find.text('2')).dy),
      );
      expect(
        intentDigestOf(slashController.dispatched.single),
        'test_intent:/schemaVersion:asc',
      );
    });

    testWidgets(
      'a special-character column pointer binds and shows the value',
      (tester) async {
        final scoped = ZfaBindingResolver(owner: Object(), store: store)
          ..registerType(
            UiScreenDocument.descriptor,
            resolvePath: _resolveWithMapKeys,
          );
        store.upsert(
          UiScreenDocument.descriptor,
          UiScreenDocument.fromTrusted(
            screenId: 'a',
            title: 'Row',
            schemaVersion: 1,
            root: const ZfaTextNode.fromTrusted(
              contractId: 'root',
              text: 'root',
            ),
            initialLocalParams: const <String, Object?>{
              'a b': 'value space',
              'p/q': 'value slash',
              'a~b': 'value tilde',
              'a%b': 'value percent',
            },
          ),
        );

        // One column per special character: a literal space, RFC 6901 ~1 (/),
        // RFC 6901 ~0 (~), and '%' — the URI-transport character a raw pointer
        // percent-decodes as malformed. All four must build a valid binding and
        // show the value rather than a diagnostic.
        await pump(
          tester,
          _collection(
            collectionType: 'dataTable',
            bind: 'store-query:UiScreenDocument',
            columns: const <String>[
              '/initialLocalParams/a b',
              '/initialLocalParams/p~1q',
              '/initialLocalParams/a~0b',
              '/initialLocalParams/a%b',
            ],
          ),
          bindingResolver: scoped,
        );

        expect(find.text('value space'), findsOneWidget);
        expect(find.text('value slash'), findsOneWidget);
        expect(find.text('value tilde'), findsOneWidget);
        expect(find.text('value percent'), findsOneWidget);
      },
    );
  });

  test('collection fields round-trip through the wire codec', () {
    final node = _collection(
      collectionType: 'dataTable',
      bind: 'store-query:UiScreenDocument',
      entityType: 'UiScreenDocument',
      itemTemplate: _text(r'${item.title}'),
      columns: const <String>['/title', '/price'],
      sortIntent: const <String, Object?>{
        'kind': 'sort',
        'field': r'${sort.field}',
      },
      onRowTapIntent: const <String, Object?>{'kind': 'select'},
    );

    final decoded = UiNode.fromWire(node.toWire());

    expect(decoded.isOk, isTrue);
    expect(decoded.valueOrNull, node);
  });

  test('a sort reference resolves from the action context', () {
    const template = UiActionTemplate(<String, Object?>{
      'kind': 'sort',
      'field': r'${sort.field}',
      'direction': r'${sort.direction}',
    });

    final result = template.resolve(
      const UiActionContext(
        sort: <String, Object?>{'field': '/price', 'direction': 'desc'},
      ),
    );

    expect(result, isA<UiActionTemplateOk>());
    expect((result as UiActionTemplateOk).payload, <String, Object?>{
      'kind': 'sort',
      'field': '/price',
      'direction': 'desc',
    });
  });
}
