/// Contract-id testing helpers for rendered `UiNode` screens.
///
/// The library is the deterministic testing surface of the v8 renderer: it
/// locates nodes by their stable `contractId`, drives them through
/// `WidgetTester` extensions, and emits `verify.v1` receipts that prove each
/// interaction and assertion.
///
/// ```dart
/// import 'package:zuraffa_ui/testing.dart';
///
/// void main() {
///   testContractId('products.catalog.save_btn', (tester) async {
///     await tester.pumpUiScreen(screen, controller: controller, store: store);
///     await tester.enterContractText('products.catalog.price_input', '39.90');
///     await tester.tapContract('products.catalog.save_btn');
///     tester.expectContractVisible('products.catalog.price_label');
///   });
/// }
/// ```
library;

export 'src/slice_preview/slice_preview_verifier.dart';
export 'src/testing/contract_id_finders.dart';
export 'src/testing/test_contract_id_runner.dart';
