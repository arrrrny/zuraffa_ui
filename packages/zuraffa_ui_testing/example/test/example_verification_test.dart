import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_ui/dynamic_ui.dart';
import 'package:zuraffa_ui/zfa.dart' show ShadApp, ShadThemeData;
import 'package:zuraffa_ui_testing/zuraffa_ui_testing.dart';

void main() {
  testWidgets('REQ-20: zuraffa_ui_testing harness & live patch link', (
    tester,
  ) async {
    final store = ZfaStore(
      registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
        UiScreenDocument.descriptor,
      ]),
    );
    addTearDown(store.dispose);

    final initial = UiScreenDocument.fromTrusted(
      screenId: 'testing.demo',
      title: 'Testing Demo',
      schemaVersion: 8,
      initialLocalParams: const <String, Object?>{},
      root: ZfaResponsiveScaffoldNode.fromTrusted(
        contractId: 'testing.scaffold',
        appBar: const ZfaTextNode.fromTrusted(
          contractId: 'testing.appbar',
          text: 'Testing Harness',
        ),
        body: ZfaColumnNode.fromTrusted(
          contractId: 'testing.body',
          children: [
            const ZfaTextNode.fromTrusted(
              contractId: 'testing.title',
              text: 'Before Patch',
            ),
            AsyncBoundaryUiNode.fromTrusted(
              contractId: 'testing.async',
              bind: 'domain:/items',
              loadingNode: const ZfaTextNode.fromTrusted(
                contractId: 'testing.loading',
                text: 'Loading',
              ),
              contentNode: const ZfaTextNode.fromTrusted(
                contractId: 'testing.content',
                text: 'Loaded',
              ),
              errorNode: const ZfaTextNode.fromTrusted(
                contractId: 'testing.error',
                text: 'Error',
              ),
            ),
            CollectionUiNode.fromTrusted(
              contractId: 'testing.list',
              items: const [
                ZfaTextNode.fromTrusted(
                  contractId: 'testing.item.1',
                  text: 'Item 1',
                ),
              ],
              itemTemplate: const ZfaTextNode.fromTrusted(
                contractId: 'testing.item.tpl',
                text: 'Template',
              ),
            ),
          ],
        ),
        children: const [],
      ),
    );

    // 1. walkUiNodes visits layout, scaffold slots, async templates & collection items.
    final ids = walkUiNodes(initial.root)
        .map((node) => node.contractId)
        .toList();
    expect(
      ids,
      containsAll(<String>[
        'testing.scaffold',
        'testing.appbar',
        'testing.body',
        'testing.title',
        'testing.async',
        'testing.loading',
        'testing.content',
        'testing.error',
        'testing.list',
        'testing.item.1',
        'testing.item.tpl',
      ]),
    );

    // 2. catalogWithText produces a patched document with replaced text.
    final patched = catalogWithText(initial, 'testing.title', 'After Patch');
    final patchedTitle = walkUiNodes(patched.root)
        .whereType<ZfaTextNode>()
        .firstWhere((node) => node.contractId == 'testing.title');
    expect(patchedTitle.text, 'After Patch');

    // 3. TestPatchLink & NoopZfaController drive UiScreenRenderer.live offline.
    store.upsert(UiScreenDocument.descriptor, initial);
    final link = TestPatchLink();
    final controller = NoopZfaController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ShadApp(
        theme: ShadThemeData(),
        home: UiScreenRenderer.live(
          screenId: 'testing.demo',
          controller: controller,
          store: store,
          link: link,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Before Patch'), findsOneWidget);

    await link.send(UiScreenDocumentPatch(root: PatchValue.set(patched.root)));
    await tester.pumpAndSettle();
    expect(find.text('After Patch'), findsOneWidget);
    await link.close();

    // 4. Re-exported ContractReceiptRoles constants resolve cleanly.
    expect(
      <String>[
        ContractReceiptRoles.tap,
        ContractReceiptRoles.enterText,
        ContractReceiptRoles.expectText,
        ContractReceiptRoles.expectVisible,
        ContractReceiptRoles.test,
      ],
      equals(<String>[
        'tap',
        'enterText',
        'expectText',
        'expectVisible',
        'test',
      ]),
    );

    // Verify controller stays mounted cleanly with no exceptions.
    expect(find.byType(Directionality), findsWidgets);
    expect(tester.takeException(), isNull);
    print('[PASS] REQ-20: zuraffa_ui_testing Contract-ID & Live-Patch Harness');
    print('ALL CHECKS PASSED');
  });
}
