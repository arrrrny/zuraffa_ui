/// Contract-id testing helpers for rendered `UiNode` screens.
///
/// The library is the deterministic testing surface of the v8 renderer: it
/// locates nodes by their stable `contractId`, drives them through
/// `WidgetTester` extensions, and emits `verify.v1` receipts that prove each
/// interaction and assertion.
///
/// It is a test-only dependency: consumer apps and `zfa verify` import it in
/// `dev_dependencies`, never in the production graph.
///
/// ```dart
/// import 'package:zuraffa_ui_testing/zuraffa_ui_testing.dart';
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

// The receipt role names stay in `zuraffa_ui` (the slice-preview receipt is
// production code and must not depend on a testing package); this barrel
// re-exports them so a test importing the harness gets the whole surface.
export 'package:zuraffa_ui/src/slice_preview/contract_receipt_roles.dart';
export 'src/catalog_test_helpers.dart';
export 'src/contract_id_finders.dart';
export 'src/slice_preview_verifier.dart';
export 'src/test_contract_id_runner.dart';
