// The contract test for the shipped product catalog screen.
//
// The screen document, its codec registry and the Zorphy models it binds are
// three artifacts that must agree. This test loads all of them from the
// working tree (the same way `zfa proof check`'s ZFA008 audit does) so a
// rename in any one of them fails the build instead of surfacing at runtime:
//
//  * every rendered node carries a non-empty, unique `contractId`;
//  * the codec registry declares exactly the rendered contract ids;
//  * every `bind` / `compareAtBind` resolves to a field the named
//    `@ZorphyEntity` / `@ZorphyState` actually declares (or a local param).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/boundary/ui_screen_boundary_parser.dart';
import 'package:zuraffa_ui/src/screens/catalog/catalog_state/catalog_state.dart';
import 'package:zuraffa_ui/src/screens/catalog/product/product.dart';
import 'package:zuraffa_ui/src/screens/catalog/product_catalog_ui_codec_registry.dart';

const String screenPath = 'lib/src/screens/catalog/product_catalog_screen.json';

/// Every node map of [document], in document order.
List<Map<String, Object?>> nodesOf(Map<String, Object?> document) {
  final nodes = <Map<String, Object?>>[];
  void walk(Object? value) {
    if (value is Map) {
      if (value['nodeType'] is String) {
        nodes.add(value.cast<String, Object?>());
      }
      value.values.forEach(walk);
    } else if (value is List) {
      value.forEach(walk);
    }
  }

  walk(document);
  return nodes;
}

/// The first non-empty JSON-pointer segment of [pointer].
String firstSegment(String pointer) =>
    pointer.split('/').firstWhere((s) => s.isNotEmpty, orElse: () => '');

void main() {
  final raw = File(screenPath).readAsStringSync();
  final document = jsonDecode(raw) as Map<String, Object?>;
  final nodes = nodesOf(document);

  test('the shipped screen parses at the v8 boundary', () {
    final result = const UiScreenBoundaryParser().parse(document);
    expect(
      result,
      isA<BoundaryOk<Object?>>(),
      reason:
          'the document must satisfy the v8 schema and binding grammar: '
          '$result',
    );
  });

  test('every rendered node has a unique contract id', () {
    expect(nodes, isNotEmpty);
    final ids = [for (final node in nodes) node['contractId'] as String? ?? ''];
    expect(ids.where((id) => id.isEmpty), isEmpty);
    expect(ids.toSet(), hasLength(ids.length), reason: 'ids are unique');
  });

  test('the codec registry declares exactly the rendered contract ids', () {
    final rendered = {
      for (final node in nodes) node['contractId'] as String? ?? '',
    };
    expect(ProductCatalogUiCodecRegistry.codecs.keys.toSet(), rendered);
    for (final node in nodes) {
      final id = node['contractId'] as String? ?? '';
      expect(
        ProductCatalogUiCodecRegistry.codecs[id],
        node['nodeType'],
        reason: 'the codec for "$id" must be the node type the screen renders',
      );
    }
  });

  test('every binding resolves to a declared model field', () {
    final entities = <String, Set<String>>{
      Product.descriptor.typeName: {
        for (final field in Product.descriptor.fields) field.name,
      },
    };
    final stateFields = const CatalogState.fromTrusted(
      products: AsyncSlice<List<Product>>.idle(),
      catalogStatus: AsyncSlice<String>.idle(),
    ).toWire().keys.toSet();
    final localParams =
        (document['initialLocalParams'] as Map<String, Object?>?)?.keys
            .toSet() ??
        const <String>{};

    final bindings = <String>[
      for (final node in nodes)
        for (final key in const ['bind', 'compareAtBind'])
          if (node[key] case final String binding when binding.isNotEmpty)
            binding,
    ];
    expect(bindings, isNotEmpty);

    for (final binding in bindings) {
      final colon = binding.indexOf(':');
      expect(colon, greaterThan(0), reason: '"$binding" has no scheme');
      final scheme = binding.substring(0, colon);
      final rest = binding.substring(colon + 1);
      switch (scheme) {
        case 'store':
        case 'store-query':
          final segments = Uri.decodeFull(
            rest.split('?').first,
          ).split('/');
          final entity = segments.first;
          expect(
            entities.keys,
            contains(entity),
            reason: '"$binding" names an undeclared entity',
          );
          if (scheme == 'store' && segments.length > 2) {
            expect(
              entities[entity],
              contains(segments[2]),
              reason: '"$binding" names an undeclared field',
            );
          }
        case 'domain':
          expect(
            stateFields,
            contains(firstSegment(rest)),
            reason: '"$binding" names an undeclared state field',
          );
        case 'ui':
          expect(
            localParams,
            contains(firstSegment(rest)),
            reason: '"$binding" names an undeclared local param',
          );
        default:
          fail('"$binding" uses unknown scheme "$scheme"');
      }
    }
  });

  test('no node carries a v7 mustache template placeholder', () {
    final mustache = RegExp(r'\{\{.*?\}\}');
    final offenders = [
      for (final node in nodes)
        if (node['template'] case final String template
            when mustache.hasMatch(template))
          '"${node['contractId']}" carries template "$template"',
    ];
    expect(
      offenders,
      isEmpty,
      reason:
          'mustache placeholders render literally; v8 uses the '
          'dollar-brace grammar: $offenders',
    );
  });

  test(r'catalog.products.item.name uses the v8 ${item.name} template', () {
    final itemName = nodes.singleWhere(
      (node) => node['contractId'] == 'catalog.products.item.name',
    );
    expect(itemName['template'], r'${item.name}');
  });
}
