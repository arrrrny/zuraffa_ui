/// Consumer-importable entrypoint for the contract-id test harness (ZUI-016).
///
/// The harness needs `flutter_test`, so it is exposed from this entrypoint
/// rather than from the flutter_test-free main barrel:
///
/// * the `contractId` finders and `WidgetTester` interactions
///   (`ContractIdFinders`, `ContractIdWidgetTester`),
/// * the `testContractId` runner and its receipts (`ContractReceipt`,
///   `contractReceiptMarker`, `contractReceiptSchema`),
/// * the slice-preview verifier (`SlicePreviewVerifier`).
///
/// Import this library from a consumer's `test_flutter/` suite via a
/// `package:zuraffa_ui_testing/contract_id.dart` URI. It is test-only: a
/// consumer imports it in `dev_dependencies`, never in the production graph.
/// The harness used to live under `test/` and had to be vendored per consumer;
/// it now ships from here, so there is a single copy to drift from.
library;

export 'src/contract_id_finders.dart';
export 'src/slice_preview_verifier.dart';
export 'src/test_contract_id_runner.dart';
