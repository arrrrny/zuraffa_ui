// AC2: a test in zuraffa_ui proves the public entrypoint
// `package:zuraffa_ui_testing/contract_id.dart` exports the contract-id
// harness the vendored copy relied on — `ContractIdFinders.byContractId`,
// `testContractId`, `ContractReceipt`, `contractReceiptMarker` and
// `contractReceiptSchema` — and that it works from a package import.
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui_testing/contract_id.dart';

/// A hit-testable marker so `tapContract` reaches a real widget.
Widget _marker(String contractId) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(
    child: ZfaContractMarker(
      contractId: contractId,
      child: GestureDetector(
        onTap: () {},
        child: const SizedBox(width: 48, height: 48),
      ),
    ),
  ),
);

void main() {
  late List<ContractReceipt> receipts;

  setUp(() {
    receipts = <ContractReceipt>[];
    contractReceiptSink = receipts.add;
  });

  tearDown(() {
    contractReceiptSink = printContractReceipt;
  });

  testWidgets(
    'entrypoint exports ContractIdFinders.byContractId and ContractIdWidgetTester.tapContract',
    (tester) async {
      await tester.pumpWidget(_marker('entrypoint.tap'));

      expect(find.byContractId('entrypoint.tap'), findsOneWidget);

      await tester.tapContract('entrypoint.tap');

      final tap = receipts.singleWhere(
        (r) => r.role == ContractReceipt.roleTap,
      );
      expect(tap.contractId, 'entrypoint.tap');
      expect(tap.status, ContractReceipt.statusPassed);
    },
  );

  testContractId('entrypoint.contract', (tester) async {
    await tester.pumpWidget(_marker('entrypoint.contract'));

    expect(find.byContractId('entrypoint.contract'), findsOneWidget);
    await tester.tapContract('entrypoint.contract');
    tester.expectContractVisible('entrypoint.contract');

    expect(
      receipts
          .where((r) => r.role == ContractReceipt.roleTap)
          .single
          .contractId,
      'entrypoint.contract',
    );
  });

  test(
    'entrypoint exports ContractReceipt/contractReceiptMarker/contractReceiptSchema',
    () {
      const receipt = ContractReceipt(
        contractId: 'entrypoint.receipt',
        role: ContractReceipt.roleTap,
        status: ContractReceipt.statusPassed,
      );

      final line = receipt.toMarkerLine();
      expect(line, startsWith('$contractReceiptMarker '));

      final json =
          jsonDecode(line.substring(contractReceiptMarker.length).trim())
              as Map<String, Object?>;
      expect(json['schema'], contractReceiptSchema);
      expect(json['kind'], 'ui_contract');
      expect(json['contractId'], 'entrypoint.receipt');
      expect(json['role'], ContractReceipt.roleTap);
    },
  );
}
