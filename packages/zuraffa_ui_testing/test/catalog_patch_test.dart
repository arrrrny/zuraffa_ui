import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/zfa.dart';
import 'package:zuraffa_ui_testing/zuraffa_ui_testing.dart';

void main() {
  test('catalogWithText patches a text node by contract id', () {
    final doc = UiScreenDocument.fromTrusted(
      screenId: 'testing.patch',
      title: 'Patch Test',
      schemaVersion: 8,
      initialLocalParams: const <String, Object?>{},
      root: ZfaResponsiveScaffoldNode.fromTrusted(
        contractId: 'testing.scaffold',
        appBar: const ZfaTextNode.fromTrusted(
          contractId: 'testing.appbar',
          text: 'original',
        ),
        children: const [],
      ),
    );

    final patched = catalogWithText(doc, 'testing.appbar', 'patched');

    final wire =
        jsonDecode(jsonEncode(patched.toWire())) as Map<String, Object?>;
    expect(_findText(wire, 'testing.appbar'), 'patched');
  });
}

String? _findText(Object? node, String contractId) {
  if (node is Map<String, Object?>) {
    if (node['contractId'] == contractId) return node['text'] as String?;
    for (final value in node.values) {
      final found = _findText(value, contractId);
      if (found != null) return found;
    }
  } else if (node is List<Object?>) {
    for (final value in node) {
      final found = _findText(value, contractId);
      if (found != null) return found;
    }
  }
  return null;
}
