import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart' show Field;
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_uri.dart';
import 'package:zuraffa_ui/src/binding/zfa_bound_builder.dart';

/// A second entity type, for the preview-overlay type guard: the overlay is
/// keyed by principal key alone, so a preview of this type can sit under the
/// same key as a [UiScreenDocument].
final class _FakeEntity implements ZorphyEntityBase<Object?> {}

/// An entity whose identity is whatever [identity] declares, so one test
/// entity covers an `int` key and a composite key.
final class _KeyedEntity implements ZorphyEntityBase<Object?> {
  _KeyedEntity(this.identity, this.stock);

  final Map<String, Object?> identity;
  final int stock;
}

/// The descriptor for [_KeyedEntity], keyed by [keyNames] in declaration
/// order. Only the members the binding path reads are implemented.
final class _KeyedDescriptor implements ZorphyEntityDescriptor<_KeyedEntity> {
  _KeyedDescriptor(this.keyNames, {this.nullKey = false});

  final List<String> keyNames;

  /// When true, [decodeKey] answers a null key for an otherwise valid
  /// identity: the nullable principal key zorphy legalizes and the resolver
  /// must fault on.
  final bool nullKey;

  @override
  String get typeName => 'Keyed';

  @override
  int get schemaVersion => 1;

  @override
  List<Field<_KeyedEntity, Object?>> get principalKeyFields =>
      <Field<_KeyedEntity, Object?>>[
        for (final name in keyNames)
          Field(name, (entity) => entity.identity[name]),
      ];

  @override
  List<Field<_KeyedEntity, Object?>> get fields =>
      <Field<_KeyedEntity, Object?>>[
        ...principalKeyFields,
        Field('stock', (entity) => entity.stock),
      ];

  @override
  List<ZorphyIndex<_KeyedEntity>> get indexes =>
      const <ZorphyIndex<_KeyedEntity>>[];

  /// Validates the encoded identity and answers the key the store addresses:
  /// the component value for a scalar identity, the components map for a
  /// composite one (what [zfaEncodePrincipalKey] accepts back).
  @override
  ZorphyBoundaryResult<Object?> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final components = <String, Object?>{};
    for (final field in principalKeyFields) {
      final value = key[field.name];
      if (value == null) {
        violations.add(
          FieldViolation(
            path: '/${field.name}',
            expected: 'a non-null principal key component',
            actual: 'null',
          ),
        );
      } else {
        components[field.name] = value;
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<Object?>(targetType: typeName, violations: violations);
    }
    if (nullKey) return const BoundaryOk<Object?>(null);
    return BoundaryOk<Object?>(
      keyNames.length == 1 ? components[keyNames.single] : components,
    );
  }

  @override
  Field<_KeyedEntity, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  @override
  Map<String, Object?> encodeKey(_KeyedEntity entity) => entity.identity;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  late Object owner;
  late ZfaDomainState domainState;
  late ZfaStore store;
  late ZfaBindingResolver resolver;

  UiScreenDocument document({int seed = 0}) =>
      UiScreenDocumentMockData.single(seed: seed);
  String storeUri(UiScreenDocument doc, String pointer) =>
      'store:UiScreenDocument/${doc.screenId}/$pointer';

  String queryUri({
    Map<String, dynamic>? where,
    List<Map<String, dynamic>> sorts = const [],
  }) {
    final params = <String>[
      if (where != null) 'where=${Uri.encodeQueryComponent(jsonEncode(where))}',
      for (final sort in sorts)
        'sort=${Uri.encodeQueryComponent(jsonEncode(sort))}',
    ];
    return 'store-query:UiScreenDocument?${params.join('&')}';
  }

