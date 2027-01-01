// Smoke coverage for the flutter_test-coupled harness in this directory.
//
// The helper files here are imported directly by consumer apps and by
// `zfa verify`, never through `lib/` (a lib/ file cannot reference
// flutter_test while it is only a dev dependency). This test proves the
// harness itself works — the contract-id finders, `pumpUiScreen`, the
// receipt runner and the scoped sink restore — so a broken harness fails
// here instead of in a consumer's first run.
import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_ui/dynamic_ui.dart';
import 'package:zuraffa_ui/zfa.dart';
import 'package:zuraffa_ui_testing/zuraffa_ui_testing.dart';

import 'contract_id_finders.dart';
import 'test_contract_id_runner.dart';

void main() {
  testContractId('smoke.harness', (tester) async {
    final store = ZfaStore(
      registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
        UiScreenDocument.descriptor,
      ]),
    );
    addTearDown(store.dispose);

    final screen = UiScreenDocument.fromTrusted(
      screenId: 'smoke.harness',
      title: 'Smoke',
      schemaVersion: 8,
      initialLocalParams: const <String, Object?>{},
      root: ZfaResponsiveScaffoldNode.fromTrusted(
        contractId: 'smoke.scaffold',
        appBar: const ZfaTextNode.fromTrusted(
          contractId: 'smoke.appbar',
          text: 'Smoke',
        ),
        body: ZfaColumnNode.fromTrusted(
          contractId: 'smoke.body',
          children: [
            const ZfaTextNode.fromTrusted(
              contractId: 'smoke.text',
              text: 'Harness alive',
            ),
          ],
        ),
        children: const [],
      ),
    );

    await tester.pumpUiScreen(
      screen,
      controller: NoopZfaController(),
      store: store,
    );
    tester.expectContractText('smoke.text', 'Harness alive');
  });

  test('runWithContractReceiptSink scopes and restores the sink', () async {
    final collected = <ContractReceipt>[];
    final previous = contractReceiptSink;

    await runWithContractReceiptSink(collected.add, () async {
      emitContractReceipt(
        const ContractReceipt(
          contractId: 'smoke.scope',
          role: ContractReceipt.roleTest,
          status: ContractReceipt.statusPassed,
        ),
      );
      expect(collected, hasLength(1));
    });

    expect(collected, hasLength(1));
    expect(contractReceiptSink, same(previous));
  });
}
