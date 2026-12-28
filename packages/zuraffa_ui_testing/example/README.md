# zuraffa_ui_testing Example

Standalone, offline Flutter test example exercising
`package:zuraffa_ui_testing/zuraffa_ui_testing.dart` against the local working
copy of `zuraffa_ui_testing`, `zuraffa_ui`, and `zuraffa_ast`.

## Setup & Run

```bash
cd packages/zuraffa_ui_testing/example
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --concurrency=2 test/example_verification_test.dart
```

No simulator, device, codegen, or network access is required.

> Note: Because `packages/zuraffa_ui_testing/pubspec.yaml` declares
> `resolution: workspace` and a hosted `zuraffa_ui` constraint for publishing,
> this standalone example uses `dependency_overrides` solely for the repo's
> own sibling packages (`zuraffa_ui` and `zuraffa_ast`) so it resolves the
> local checkout offline.

## Requirements Coverage

| Req ID | Feature Area | Public Surface | Assertions | Status |
| ------ | ------------ | -------------- | ---------- | ------ |
| REQ-20 | Contract-ID & Live-Patch Test Harness | `TestPatchLink`, `NoopZfaController`, `walkUiNodes`, `catalogWithText`, `ContractReceiptRoles` (re-exported from `zuraffa_ui/src/slice_preview/contract_receipt_roles.dart`) | `walkUiNodes` traverses layout, scaffold slots, async boundary templates, and collection items/templates; `catalogWithText` replaces text by `contractId`; `TestPatchLink` streams live patch frames into `UiScreenRenderer.live` and closes cleanly; `NoopZfaController` mounts cleanly; `ContractReceiptRoles` constants resolve | `PASS` |

## Known Gaps & Workarounds

None.