  setUp(() {
    owner = Object();
    domainState = ZfaDomainState();
    store = ZfaStore(
      registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
        UiScreenDocument.descriptor,
      ]),
    );
    resolver = ZfaBindingResolver(
      owner: owner,
      store: store,
      domainState: domainState,
    );
    resolver.registerType(
      UiScreenDocument.descriptor,
      resolvePath: UiScreenDocument.resolvePath,
    );
  });

  group('ZfaBindingUri.parse', () {
    test('parses a store field URI', () {
      final uri = ZfaBindingUri.parse('store:UiScreenDocument/sku-1/price');
      expect(uri, isA<ZfaStoreBindingUri>());
      final binding = uri as ZfaStoreBindingUri;
      expect(binding.entityType, 'UiScreenDocument');
      expect(binding.principalKey, 'sku-1');
      expect(binding.jsonPointer, '/price');
    });

    test('keeps a multi-segment pointer and an empty pointer', () {
      final nested = ZfaBindingUri.parse('store:UiScreenDocument/s/root/title');
      expect((nested as ZfaStoreBindingUri).jsonPointer, '/root/title');
      final whole = ZfaBindingUri.parse('store:UiScreenDocument/s');
      expect((whole as ZfaStoreBindingUri).jsonPointer, isEmpty);
    });

    test('decodes the type and key but keeps the pointer verbatim', () {
      final uri =
          ZfaBindingUri.parse('store:UiScreenDocument/a%2Fb/root~1title')
              as ZfaStoreBindingUri;
      expect(uri.principalKey, 'a/b');
      expect(uri.jsonPointer, '/root~1title');
    });

    test('parses where and sort wires', () {
      final uri = ZfaBindingUri.parse(
        queryUri(
          where: <String, dynamic>{'field': '/title', 'op': 'eq', 'value': 'x'},
          sorts: <Map<String, dynamic>>[
            <String, dynamic>{'field': '/schemaVersion', 'descending': true},
          ],
        ),
      );
      final query = uri as ZfaStoreQueryBindingUri;
      expect(query.entityType, 'UiScreenDocument');
      expect(query.where, <String, dynamic>{
        'field': '/title',
        'op': 'eq',
        'value': 'x',
      });
      expect(query.sorts, hasLength(1));
      expect(query.sorts.single['descending'], isTrue);
    });

    test('parses and normalizes a domain pointer', () {
      final uri = ZfaBindingUri.parse('domain:listIds') as ZfaDomainBindingUri;
      expect(uri.jsonPointer, '/listIds');
    });

    test('an unknown scheme is an explicit invalid URI', () {
      final uri = ZfaBindingUri.parse('widgets:/card');
      expect(uri, isA<ZfaInvalidBindingUri>());
      expect((uri as ZfaInvalidBindingUri).scheme, 'widgets');
    });

    test('a store URI without a principal key is invalid', () {
      final uri = ZfaBindingUri.parse('store:UiScreenDocument');
      expect(uri, isA<ZfaInvalidBindingUri>());
    });

    test('a malformed where wire is invalid', () {
      final uri = ZfaBindingUri.parse(
        'store-query:UiScreenDocument?where=${Uri.encodeQueryComponent('{')}',
      );
      expect(uri, isA<ZfaInvalidBindingUri>());
    });

    test('a malformed domain pointer is invalid', () {
      expect(
        ZfaBindingUri.parse('domain:bad~2escape'),
        isA<ZfaInvalidBindingUri>(),
      );
    });

    test('a malformed store pointer is invalid', () {
      expect(
        ZfaBindingUri.parse('store:UiScreenDocument/u-1/bad~2'),
        isA<ZfaInvalidBindingUri>(),
      );
    });

    test('a raw space or quote in a binding target is kept verbatim', () {
      // The boundary used to reject these characters itself; the grammar now
      // lives here, which percent-decodes segments and does not re-impose a
      // character allowlist. This pins the permissiveness.
      final spaced =
          ZfaBindingUri.parse('store:UiScreenDocument/u 1/a b')
              as ZfaStoreBindingUri;
      expect(spaced.principalKey, 'u 1');
      expect(spaced.jsonPointer, '/a b');
      final quoted =
          ZfaBindingUri.parse('store:UiScreenDocument/u"1/a"b')
              as ZfaStoreBindingUri;
      expect(quoted.principalKey, 'u"1');
      expect(quoted.jsonPointer, '/a"b');
    });
  });

  group('ZfaBindingUri pointer encoding', () {
    test('percent-decodes every pointer segment symmetrically', () {
      for (final pointer in <String>['/root~1title', '/a%2Fb/c d', '/a/b']) {
        final uri =
            ZfaBindingUri.parse('store:T/k${encodeJsonPointer(pointer)}')
                as ZfaStoreBindingUri;
        expect(uri.jsonPointer, pointer, reason: 'pointer $pointer');
      }
    });

    test('a malformed pointer segment is an explicit invalid URI', () {
      final uri = ZfaBindingUri.parse('store:T/k/bad%zz');
      expect(uri, isA<ZfaInvalidBindingUri>());
    });

    test('a key segment is read as the JSON value it names', () {
      ZfaStoreBindingUri uriOf(String raw) =>
          ZfaBindingUri.parse('store:T/$raw/field') as ZfaStoreBindingUri;
      expect(uriOf('7').principalKeyValue, 7);
      expect(uriOf('%227%22').principalKeyValue, '7');
      expect(uriOf('sku-1').principalKeyValue, 'sku-1');
      expect(
        uriOf(
          Uri.encodeComponent(
            jsonEncode(<String, Object?>{
              'sellerId': 'acme',
              'sku': 'A1',
            }),
          ),
        ).principalKeyValue,
        <String, Object?>{'sellerId': 'acme', 'sku': 'A1'},
      );
      // The text form stays available for readers written before typed keys.
      expect(uriOf('7').principalKey, '7');
    });

    test('a domain pointer keeps its text for the registry to own', () {
      // The registry is keyed by the raw JSON Pointer, not by a URI: decoding
      // here would retarget a registered '/a%20b' to '/a b'.
      final uri = ZfaBindingUri.parse('domain:/a%20b') as ZfaDomainBindingUri;
      expect(uri.jsonPointer, '/a%20b');
      final stray = ZfaBindingUri.parse('domain:/100%');
      expect(stray, isA<ZfaDomainBindingUri>());
      expect((stray as ZfaDomainBindingUri).jsonPointer, '/100%');
    });
  });

  group('ZfaBindingResolver typed principal keys', () {
    (ZfaBindingResolver, ZfaStore) keyedResolver(
      _KeyedDescriptor descriptor,
    ) {
      final keyedStore = ZfaStore(
        registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[descriptor]),
      );
      final keyed = ZfaBindingResolver(owner: Object(), store: keyedStore);
      keyed.registerType(descriptor);
      return (keyed, keyedStore);
    }

    test('resolves an int-keyed entity', () {
      final descriptor = _KeyedDescriptor(<String>['id']);
      final (keyed, keyedStore) = keyedResolver(descriptor);
      keyedStore.upsert(
        descriptor,
        _KeyedEntity(<String, Object?>{'id': 7}, 42),
      );
      final bound = keyed.bind('store:Keyed/7/stock');
      expect(bound.value, 42);
      bound.dispose();
    });

    test('resolves a composite-keyed entity', () {
      final descriptor = _KeyedDescriptor(<String>['sellerId', 'sku']);
      final (keyed, keyedStore) = keyedResolver(descriptor);
      keyedStore.upsert(
        descriptor,
        _KeyedEntity(<String, Object?>{
          'sellerId': 'acme',
          'sku': 'A1',
        }, 9),
      );
      final key = Uri.encodeComponent(
        jsonEncode(<String, Object?>{'sellerId': 'acme', 'sku': 'A1'}),
      );
      final bound = keyed.bind('store:Keyed/$key/stock');
      expect(bound.value, 9);
      bound.dispose();
    });

    test('a pre-arity @key envelope rewraps a single-key map value', () {
      // Before the wire was shaped by arity, ANY Map key was enveloped under
      // `@key`: on a single-key descriptor that envelope wraps the key VALUE,
      // so it is rewrapped under the key field's name before decodeKey reads
      // it. (A non-map envelope is a boundary fault, as in the core helper.)
      final descriptor = _KeyedDescriptor(<String>['id']);
      final (keyed, keyedStore) = keyedResolver(descriptor);
      keyedStore.upsert(
        descriptor,
        _KeyedEntity(<String, Object?>{
          'id': <String, Object?>{'sku': 'A1'},
        }, 5),
      );
      final key = Uri.encodeComponent(
        jsonEncode(<String, Object?>{
          '@key': <String, Object?>{'sku': 'A1'},
        }),
      );
      final bound = keyed.bind('store:Keyed/$key/stock');
      expect(bound.value, 5);
      bound.dispose();
    });

    test('a composite @key envelope answers the components map', () {
      final descriptor = _KeyedDescriptor(<String>['sellerId', 'sku']);
      final (keyed, keyedStore) = keyedResolver(descriptor);
      keyedStore.upsert(
        descriptor,
        _KeyedEntity(<String, Object?>{
          'sellerId': 'acme',
          'sku': 'A1',
        }, 11),
      );
      final key = Uri.encodeComponent(
        jsonEncode(<String, Object?>{
          '@key': <String, Object?>{'sellerId': 'acme', 'sku': 'A1'},
        }),
      );
      final bound = keyed.bind('store:Keyed/$key/stock');
      expect(bound.value, 11);
      bound.dispose();
    });

    test('a null decoded key is an explicit invalidKey', () {
      final descriptor = _KeyedDescriptor(<String>['id'], nullKey: true);
      final (keyed, _) = keyedResolver(descriptor);
      final bound = keyed.bind('store:Keyed/7/stock');
      expect(
        (bound.value! as ZfaBindingDiagnostic).fault,
        ZfaBindingFault.invalidKey,
      );
      bound.dispose();
    });

    test('a numeric segment still reaches a String-keyed entity', () {
      // `store:Keyed/7` parses as the int 7, but the historical key is the
      // String "7": the typed lookup misses and the text key answers.
      final descriptor = _KeyedDescriptor(<String>['id']);
      final (keyed, keyedStore) = keyedResolver(descriptor);
      keyedStore.upsert(
        descriptor,
        _KeyedEntity(<String, Object?>{'id': '7'}, 42),
      );
      final bound = keyed.bind('store:Keyed/7/stock');
      expect(bound.value, 42);
      bound.dispose();
    });

    test('an empty composite key segment is an explicit invalidKey', () {
      final descriptor = _KeyedDescriptor(<String>['sellerId', 'sku']);
      final (keyed, _) = keyedResolver(descriptor);
      final bound = keyed.bind('store:Keyed/%7B%7D/stock');
      expect(
        (bound.value! as ZfaBindingDiagnostic).fault,
        ZfaBindingFault.invalidKey,
      );
      bound.dispose();
    });

    test('an equal composite preview key matches by value', () {
      final descriptor = _KeyedDescriptor(<String>['sellerId', 'sku']);
      final (keyed, keyedStore) = keyedResolver(descriptor);
      final stored = _KeyedEntity(<String, Object?>{
        'sellerId': 'acme',
        'sku': 'A1',
      }, 9);
      keyedStore.upsert(descriptor, stored);
      final key = Uri.encodeComponent(
        jsonEncode(<String, Object?>{'sellerId': 'acme', 'sku': 'A1'}),
      );
      final bound = keyed.bind('store:Keyed/$key/stock');
      // A separately built but equal map must hit the same preview signal.
      keyed.preview(<String, Object?>{
        'sellerId': 'acme',
        'sku': 'A1',
      }, _KeyedEntity(<String, Object?>{'sellerId': 'acme', 'sku': 'A1'}, 3));
      expect(bound.value, 3);
      keyed.clearPreview(<String, Object?>{
        'sellerId': 'acme',
        'sku': 'A1',
      });
      expect(bound.value, 9);
      bound.dispose();
    });
  });

  group('ZfaBindingResolver over a ZfaStore', () {
    test('reuses the parsed URI for an unchanged binding', () {
      final first = resolver.bind('store:UiScreenDocument/k/title');
      final second = resolver.bind('store:UiScreenDocument/k/title');
      expect(identical(first.uri, second.uri), isTrue);
      first.dispose();
      second.dispose();
    });

    test('binds one field and rebuilds only when it changes', () {
      final doc = document();
      store.upsert(UiScreenDocument.descriptor, doc);
      final bound = resolver.bind(storeUri(doc, 'title'));
      var calls = 0;
      void listener() => calls++;
      final detach = bound.observe(owner, listener);

      expect(bound.value, doc.title);

      store.upsert(
        UiScreenDocument.descriptor,
        doc.copyWith(schemaVersion: doc.schemaVersion + 1),
      );
      expect(calls, 0, reason: 'a sibling field must not rebuild the leaf');

      store.upsert(
        UiScreenDocument.descriptor,
        doc.copyWith(title: 'changed'),
      );
      expect(bound.value, 'changed');
      expect(calls, 1);

      detach();
      store.upsert(
        UiScreenDocument.descriptor,
        doc.copyWith(title: 'after detach'),
      );
      expect(calls, 1, reason: 'a detached listener is never called again');

      bound.dispose();
    });

    test('reads a nested pointer through the generated switch-table', () {
      final doc = document();
      store.upsert(UiScreenDocument.descriptor, doc);
      final bound = resolver.bind(
        'store:UiScreenDocument/${doc.screenId}/root',
      );
      expect((bound.value! as UiNode).runtimeType, doc.root.runtimeType);
      bound.dispose();
    });

    test('binds the whole entity for an empty pointer', () {
      final doc = document();
      store.upsert(UiScreenDocument.descriptor, doc);
      // The generated resolvePath starts with pointer.indexOf('/', 1), which
      // throws RangeError on the empty pointer: the identity must be
      // short-circuited before it.
      final bound = resolver.bind('store:UiScreenDocument/${doc.screenId}');
      expect(bound.value, isA<UiScreenDocument>());
      expect((bound.value! as UiScreenDocument).screenId, doc.screenId);
      bound.dispose();
    });

    test('a preview of another entity type under the same key is ignored', () {
      final doc = document();
      store.upsert(UiScreenDocument.descriptor, doc);
      final bound = resolver.bind(storeUri(doc, 'title'));
      var calls = 0;
      void listener() => calls++;
      bound.observe(owner, listener);

      resolver.preview(doc.screenId, _FakeEntity());
      expect(bound.value, doc.title);
      expect(calls, 0, reason: 'an unrelated type must not rebuild the leaf');

      resolver.clearPreview(doc.screenId);
      bound.dispose();
    });

    test('a missing store is an explicit diagnostic', () {
      final bare = ZfaBindingResolver(owner: owner);
      final bound = bare.bind('store:UiScreenDocument/k/title');
      expect(
        (bound.value! as ZfaBindingDiagnostic).fault,
        ZfaBindingFault.missingSource,
      );
      bound.dispose();
    });

    test('a missing document is a diagnostic that recovers', () {
      final doc = document();
      final bound = resolver.bind(storeUri(doc, 'title'));
      var calls = 0;
      void listener() => calls++;
      bound.observe(owner, listener);
      expect(
        (bound.value! as ZfaBindingDiagnostic).fault,
        ZfaBindingFault.missingDocument,
      );

      store.upsert(UiScreenDocument.descriptor, doc);
      expect(bound.value, doc.title);
      expect(calls, 1);
      bound.dispose();
    });

    test('an unknown type is an explicit diagnostic', () {
      final bound = resolver.bind('store:NotRegistered/k/title');
      expect(
        (bound.value! as ZfaBindingDiagnostic).fault,
        ZfaBindingFault.unknownType,
      );
      bound.dispose();
    });

    test('an invalid pointer is an explicit diagnostic', () {
      final doc = document();
      store.upsert(UiScreenDocument.descriptor, doc);
      final bound = resolver.bind(storeUri(doc, 'noSuchField'));
      expect(
        (bound.value! as ZfaBindingDiagnostic).fault,
        ZfaBindingFault.invalidPointer,
      );
      bound.dispose();
    });

    test('an optimistic preview overrides the stored entity until cleared', () {
      final doc = document();
      store.upsert(UiScreenDocument.descriptor, doc);
      final bound = resolver.bind(storeUri(doc, 'title'));
      var calls = 0;
      void listener() => calls++;
      bound.observe(owner, listener);

      resolver.preview(doc.screenId, doc.copyWith(title: 'draft'));
      expect(bound.value, 'draft');
      expect(calls, 1);

      resolver.clearPreview(doc.screenId);
      expect(bound.value, doc.title);
      expect(calls, 2);
      bound.dispose();
    });

    test('binds a filtered, ordered query', () {
      final docs = <UiScreenDocument>[
        document(),
        document(seed: 1),
        document(seed: 2),
      ];
      for (final doc in docs) {
        store.upsert(UiScreenDocument.descriptor, doc);
      }
      final bound = resolver.bind(
        queryUri(
          where: <String, dynamic>{
            'field': '/title',
            'op': 'startsWith',
            'value': 'title-',
          },
          sorts: <Map<String, dynamic>>[
            <String, dynamic>{'field': '/schemaVersion', 'descending': true},
          ],
        ),
      );
      final values = bound.value! as List<Object?>;
      expect(values, hasLength(3));
      final versions = <int>[
        for (final value in values) (value! as UiScreenDocument).schemaVersion,
      ];
      expect(
        versions,
        orderedEquals(<int>[...versions]..sort((a, b) => b.compareTo(a))),
      );

      store.upsert(
        UiScreenDocument.descriptor,
        UiScreenDocumentMockData.single(seed: 9),
      );
      expect(bound.value! as List<Object?>, hasLength(4));
      bound.dispose();
    });

    test('a malformed query wire is an explicit diagnostic', () {
      final where = Uri.encodeQueryComponent(
        jsonEncode(<String, dynamic>{
          'field': '/nope',
          'op': 'eq',
          'value': 1,
        }),
      );
      final bound = resolver.bind('store-query:UiScreenDocument?where=$where');
      expect(
        (bound.value! as ZfaBindingDiagnostic).fault,
        ZfaBindingFault.invalidQuery,
      );
      bound.dispose();
    });

    test('a structurally wrong where wire is an explicit diagnostic', () {
      // ZorphyFilter.fromWire casts `op` / `field` with `as String?`, so this
      // wire throws a TypeError out of the decode unless bind() maps it to the
      // documented invalidQuery diagnostic.
      final where = Uri.encodeQueryComponent(
        jsonEncode(<String, dynamic>{'op': 1}),
      );
      final bound = resolver.bind('store-query:UiScreenDocument?where=$where');
      expect(
        (bound.value! as ZfaBindingDiagnostic).fault,
        ZfaBindingFault.invalidQuery,
      );
      bound.dispose();
    });

    test(
      'a structurally wrong nested where wire is an explicit diagnostic',
      () {
        final where = Uri.encodeQueryComponent(
          jsonEncode(<String, dynamic>{
            'op': 'nested',
            'field': '/root',
            'filter': 1,
          }),
        );
        final bound = resolver.bind(
          'store-query:UiScreenDocument?where=$where',
        );
        expect(
          (bound.value! as ZfaBindingDiagnostic).fault,
          ZfaBindingFault.invalidQuery,
        );
        bound.dispose();
      },
    );

    test('a structurally wrong where field is an explicit diagnostic', () {
      final where = Uri.encodeQueryComponent(
        jsonEncode(<String, dynamic>{'field': 1, 'op': 'eq', 'value': 'x'}),
      );
      final bound = resolver.bind('store-query:UiScreenDocument?where=$where');
      expect(
        (bound.value! as ZfaBindingDiagnostic).fault,
        ZfaBindingFault.invalidQuery,
      );
      bound.dispose();
    });

    test('a non-map and/or entry is an explicit diagnostic', () {
      final where = Uri.encodeQueryComponent(
        jsonEncode(<String, dynamic>{
          'op': 'and',
          'filters': <Object?>[1],
        }),
      );
      final bound = resolver.bind('store-query:UiScreenDocument?where=$where');
      expect(
        (bound.value! as ZfaBindingDiagnostic).fault,
        ZfaBindingFault.invalidQuery,
      );
      bound.dispose();
    });

    test('a query binding does not notify when the result is unchanged', () {
      store.upsert(UiScreenDocument.descriptor, document());
      final bound = resolver.bind(
        queryUri(
          where: <String, dynamic>{
            'field': '/title',
            'op': 'eq',
            'value': 'no-such-title',
          },
        ),
      );
      var calls = 0;
      void listener() => calls++;
      bound.observe(owner, listener);

      store.upsert(UiScreenDocument.descriptor, document(seed: 7));
      expect(calls, 0, reason: 'an equal query result must not notify');
      bound.dispose();
    });

    test('dispose releases the watch so later mutations are ignored', () {
      final doc = document();
      store.upsert(UiScreenDocument.descriptor, doc);
      final bound = resolver.bind(queryUri());
      var calls = 0;
      void listener() => calls++;
      bound.observe(owner, listener);
      bound.dispose();
      store.upsert(
        UiScreenDocument.descriptor,
        doc.copyWith(title: 'after dispose'),
      );
      expect(calls, 0);
      expect(bound.isDisposed, isTrue);
    });
  });

  group('ZfaBindingResolver over domain state', () {
    test('binds a registered slice and follows it', () {
      final slice = ZfaSignal<Object?>(owner, 'initial');
      domainState.register('/listIds', slice);
      final bound = resolver.bind('domain:/listIds');
      expect(bound.value, 'initial');
      slice.value = 'next';
      expect(bound.value, 'next');
      bound.dispose();
    });

    test('an unregistered pointer is an explicit diagnostic', () {
      final bound = resolver.bind('domain:/missing');
      expect(
        (bound.value! as ZfaBindingDiagnostic).fault,
        ZfaBindingFault.missingDomainSlice,
      );
      bound.dispose();
    });

    test('a ui: binding is an explicit unsupported-scheme diagnostic', () {
      final bound = resolver.bind('ui:/draft/price');
      expect(
        (bound.value! as ZfaBindingDiagnostic).fault,
        ZfaBindingFault.unsupportedScheme,
      );
      bound.dispose();
    });
  });

  group('ZfaBoundBuilder', () {
    testWidgets('rebuilds surgically and detaches on unmount', (tester) async {
      final doc = document();
      store.upsert(UiScreenDocument.descriptor, doc);
      var builds = 0;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ZfaBoundBuilder(
            binding: storeUri(doc, 'title'),
            resolver: resolver,
            builder: (context, value) {
              builds++;
              return Text('$value');
            },
          ),
        ),
      );
      expect(find.text(doc.title), findsOneWidget);
      final afterMount = builds;

      store.upsert(
        UiScreenDocument.descriptor,
        doc.copyWith(schemaVersion: doc.schemaVersion + 1),
      );
      await tester.pump();
      expect(builds, afterMount);

      store.upsert(
        UiScreenDocument.descriptor,
        doc.copyWith(title: 'changed'),
      );
      await tester.pump();
      expect(find.text('changed'), findsOneWidget);
      expect(builds, greaterThan(afterMount));

      await tester.pumpWidget(const SizedBox());
      final afterUnmount = builds;
      store.upsert(
        UiScreenDocument.descriptor,
        doc.copyWith(title: 'after unmount'),
      );
      await tester.pump();
      expect(builds, afterUnmount);
    });

    testWidgets('renders a diagnostic through diagnosticBuilder', (
      tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ZfaBoundBuilder(
            binding: 'store:NotRegistered/k/title',
            resolver: resolver,
            builder: (context, value) => Text('$value'),
            diagnosticBuilder: (context, diagnostic) =>
                Text('broken: ${diagnostic.fault.name}'),
          ),
        ),
      );
      expect(find.text('broken: unknownType'), findsOneWidget);
    });

    testWidgets('binds a whole entity without crashing', (tester) async {
      final doc = document();
      store.upsert(UiScreenDocument.descriptor, doc);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ZfaBoundBuilder(
            binding: 'store:UiScreenDocument/${doc.screenId}',
            resolver: resolver,
            builder: (context, value) => Text(
              value is UiScreenDocument ? value.title : '$value',
            ),
          ),
        ),
      );
      expect(find.text(doc.title), findsOneWidget);
    });
  });

  group('issue #502: unbounded recursion and Map rebuild storms', () {
    // Builds {"op":"eq",...} wrapped in N {"op":"not","filter":...} layers as
    // JSON text (iterative — never jsonEncode a nested structure this deep,
    // jsonEncode itself would recurse).
    String deepNotWhereJson(int depth) {
      var json = '{"op":"eq","field":"/title","value":"x"}';
      for (var i = 0; i < depth; i++) {
        json = '{"op":"not","filter":$json}';
      }
      return json;
    }

    test(
      'a deeply nested not filter wire is rejected, not a stack overflow',
      () {
        // 30000 nested "not": the unfixed recursive _validateFilterWire
        // overflows the Dart stack (~20k frames; jsonDecode tolerates
        // 30000, so the crash is the validator's recursion, not the
        // decoder). The fixed iterative walk rejects it at maxDepth with
        // a FormatException that _bindStoreQuery maps to an invalidQuery
        // diagnostic.
        final where = Uri.encodeQueryComponent(deepNotWhereJson(30000));
        final bound = resolver.bind(
          'store-query:UiScreenDocument?where=$where',
        );
        expect(
          (bound.value! as ZfaBindingDiagnostic).fault,
          ZfaBindingFault.invalidQuery,
          reason: 'a too-deep filter wire must be a diagnostic, not a crash',
        );
        bound.dispose();
      },
    );

    test('an equal Map re-publish on a domain binding does not notify', () {
      final slice = ZfaSignal<Object?>(
        owner,
        <String, Object?>{
          'a': 1,
          'b': <int>[2, 3],
        },
      );
      domainState.register('/map', slice);
      final bound = resolver.bind('domain:/map');
      expect(bound.value, <String, Object?>{
        'a': 1,
        'b': <int>[2, 3],
      });
      var calls = 0;
      bound.observe(owner, () => calls++);
      // Equal but a distinct instance: the old _sameValue fell back to identity
      // for Maps and notified; the fixed one compares structurally.
      slice.value = <String, Object?>{
        'a': 1,
        'b': <int>[2, 3],
      };
      expect(calls, 0, reason: 'an equal Map must not rebuild the binding');
      bound.dispose();
    });

    test(
      'a deeply nested List change updates the binding (no swallowed overflow)',
      () {
        List<Object?> buildDeep(int depth, Object leaf) {
          var node = <Object?>[leaf];
          for (var i = 0; i < depth; i++) {
            node = <Object?>[node];
          }
          return node;
        }

        // Equal values are the wrong probe: an swallowed overflow looks
        // identical to correct suppression. A DIFFERENT deep value is the
        // real symptom — the unfixed recursive _sameValue overflows and
        // leaves the binding stale.
        final oldDeep = buildDeep(300000, 'old');
        final slice = ZfaSignal<Object?>(owner, oldDeep);
        domainState.register('/deep', slice);
        final bound = resolver.bind('domain:/deep');
        expect(identical(bound.value, oldDeep), isTrue);
        final newDeep = buildDeep(300000, 'new');
        // Unfixed: the recursive _sameValue overflows the stack on this
        // different deep value and the binding stays stale (or the effect
        // errors). Fixed: the iterative compare sees the change and the
        // binding takes the new value. The notify counter is deliberately
        // not asserted for a deep value — its notification is delivered
        // late/async in this signal runtime — so the value identity is the
        // reliable observable of "no overflow, no stale".
        expect(() => slice.value = newDeep, returnsNormally);
        expect(
          identical(bound.value, newDeep),
          isTrue,
          reason:
              'a different deep List must update the binding, not overflow '
              'and leave it stale',
        );
        bound.dispose();
      },
    );
  });
}
