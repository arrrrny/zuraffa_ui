// Smoke test for the flutter_test-coupled harness (ZUI-016/019).
//
// The harness — the contract-id finders, the `testContractId` runner and the
// slice-preview verifier — lives in `test/` and is imported directly there:
// a `lib/` file cannot reference `flutter_test` while it is a dev dependency.
// Without a real test file the workspace gate's per-package `flutter test`
// step fails on "Test directory 'test' does not appear to contain any test
// files", so this file exercises the runner and the finders end to end.

import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/dynamic_ui.dart';

import 'contract_id_finders.dart';
import 'slice_preview_verifier.dart';
import 'test_contract_id_runner.dart';

void main() {
  group('contract receipt plumbing (ZUI-016)', () {
    test('emitContractReceipt writes one verify.v1 marker line', () async {
      final receipts = <ContractReceipt>[];
      await runWithContractReceiptSink(receipts.add, () async {
        emitContractReceipt(
          const ContractReceipt(
            contractId: 'smoke/harness',
            role: ContractReceipt.roleTest,
            status: ContractReceipt.statusPassed,
          ),
        );
      });

      expect(receipts, hasLength(1));
      final line = receipts.single.toMarkerLine();
      expect(line, startsWith(contractReceiptMarker));
      expect(line, contains(contractReceiptSchema));

      final payload =
          jsonDecode(
                line.substring(contractReceiptMarker.length),
              )
              as Map<String, Object?>;
      expect(payload['contractId'], 'smoke/harness');
      expect(payload['role'], ContractReceipt.roleTest);
      expect(payload['status'], ContractReceipt.statusPassed);
    });

    test('SlicePreviewVerifier is constructible with its default bound', () {
      expect(const SlicePreviewVerifier(), isA<SlicePreviewVerifier>());
    });
  });

  testContractId('smoke/harness/basic', (tester) async {
    final receipts = <ContractReceipt>[];
    final previousSink = contractReceiptSink;
    contractReceiptSink = receipts.add;
    addTearDown(() {
      contractReceiptSink = previousSink;
      // The runner emits the test-role receipt after the body returns, so by
      // tearDown it has landed: the whole contract is green.
      final testReceipts = receipts
          .where((receipt) => receipt.role == ContractReceipt.roleTest)
          .toList();
      expect(testReceipts, hasLength(1));
      expect(testReceipts.single.status, ContractReceipt.statusPassed);
      expect(
        receipts.where((r) => r.status == ContractReceipt.statusFailed),
        isEmpty,
      );
    });

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: ZfaContractMarker(
          contractId: 'smoke/marker',
          child: Text('hello'),
        ),
      ),
    );

    expect(find.byContractId('smoke/marker'), findsOneWidget);
    tester.expectContractText('smoke/marker', 'hello');
    tester.expectContractVisible('smoke/marker');
  });
}
