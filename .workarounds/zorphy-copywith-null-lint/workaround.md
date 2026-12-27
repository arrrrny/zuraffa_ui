# Workaround: `zorphy-copywith-null-lint`

## Issue

- **GitHub issue**: https://github.com/arrrrny/zorphy/issues/1387
- **Owning repo**: `arrrrny/zorphy`
- **Source**: `EXAMPLE_PLAN.md` (`REQ-18: zuraffa_ast Document, Nodes, Patches, Morphing & Zorphy Companions`)

## Why (Misfire + Root Cause)

Zorphy-generated `abstract interface class <Type>CopyWith` declares nullable
parameters with an implicit default of `null` (e.g., `String? typography`), while
the concrete `final class _<Type>CopyWith` uses `Object? typography = _sentinel`.
Under `very_good_analysis` (`avoid_redundant_argument_values`), legitimate
null-clearing calls like `baseStyle.copyWith(typography: null)` fail
`dart analyze --fatal-infos`, and removing `: null` as suggested silently breaks
null-clearing at runtime.

## What Changed

- `packages/zuraffa_ast/example/bin/zuraffa_ast_example.dart`: added inline
  `// ignore: avoid_redundant_argument_values` comments strictly on the three
  null-clearing `copyWith(...: null)` assertions.

## Proper Implementation Plan

Update Zorphy's `*CopyWith` emitter so abstract interface declarations no longer
advertise `null` as the default for sentinel-backed nullable parameters, then
regenerate `*.zorphy.dart` files and remove the `// ignore:` comments.

## Exit Criteria

- [ ] `arrrrny/zorphy#1387` lands and `zuraffa_ast` regenerates with the updated
      Zorphy release.
- [ ] All `// ignore: avoid_redundant_argument_values` suppressions and
      workaround markers for `zorphy-copywith-null-lint` are removed.
- [ ] `dart analyze --fatal-infos` and `dart run bin/zuraffa_ast_example.dart`
      pass in `packages/zuraffa_ast/example/`.
