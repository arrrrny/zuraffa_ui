// ZUI-016 harness: the contract-id testing surface.
//
// Every assertion drives a real rendered screen through the public
// `package:zuraffa_ui_testing/zuraffa_ui_testing.dart` API: nodes are found only by contractId,
// interactions go through `WidgetTester` extensions, and each interaction
// leaves a `verify.v1` receipt.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui_testing/zuraffa_ui_testing.dart';

final class _TestController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _TestController() : _state = ZfaSignal<Object>(Object(), Object());

  final ZfaSignal<Object> _state;

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async => throw UnimplementedError();

  @override
  void dispose() {}
}

ZfaStore _store() => ZfaStore(registry: ZfaTypeRegistry());

UiScreenDocument _screen() => UiScreenDocument.fromTrusted(
  screenId: 'catalog',
  title: 'Catalog',
  schemaVersion: 1,
  initialLocalParams: const <String, Object?>{},
  root: ZfaColumnNode.fromTrusted(
    contractId: 'layout.page',
    children: [
      const ZfaTextNode.fromTrusted(
        contractId: 'display.price_label',
        text: r'$39.90',
      ),
      InteractiveUiNode.fromTrusted(
        contractId: 'interactive.price_input',
        interactiveType: 'input',
        label: 'Price',
        enabled: true,
      ),
      InteractiveUiNode.fromTrusted(
        contractId: 'interactive.save_btn',
        interactiveType: 'button',
        label: 'Save',
        enabled: true,
      ),
    ],
  ),
);

void main() {
  late List<ContractReceipt> receipts;
  var expectRunnerReceipt = false;

  setUp(() {
    receipts = <ContractReceipt>[];
    contractReceiptSink = receipts.add;
    expectRunnerReceipt = false;
  });

  tearDown(() {
    // A failed contract already emitted a failed test receipt and rethrew, and
    // a body that failed before emitting anything leaves the list empty: never
    // re-assert here, or the real error is buried under a second failure.
    if (expectRunnerReceipt && receipts.isNotEmpty) {
      expect(receipts.last.role, ContractReceipt.roleTest);
    }
    contractReceiptSink = printContractReceipt;
  });

  testContractId('harness.catalog.save_btn', (tester) async {
    expectRunnerReceipt = true;
    await tester.pumpUiScreen(
      _screen(),
      controller: _TestController(),
      store: _store(),
    );

    expect(find.byContractId('layout.page'), findsOneWidget);
    expect(find.byContractId('display.price_label'), findsOneWidget);
    expect(find.byContractId('missing.node'), findsNothing);

    tester.expectContractVisible('display.price_label');
    await tester.enterContractText('interactive.price_input', '39.90');
    tester.expectContractText('interactive.price_input', '39.90');
    await tester.tapContract('interactive.save_btn');

    expect(
      receipts.map((receipt) => '${receipt.contractId}:${receipt.role}'),
      containsAll(<String>[
        'display.price_label:expectVisible',
        'interactive.price_input:enterText',
        'interactive.price_input:expectText',
        'interactive.save_btn:tap',
      ]),
    );
    expect(
      receipts.every(
        (receipt) => receipt.status == ContractReceipt.statusPassed,
      ),
      isTrue,
    );
  });

  testWidgets('a receipt is one verify.v1 marker line', (tester) async {
    const receipt = ContractReceipt(
      contractId: 'products.catalog.save_btn',
      role: ContractReceipt.roleTap,
      status: ContractReceipt.statusPassed,
    );

    final line = receipt.toMarkerLine();
    expect(line, startsWith('$contractReceiptMarker '));

    final json =
        jsonDecode(line.substring(contractReceiptMarker.length).trim())
            as Map<String, Object?>;
    expect(json['schema'], 'verify.v1');
    expect(json['kind'], 'ui_contract');
    expect(json['contractId'], 'products.catalog.save_btn');
    expect(json['role'], 'tap');
    expect(json['status'], 'passed');
    expect(json.containsKey('detail'), isFalse);
  });

  testWidgets('a failed assertion emits a failed receipt and rethrows', (
    tester,
  ) async {
    await tester.pumpUiScreen(
      _screen(),
      controller: _TestController(),
      store: _store(),
    );

    expect(
      () => tester.expectContractVisible('missing.node'),
      throwsA(isA<TestFailure>()),
    );
    expect(receipts, hasLength(1));
    expect(receipts.single.contractId, 'missing.node');
    expect(receipts.single.role, ContractReceipt.roleExpectVisible);
    expect(receipts.single.status, ContractReceipt.statusFailed);
  });

  testWidgets('the root layout marker is visible', (tester) async {
    await tester.pumpUiScreen(
      _screen(),
      controller: _TestController(),
      store: _store(),
    );

    expect(
      () => tester.expectContractVisible('layout.page'),
      returnsNormally,
    );
  });

  testWidgets('a parent contract does not match a nested child contract text', (
    tester,
  ) async {
    await tester.pumpUiScreen(
      _screen(),
      controller: _TestController(),
      store: _store(),
    );

    // `$39.90` is rendered by display.price_label, a child of layout.page.
    expect(
      () => tester.expectContractText('layout.page', r'$39.90'),
      throwsA(isA<TestFailure>()),
    );
    expect(receipts, hasLength(1));
    expect(receipts.single.contractId, 'layout.page');
    expect(receipts.single.role, ContractReceipt.roleExpectText);
    expect(receipts.single.status, ContractReceipt.statusFailed);
  });
}
