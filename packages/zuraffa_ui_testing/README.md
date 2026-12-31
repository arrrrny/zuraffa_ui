# zuraffa_ui_testing

Test-only harness for [`zuraffa_ui`](https://pub.dev/packages/zuraffa_ui):
catalog test helpers, contract-id finders, a slice-preview verifier and more.

Consumer apps and `zfa verify` import it from `dev_dependencies`:

```yaml
dev_dependencies:
  zuraffa_ui_testing: ^8.0.0-dev.72
```

It is never a production dependency: the harness asserts the identified surface
of `zuraffa_ui` components from widget tests.

## What the public library exports

`package:zuraffa_ui_testing/zuraffa_ui_testing.dart` stays `flutter_test`-free
(`flutter_test` is a dev dependency and is banned from `dependencies:`, so a
`lib/` file cannot import it). The barrel re-exports:

- `src/catalog_test_helpers.dart` — `walkUiNodes`, `catalogWithText`,
  `TestPatchLink`, `NoopZfaController`
- `package:zuraffa_ui/src/slice_preview/contract_receipt_roles.dart` — the
  slice-preview receipt role names (production code, re-exported so a test
  importing the harness gets the whole surface)

```dart
import 'package:zuraffa_ui_testing/zuraffa_ui_testing.dart';
```

## The `test/`-only harness

The `flutter_test`-coupled harness lives under `test/` and is not part of the
published `lib/` surface:

- `SlicePreviewVerifier` — `test/slice_preview_verifier.dart`
- contract-id finders — `test/contract_id_finders.dart`
- the contract-id runner — `test/test_contract_id_runner.dart`

Those import `flutter_test`, so they are consumed directly from the package's
`test/` directory (the root repo's suites import them via relative paths)
rather than through the barrel.