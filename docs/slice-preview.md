# Slice previews (ZUI-021)

A slice preview renders a composed v8 feature slice's serialized
`UiScreenDocument`s in the real Flutter renderer and emits comparable,
hash-bound evidence. The agent workflow is **only** the canonical Zuraffa
lifecycle:

```text
zfa slice compose checkout --backend mock
zfa slice run checkout --scenario nominal
zfa slice run checkout --scenario failing
zfa slice verify checkout --json
```

`zuraffa_ui` ships no `zui` or `zuraffa_ui` application-generation CLI: it is
the UI adapter those commands consume, and Zuraffa owns the slice manifest,
process orchestration and aggregate receipt.

## What the package supplies

| Type | Role |
| --- | --- |
| `SlicePreviewSpec` / `SlicePreviewRoute` / `SlicePreviewAssets` | The UI-side adapter input: declared routes, document/schema references and their bytes, the scenario, the reviewed native-slot allowlist. |
| `SlicePreviewResolver` | Resolves route→document→schema before launch and reports every failure as a `SlicePreviewDiagnostic`. |
| `SlicePreviewScenarioState` | Seeds a real `AsyncSlice` into an isolated `ZfaDomainState` for one deterministic scenario. |
| `SlicePreviewHost` | The real Flutter host: mounts `UiScreenRenderer` for exactly one declared route. |
| `SlicePreviewReceipt` | The versioned (`slice_preview.v1`) verdict envelope with hashes, coverage and diagnostics. |
| `SlicePreviewVerifier` (`packages/zuraffa_ui_testing/test/slice_preview_verifier.dart`) | Drives contract-ID interactions in a widget test and produces the receipt. |

## Scenarios

`idle`, `loading`, `ready`, `refreshing`, `failed`, `stale`, `empty`, `slow`,
`corruptBoundary`.

Each seeds an actual `AsyncSlice` (never a screenshot): `idle`/`loading` show the
loading template, `ready`/`refreshing`/`empty` show content, `failed`/`stale`
show the error template (`stale` additionally keeps the last good data on the
slice), `slow` is a load with a 2-second settle bound, and `corruptBoundary`
marks a deliberately malformed fixture document.

## Verdicts

One verdict per run: `pass`, `behaviorFailure`, `boundaryFailure`,
`unsupportedSlot`, `missingCoverage`, `timeout`, `inconclusiveEnvironment`.

- A finder that merely resolves is not coverage: only a passed interaction
  receipt covers a contract ID.
- A malformed, oversized or version-mismatched document is
  `boundaryFailure`; a slot outside the manifest allowlist is
  `unsupportedSlot`.
- An unrun preview is never green.

## Comparability

`SlicePreviewReceipt.normalizedHash` is a digest of the receipt without
volatile fields (duration). It binds the screen, document, schema and scenario
hashes, the renderer surface version, the SDK version and the source/candidate
identity, so replaying unchanged inputs yields an equal hash while changing a
document, a scenario, the SDK or the source commit invalidates prior evidence.

## Native slots

A native capability is reachable only when the slice manifest allowlists it in
`SlicePreviewSpec.allowedSlots` **and** the host's `ZfaWidgetRegistry`
registers a builder for it. JSON can select a registered slot id with typed
parameters; it can never name a Dart class, an import or a production service.

## Example

```dart
final spec = SlicePreviewSpec(
  sliceId: 'checkout',
  initialRoute: '/checkout/confirmation',
  routes: const [
    SlicePreviewRoute(
      path: '/checkout/confirmation',
      documentPath: 'checkout/confirmation.ui.json',
      schemaPath: 'ui_screen_document.schema.json',
    ),
  ],
  scenario: SliceScenario.ready,
  allowedSlots: {'map.view'},
);

final resolution = const SlicePreviewResolver().resolve(spec, assets);
```
