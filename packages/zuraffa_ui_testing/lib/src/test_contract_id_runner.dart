// The `testContractId` runner and its structured receipts (ZUI-016).
//
// A receipt is the machine-readable proof that a `contractId` was actually
// interacted with or asserted on — finder presence alone is not coverage.
// Every receipt is one JSON document on one line behind
// [contractReceiptMarker], so `zfa verify` can scan the print events of
// `flutter test --machine` output and assemble `verify.v1.json` without
// parsing prose.
// The testing surface only runs inside a test. It is exported from the
// consumer entrypoint `package:zuraffa_ui_testing/contract_id.dart`; the
// package depends on `flutter_test` for it and is consumed dev-only.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:zuraffa_ui/src/slice_preview/contract_receipt_roles.dart';

/// The stable line prefix of every contract receipt.
///
/// A verifier scans test output line by line: a line starting with this
/// marker carries the JSON document that follows it.
const String contractReceiptMarker = 'ZFA_VERIFY_V1:';

/// The receipt schema id emitted by this library.
const String contractReceiptSchema = 'verify.v1';

/// One structured receipt: a `contractId`, the semantic [role] it played in
/// the test, and the [status] of that interaction.
@immutable
final class ContractReceipt {
  /// Creates a receipt for [contractId] with [role] and [status].
  const ContractReceipt({
    required this.contractId,
    required this.role,
    required this.status,
    this.detail,
  });

  /// The `contractId` the interaction or assertion addressed.
  final String contractId;

  /// The semantic role: one of the `role*` constants.
  final String role;

  /// `passed` or `failed`.
  final String status;

  /// Optional failure message, never a stack trace.
  final String? detail;

  /// The role of a tap interaction.
  static const String roleTap = ContractReceiptRoles.tap;

  /// The role of a text entry.
  static const String roleEnterText = ContractReceiptRoles.enterText;

  /// The role of a text assertion.
  static const String roleExpectText = ContractReceiptRoles.expectText;

  /// The role of a visibility assertion.
  static const String roleExpectVisible = ContractReceiptRoles.expectVisible;

  /// The role of the contract test itself.
  static const String roleTest = ContractReceiptRoles.test;

  /// The status of a successful interaction.
  static const String statusPassed = 'passed';

  /// The status of an interaction that threw.
  static const String statusFailed = 'failed';

  /// The wire form of this receipt.
  Map<String, Object?> toJson() => <String, Object?>{
    'schema': contractReceiptSchema,
    'kind': 'ui_contract',
    'contractId': contractId,
    'role': role,
    'status': status,
    if (detail != null) 'detail': detail,
  };

  /// The marker line a verifier reads out of test output.
  String toMarkerLine() => '$contractReceiptMarker ${jsonEncode(toJson())}';

  @override
  String toString() => toMarkerLine();
}

/// Receives every emitted [ContractReceipt].
typedef ContractReceiptSink = void Function(ContractReceipt receipt);

/// The sink receipts go to.
///
/// Defaults to [printContractReceipt]; a test harness (or a verifier running
/// in-process) swaps it to collect receipts instead of printing them.
ContractReceiptSink contractReceiptSink = printContractReceipt;

/// Writes [receipt] to stdout as one marker line.
void printContractReceipt(ContractReceipt receipt) {
  debugPrint(receipt.toMarkerLine());
}

/// Sends [receipt] to the active [contractReceiptSink].
void emitContractReceipt(ContractReceipt receipt) {
  contractReceiptSink(receipt);
}

/// The scopes [runWithContractReceiptSink] has entered, in entry order.
///
/// A stack rather than one captured previous sink: scopes may overlap when a
/// body is started without awaiting it, and the restore must then fall back to
/// the sink of the scope still running.
final List<_ContractReceiptSinkScope> _contractReceiptSinkScopes =
    <_ContractReceiptSinkScope>[];

/// The sink installed before the outermost scope entered.
ContractReceiptSink? _baseContractReceiptSink;

/// One entered [runWithContractReceiptSink] scope.
final class _ContractReceiptSinkScope {
  _ContractReceiptSinkScope(this.sink);

  final ContractReceiptSink sink;
}

/// Runs [body] with [sink] as the active [contractReceiptSink].
///
/// The previous sink is restored in a `finally`, so a body that throws cannot
/// leak the scoped sink into the next test. Overlapping scopes (a body started
/// without awaiting it) restore correctly too: exiting one re-installs the
/// most recently entered scope still running, and the outermost predecessor
/// once none is left.
Future<T> runWithContractReceiptSink<T>(
  ContractReceiptSink sink,
  Future<T> Function() body,
) async {
  final scope = _ContractReceiptSinkScope(sink);
  if (_contractReceiptSinkScopes.isEmpty) {
    _baseContractReceiptSink = contractReceiptSink;
  }
  _contractReceiptSinkScopes.add(scope);
  contractReceiptSink = sink;
  try {
    return await body();
  } finally {
    _contractReceiptSinkScopes.remove(scope);
    if (_contractReceiptSinkScopes.isEmpty) {
      contractReceiptSink = _baseContractReceiptSink!;
      _baseContractReceiptSink = null;
    } else {
      contractReceiptSink = _contractReceiptSinkScopes.last.sink;
    }
  }
}

/// Registers a widget test whose contract is [contractId].
///
/// The [body] drives the UI through the `WidgetTester` contract extensions
/// (`tapContract`, `enterContractText`, `expectContractText`,
/// `expectContractVisible`), each of which emits its own receipt. A final
/// `test`-role receipt records whether the whole contract test passed.
///
/// ```dart
/// testContractId('products.catalog.save_btn', (tester) async {
///   await tester.pumpUiScreen(screen, controller: controller, store: store);
///   await tester.enterContractText('products.catalog.price_input', '39.90');
///   await tester.tapContract('products.catalog.save_btn');
///   tester.expectContractText('products.catalog.price_label', r'$39.90');
/// });
/// ```
void testContractId(
  String contractId,
  Future<void> Function(WidgetTester tester) body, {
  String? description,
  bool? skip,
  Timeout? timeout,
  Object? tags,
}) {
  testWidgets(
    description ?? 'contract: $contractId',
    (tester) async {
      try {
        await body(tester);
        emitContractReceipt(
          ContractReceipt(
            contractId: contractId,
            role: ContractReceipt.roleTest,
            status: ContractReceipt.statusPassed,
          ),
        );
      } on Object catch (error, stackTrace) {
        emitContractReceipt(
          ContractReceipt(
            contractId: contractId,
            role: ContractReceipt.roleTest,
            status: ContractReceipt.statusFailed,
            detail: error.toString(),
          ),
        );
        Error.throwWithStackTrace(error, stackTrace);
      }
    },
    skip: skip,
    timeout: timeout,
    tags: tags,
  );
}
