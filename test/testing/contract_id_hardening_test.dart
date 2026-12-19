// ZUI-016 harness hardening (issue #237): descriptive marker resolution
// failures, stack-trace preservation across the receipt-emitting catches, and
// the scoped receipt sink helper.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui_testing/zuraffa_ui_testing.dart';

const ContractReceipt _receipt = ContractReceipt(
  contractId: 'products.catalog.save_btn',
  role: ContractReceipt.roleTap,
  status: ContractReceipt.statusPassed,
);

Future<void> _pumpMarkers(WidgetTester tester, List<String> contractIds) {
  return tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          for (final contractId in contractIds)
            ZfaContractMarker(
              contractId: contractId,
              child: const SizedBox(width: 10, height: 10),
            ),
        ],
      ),
    ),
  );
}

void main() {
  group('runWithContractReceiptSink', () {
    late ContractReceiptSink previousSink;

    setUp(() {
      previousSink = contractReceiptSink;
    });

    tearDown(() {
      contractReceiptSink = previousSink;
    });

    test(
      'captures receipts for the body and restores the previous sink',
      () async {
        final outer = <ContractReceipt>[];
        final inner = <ContractReceipt>[];
        contractReceiptSink = outer.add;

        final result = await runWithContractReceiptSink(inner.add, () async {
          emitContractReceipt(_receipt);
          return 42;
        });

        expect(result, 42);
        expect(inner, <ContractReceipt>[_receipt]);
        expect(outer, isEmpty);

        // The sink is the previous one again: a later receipt lands in `outer`.
        emitContractReceipt(_receipt);
        expect(outer, <ContractReceipt>[_receipt]);
      },
    );

    test('restores the previous sink when the body throws', () async {
      final outer = <ContractReceipt>[];
      final inner = <ContractReceipt>[];
      contractReceiptSink = outer.add;

      await expectLater(
        runWithContractReceiptSink<void>(
          inner.add,
          () async => throw StateError('body failed'),
        ),
        throwsA(isA<StateError>()),
      );

      emitContractReceipt(_receipt);
      expect(outer, <ContractReceipt>[_receipt]);
      expect(inner, isEmpty);
    });
  });

  group('marker resolution', () {
    testWidgets('a single marker resolves to its element', (tester) async {
      await _pumpMarkers(tester, const ['layout.page']);

      expect(find.contractElement('layout.page'), isA<Element>());
    });

    testWidgets('a missing contract id fails naming the contract id', (
      tester,
    ) async {
      await _pumpMarkers(tester, const ['layout.page']);

      expect(
        () => find.contractElement('missing.node'),
        throwsA(
          isA<TestFailure>().having(
            (failure) => failure.toString(),
            'message',
            allOf(
              contains('missing.node'),
              contains('0 widgets'),
              isNot(contains('StateError')),
            ),
          ),
        ),
      );
    });

    testWidgets(
      'a duplicated contract id fails naming the contract id and the count',
      (tester) async {
        await _pumpMarkers(tester, const ['dup.node', 'dup.node']);

        expect(
          () => find.contractElement('dup.node'),
          throwsA(
            isA<TestFailure>().having(
              (failure) => failure.toString(),
              'message',
              allOf(contains('dup.node'), contains('2 widgets')),
            ),
          ),
        );
      },
    );
  });

  group('stack-trace preservation', () {
    testWidgets('a failed interaction keeps its original trace', (
      tester,
    ) async {
      await _pumpMarkers(tester, const ['layout.page']);

      Object? caughtError;
      StackTrace? caughtTrace;
      try {
        await tester.tapContract('missing.node');
      } on Object catch (error, stackTrace) {
        caughtError = error;
        caughtTrace = stackTrace;
      }

      expect(caughtError, isA<FlutterError>());
      expect(caughtTrace, isNotNull);
      // A frame from the original throw site (flutter_test's controller) proves
      // the trace survived the receipt catch: a plain `throw error` there would
      // start at the rethrow site and lose every frame below it.
      expect(
        caughtTrace.toString(),
        contains('flutter_test/src/controller.dart'),
      );
    });
  });
}
