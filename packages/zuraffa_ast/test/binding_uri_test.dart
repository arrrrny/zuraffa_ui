// #196: the binding grammar parses pure-Dart, without the Flutter SDK.
//
// Ported from zuraffa_ui's test/binding/zfa_binding_resolver_test.dart: the
// `ZfaBindingUri.parse` and pointer-encoding groups run against
// `package:zuraffa_ast` with `package:test`.
import 'dart:convert';

import 'package:test/test.dart';
import 'package:zuraffa_ast/zuraffa_ast.dart';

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

void main() {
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
          ZfaBindingUri.parse(
                'store:UiScreenDocument/a%2Fb/root~1title',
              )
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

    test('a malformed percent escape in the query is an invalid URI', () {
      for (final raw in <String>[
        'store-query:Product?%ZZ=1',
        'store-query:Product?where=%ZZ',
        'store-query:Product?sort=%ZZ',
      ]) {
        late ZfaBindingUri uri;
        expect(
          () => uri = ZfaBindingUri.parse(raw),
          returnsNormally,
          reason: raw,
        );
        expect(uri, isA<ZfaInvalidBindingUri>(), reason: raw);
        expect((uri as ZfaInvalidBindingUri).reason, isNotEmpty, reason: raw);
      }
    });

    test('where and sorts carry Object?-typed wire maps', () {
      final uri =
          ZfaBindingUri.parse(
                queryUri(
                  where: <String, dynamic>{'field': '/title', 'op': 'eq'},
                  sorts: <Map<String, dynamic>>[
                    <String, dynamic>{'field': '/schemaVersion'},
                  ],
                ),
              )
              as ZfaStoreQueryBindingUri;
      // Exercises the retyped public fields; api.txt pins their types.
      // ignore: omit_local_variable_types
      final Map<String, Object?>? where = uri.where;
      // Explicit types pin the public field types (api.txt); do not infer.
      // ignore: omit_local_variable_types
      final List<Map<String, Object?>> sorts = uri.sorts;
      expect(where, <String, Object?>{'field': '/title', 'op': 'eq'});
      expect(sorts.single, <String, Object?>{'field': '/schemaVersion'});
    });

    test('parses and normalizes a domain pointer', () {
      final uri = ZfaBindingUri.parse('domain:listIds') as ZfaDomainBindingUri;
      expect(uri.jsonPointer, '/listIds');
    });

    test('parses a local pointer, normalizing and keeping its text', () {
      final uri = ZfaBindingUri.parse('local:criteria') as ZfaLocalBindingUri;
      expect(uri.jsonPointer, '/criteria');
      final nested =
          ZfaBindingUri.parse('local:/summary/score') as ZfaLocalBindingUri;
      expect(nested.jsonPointer, '/summary/score');
      // Like `domain:`, the pointer travels verbatim: the local map is keyed
      // by RFC 6901 text, so decoding would retarget a '%'-spelled key.
      final verbatim =
          ZfaBindingUri.parse('local:/a%20b') as ZfaLocalBindingUri;
      expect(verbatim.jsonPointer, '/a%20b');
      final root = ZfaBindingUri.parse('local:') as ZfaLocalBindingUri;
      expect(root.jsonPointer, isEmpty);
      expect(ZfaBindingUri.schemes, contains('local'));
    });

    test('a malformed local pointer is invalid', () {
      expect(
        ZfaBindingUri.parse('local:bad~2escape'),
        isA<ZfaInvalidBindingUri>(),
      );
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
          ZfaBindingUri.parse(
                'store:UiScreenDocument/u 1/a b',
              )
              as ZfaStoreBindingUri;
      expect(spaced.principalKey, 'u 1');
      expect(spaced.jsonPointer, '/a b');
      final quoted =
          ZfaBindingUri.parse(
                'store:UiScreenDocument/u"1/a"b',
              )
              as ZfaStoreBindingUri;
      expect(quoted.principalKey, 'u"1');
      expect(quoted.jsonPointer, '/a"b');
    });
  });

  group('ZfaBindingUri pointer encoding', () {
    test('percent-decodes every pointer segment symmetrically', () {
      for (final pointer in <String>['/root~1title', '/a%2Fb/c d', '/a/b']) {
        final uri =
            ZfaBindingUri.parse(
                  'store:T/k${encodeJsonPointer(pointer)}',
                )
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
            jsonEncode(<String, Object?>{'sellerId': 'acme', 'sku': 'A1'}),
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
}
