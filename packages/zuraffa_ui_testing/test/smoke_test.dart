// Workspace gate smoke test for the zuraffa_ui_testing harness member.
//
// The federated plugin gate runs `flutter test` in every workspace member;
// packages/zuraffa_ui_testing had no *_test.dart file (its test/ directory
// holds the flutter_test-coupled harness helpers the package exports for
// consumers), so the step failed with exit 1 and
// "Test directory test does not appear to contain any test files."
//
// This smoke test loads the harness barrel and exercises the pure receipt
// logic (ContractReceipt marker round-trip) so the member has a real test
// file and the workspace gate passes. Deterministic and pump-free: the
// receipt is a plain data object, not a widget.
//
// Lands via PR #615 (CI run 53081940962, job 164374768519); mirrors the
// fix 630 smoke test (commit 2e284f76), which resolved the same gate
// failure for the same member on another branch, as did fix 619 (commit
// 678950b8) and fix 614 (commit f3592c52).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui_testing/zuraffa_ui_testing.dart';

import 'test_contract_id_runner.dart';

void main() {
  test('harness barrel exports the catalog helpers and receipt roles', () {
    // The barrel is the flutter_test-free consumer surface; referencing these
    // symbols proves it resolves and the package analyzes clean.
    expect(catalogWithText, isNotNull);
    expect(ContractReceiptRoles.tap, isNotEmpty);
  });

  test('ContractReceipt emits the verifier marker line', () {
    const receipt = ContractReceipt(
      contractId: 'zui.smoke',
      role: ContractReceipt.roleTest,
      status: ContractReceipt.statusPassed,
    );
    final line = receipt.toMarkerLine();
    expect(line, startsWith('$contractReceiptMarker {'));
    expect(receipt.toString(), line);

    final doc = jsonDecode(line.split(' ').last) as Map<String, Object?>;
    expect(doc['schema'], contractReceiptSchema);
    expect(doc['kind'], 'ui_contract');
    expect(doc['contractId'], 'zui.smoke');
    expect(doc['role'], ContractReceipt.roleTest);
    expect(doc['status'], 'passed');
  });
}
