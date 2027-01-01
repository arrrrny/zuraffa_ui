import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_ui/dynamic_ui.dart';
import 'package:zuraffa_ui_testing/zuraffa_ui_testing.dart';

import 'test_contract_id_runner.dart';

void main() {
  test('harness loads and catalog helpers patch contract ids', () {
    expect(contractReceiptSchema, 'verify.v1');

    final store = ZfaStore(
      registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
        UiScreenDocument.descriptor,
      ]),
    );
    addTearDown(store.dispose);

    final document = UiScreenDocument.fromTrusted(
      screenId: 'smoke.test',
      title: 'Smoke',
      schemaVersion: 8,
      initialLocalParams: const <String, Object?>{},
      root: ZfaResponsiveScaffoldNode.fromTrusted(
        contractId: 'smoke.scaffold',
        body: ZfaColumnNode.fromTrusted(
          contractId: 'smoke.body',
          children: [
            const ZfaTextNode.fromTrusted(
              contractId: 'smoke.title',
              text: 'Before',
            ),
          ],
        ),
        children: const [],
      ),
    );

    expect(
      walkUiNodes(document.root).map((node) => node.contractId).toList(),
      containsAll(<String>['smoke.scaffold', 'smoke.body', 'smoke.title']),
    );

    final patched = catalogWithText(document, 'smoke.title', 'After');
    final patchedTitle = walkUiNodes(patched.root)
        .whereType<ZfaTextNode>()
        .firstWhere((node) => node.contractId == 'smoke.title');
    expect(patchedTitle.text, 'After');

    expect(contractReceiptMarker, startsWith('ZFA_VERIFY_V1:'));
  });
}
