/// Contract-id testing helpers for rendered `UiNode` screens.
///
/// The library re-exports the flutter_test-free parts of the testing surface:
/// the receipt role names (production, from `zuraffa_ui`) and the catalog
/// helpers. The flutter_test-coupled harness (contract-id finders, the
/// `testContractId` runner, the slice-preview verifier) lives in `test/` and
/// is imported directly there — a `lib/` file cannot reference `flutter_test`
/// while it is a dev dependency (the fleet manifest bans it from
/// `dependencies`, and `depend_on_referenced_packages` requires it in
/// `dependencies` for `lib/` imports).
///
/// It is a test-only dependency: consumer apps and `zfa verify` import it in
/// `dev_dependencies`, never in the production graph.
library;

// The receipt role names stay in `zuraffa_ui` (the slice-preview receipt is
// production code and must not depend on a testing package); this barrel
// re-exports them so a test importing the harness gets the whole surface.
export 'package:zuraffa_ui/src/slice_preview/contract_receipt_roles.dart';

export 'src/catalog_test_helpers.dart';
