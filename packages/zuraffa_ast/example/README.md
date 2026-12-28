# zuraffa_ast Example

Standalone, offline, self-verifying pure-Dart example exercising
`package:zuraffa_ast/zuraffa_ast.dart` with zero Flutter dependency.

## Setup & Run

```bash
cd packages/zuraffa_ast/example
dart pub get
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart run bin/zuraffa_ast_example.dart
```

No codegen or network access is required.

## Requirements Coverage

| Req ID | Feature Area | Public Surface | Assertions | Status |
| ------ | ------------ | -------------- | ---------- | ------ |
| REQ-18 | AST Document, Nodes, Patches, Morphing & Companions | `UiScreenDocument`, `UiNode` sealed hierarchy (22 concrete `Zfa*` / branch nodes), `UiStyle`, `UiBreakpointStyles`, `*Morphing`, `ContractId`, `UiPatchOp`, `UiPatchTargetMissing`, `UiPatchFieldNotSettable`, `UiScreenPatchFrame`, `UiScreenLivePatchFrame`, `IntentTemplate`, `LocalizationKey`, `LocalizationCatalog`, `ProjectionGuard`, `ProjectionViolation`, `WireResult`/`WireOk`/`WireErr`/`WireViolation`, `isJsonSafe`, `jsonValueEquals`, `jsonValueHash` | Wire round-trip equality, null-clearing `copyWith`, morphing, patch apply + typed missing/not-settable errors, live patch decode, projection sanitization/audit, JSON safety/equality/hash | `WORKAROUND(arrrrny/zorphy#1387)` |
| REQ-19 | Binding URIs, Boundary Parser, Action Template & Schema | `ZfaBindingUri` (all 6 variants), `normalizeJsonPointer`, `encodeJsonPointer`, `isValidJsonPointer`, `UiScreenBoundaryParser`, `UiActionContext`, `UiActionTemplate`/`Ok`/`Violations`, `UiScreenSchemaVersion`, `uiDesignTokenNames`, `uiSupportedIcons`, `uiScreenJsonSchema` | Exhaustive 6-variant binding match, RFC 6901 / percent-encoding checks, boundary caps (`maxDepth: 32`, `maxNodes: 500`, `maxCollectionSize: 200`, `schemaVersion > 8`, unknown `nodeType`), typed action interpolation + unresolved violations, schema `$defs` | `PASS` |

Note on `encodeJsonPointer`: it percent-encodes URI segments while preserving
existing RFC 6901 `~0`/`~1` escapes (token-level `~`/`/` escaping lives in the
internal `escapePointerToken` helper).

## Known Gaps & Workarounds

- **`arrrrny/zorphy#1387`** (https://github.com/arrrrny/zorphy/issues/1387):
  Generated `*CopyWith` abstract interfaces omit the `_sentinel` default, so
  `very_good_analysis` reports `avoid_redundant_argument_values` on valid
  null-clearing calls (`copyWith(field: null)`). Targeted
  `// ignore: avoid_redundant_argument_values` comments are applied at the 3
  null-clearing assertions in `bin/zuraffa_ast_example.dart`; tracked in
  `.workarounds/zorphy-copywith-null-lint/workaround.md`.
