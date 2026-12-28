# Workaround: `zfa-toast-barrel-export`

## Issue

- **GitHub issue**: https://github.com/arrrrny/zuraffa_ui/issues/448
- **Owning repo**: `arrrrny/zuraffa_ui`
- **Source**: `EXAMPLE_PLAN.md` (`REQ-02: Certified Action, Input & Overlay Components`)

## Why (Misfire + Root Cause)

`lib/zuraffa_ui.dart` exports `ZfaToaster` and `ZfaToasterState`, and
`lib/src/identified/components/zfa_toaster.dart` documents
`ZfaToaster.of(context).show(ZfaToast(title: const Text('Saved')))`, yet
`ZfaToast` is not re-exported from `lib/src/identified/components/zfa_toaster.dart`
or `lib/zuraffa_ui.dart`. A consumer importing only
`package:zuraffa_ui/zuraffa_ui.dart` cannot construct a `ZfaToast` to pass to
`ZfaToasterState.show`.

## What Changed

- `example/lib/certified_shell_demo.dart`: imports `package:zuraffa_ui/zfa.dart show ZfaToast;`
  solely to construct `ZfaToast` for `ZfaToaster.of(context).show(...)`.
- `example/test/suites/req_01_08.dart`: imports `ZfaToast` via `zfa.dart` in the
  REQ-02 toast verification test.

## Proper Implementation Plan

Export `ZfaToast` (and `ZfaToastVariant`) from
`lib/src/identified/components/zfa_toaster.dart`, add a compile-time/widget test
importing only `package:zuraffa_ui/zuraffa_ui.dart`, and update `api.txt` if
required.

## Exit Criteria

- [ ] `package:zuraffa_ui/zuraffa_ui.dart` exports `ZfaToast`.
- [ ] The `show ZfaToast` import workaround and marker comments are removed from
      `example/lib/certified_shell_demo.dart` and
      `example/test/suites/req_01_08.dart`.
- [ ] `flutter analyze` and `flutter test --concurrency=2 test/example_verification_test.dart`
      pass in `example/`.
