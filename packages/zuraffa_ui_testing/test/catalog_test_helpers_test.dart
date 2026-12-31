// #534: unit tests for the shared catalog test helpers.
//
// `catalogWithText` patches one node by contractId and must fail closed on an
// empty or unknown contract id instead of silently returning the catalog
// unchanged, and patching one id must not touch its siblings (isolation).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/migration/ui_schema_version.dart';
import 'package:zuraffa_ui_testing/src/catalog_test_helpers.dart';

/// A minimal valid showcase document with two text leaves, each carrying a
/// distinct contract id, so patching one can be checked against the other.
Map<String, Object?> _wireDocument() => <String, Object?>{
      'screenId': 'test.helpers',
      'title': 'Test helpers',
      'schemaVersion': UiScreenSchemaVersion.current,
      'root': <String, Object?>{
        'nodeType': 'zfa_card_node',
        'contractId': 'test.root',
        'children': <Map<String, Object?>>[
          <String, Object?>{
            'nodeType': 'zfa_text_node',
            'contractId': 'test.a',
            'text': 'alpha',
          },
          <String, Object?>{
            'nodeType': 'zfa_text_node',
            'contractId': 'test.b',
            'text': 'beta',
          },
        ],
      },
      'initialLocalParams': <String, Object?>{},
    };

UiScreenDocument _catalog() => switch (UiScreenDocument.fromWire(_wireDocument())) {
      BoundaryOk<UiScreenDocument>(:final value) => value,
      BoundaryErr<UiScreenDocument>(:final violations) => fail(
        'fixture rejected: ${violations.first.path}',
      ),
    };

/// Re-encodes a document to its wire map so the test can assert on the exact
/// patched nodes without depending on a particular UiNode text getter.
Map<String, Object?> _wireOf(UiScreenDocument document) =>
    jsonDecode(jsonEncode(document.toWire())) as Map<String, Object?>;

String? _textOf(Map<String, Object?> wire, String contractId) {
  String? found;
  void walk(Object? node) {
    if (node is Map<String, Object?>) {
      if (node['contractId'] == contractId) {
        found = node['text'] as String?;
      }
      node.values.forEach(walk);
    } else if (node is List<Object?>) {
      node.forEach(walk);
    }
  }

  walk(wire);
  return found;
}

void main() {
  test(
    'catalog_test_helpers resolves valid catalog fixtures, rejects empty/missing '
    'entries with explicit error, and isolates contract IDs',
    () {
      final catalog = _catalog();

      // A valid fixture resolves and the named contract id is patched.
      final patched = catalogWithText(catalog, 'test.a', 'ALPHA');
      final wire = _wireOf(patched);
      expect(_textOf(wire, 'test.a'), 'ALPHA', reason: 'named contract id patched');
      // ...and its siblings are untouched (isolation).
      expect(_textOf(wire, 'test.b'), 'beta', reason: 'sibling untouched');

      // An empty contract id is rejected with an explicit error (fail closed),
      // not silently ignored.
      expect(
        () => catalogWithText(catalog, '', 'X'),
        throwsA(isA<StateError>()),
        reason: 'empty contract id rejected',
      );

      // A contract id that is not in the catalog is rejected with an explicit
      // error, not silently ignored.
      expect(
        () => catalogWithText(catalog, 'test.missing', 'X'),
        throwsA(isA<StateError>()),
        reason: 'missing contract id rejected',
      );
    },
  );
}
