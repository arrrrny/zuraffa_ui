# v8 dynamic UI (the UINode layer)

The UINode layer turns the component library into **serializable data**:
a screen arrives as JSON, is parsed into a typed node tree at a trust
boundary, rendered with the same engine widgets you would write by hand —
and can be updated in place through live patches. It is the substrate for
generative UI: a server or agent sends a screen, the app renders it, and
user interactions flow back as semantic intents.

The v7 serializer (spec 1100, retired by #154) is gone — its vocabulary is
migrated, never silently reinterpreted, by `bin/migrate_ui_v8.dart`.

Import the v8 layers through the main barrels:

```dart
// pure-Dart AST (Flutter-free, headless consumers):
import 'package:zuraffa_ui/ast.dart';
// or the Flutter-bound layers (boundary, renderer, registry):
import 'package:zuraffa_ui/dynamic_ui.dart';   // re-exported by zfa.dart
```

## The pipeline

```
JSON ──UiScreenBoundaryParser.parse──▶ typed UiScreenDocument (sealed UiNode tree, schemaVersion 1..8)
                                          │
                                          ├── UiScreenRenderer / LiveUiScreenRenderer ──▶ Widget tree
                                          │         ▲
                              UiScreenLivePatchFrame ─┘ (live morphs)
                                          │
 interactions ──intent template──▶ UiActionDispatcher ──▶ ZfaController
```

- **`UiScreenDocument`** — the aggregate root: `screenId`, `schemaVersion`
  (1..8, writers emit 8), `root` (a `UiNode`) and `initialLocalParams`.
  Patches change fields piecewise (`withScreenId`, `withTitle`,
  `withSchemaVersion`, `withRoot`, `withInitialLocalParams`).
- **`UiNode`** — a sealed union discriminated by `nodeType` (not zorphy's
  default `kind`): 10 layout + 12 display + `interactive_ui_node`,
  `collection_ui_node`, `slot_ui_node`, `async_boundary_ui_node` — 26 concrete
  tags. Every node carries `contractId` (required) and optionally
  `visibleWhen` / `style`; branch fields differ per variant (full prop table
  in the wire contract).
- **`UiScreenBoundaryParser`** — the trust boundary: `parse` returns
  `BoundaryOk<UiScreenDocument>` or `BoundaryErr` with JSON-pointer violations
  (never a thrown `TypeError`). Enforces the runtime caps (`maxDepth` 32,
  `maxNodes` 500, `maxCollectionSize` 200) and negotiates `schemaVersion`
  1..8, refusing a newer document.
- **`UiScreenRenderer` / `LiveUiScreenRenderer`** — registry-driven
  rendering: `UiScreenRenderer.fromDocument` / `fromWire` (the latter does
  parse + render in one widget and shows a `UiBoundaryErrorCard` for a
  rejected payload); `LiveUiScreenRenderer` morphs one stored document in
  place as `UiScreenLivePatchFrame` deltas stream over a `ZfaLink`.
- **`ZfaBindingUri`** — the binding grammar (`store:`, `store-query:`,
  `ui:`, `domain:`, `local:`) and its strict parser; display nodes bind
  reactively, async boundaries bind to a zuraffa v8 `AsyncSlice`.
- **`UiActionDispatcher`** — the intent boundary: a wire intent template
  `{'intent': <name>, …arguments}` is decoded through `ZfaIntentCodecRegistry`
  and submitted to a `ZfaController`. An in-flight intent digest disables its
  control and shows a spinner; unknown intents surface as typed callbacks,
  never crashes.
- **`bin/migrate_ui_v8.dart`** — converts a retired v7 document into a typed
  v8 `UiScreenDocument` (idempotent, contract ids preserved, every
  diagnostic structured). Without `--apply` the run is a dry run that prints
  every decision; with it, it writes `<name>.v8.json` next to each source.

## Minimal example

```dart
import 'dart:convert';

import 'package:zuraffa_ui/dynamic_ui.dart';

final decoded = const UiScreenBoundaryParser().parse(
  jsonDecode(rawJson) as Map<String, Object?>,
);
switch (decoded) {
  case BoundaryOk<UiScreenDocument>(:final value):
    // bounded and typed — hand it to the renderer
    UiScreenRenderer.fromDocument(value, controller: controller, store: store);
  case BoundaryErr<UiScreenDocument>(:final violations):
    // each violation carries a JSON-pointer path, expected and actual
    for (final violation in violations) {
      // report / surface the violation (path, expected, actual)
    }
}
```

A screen described as data — no host-side JSON handling, and a rejected
payload renders a diagnosed error card instead of crashing.

## Wire contract

The JSON shape is a cross-repo contract (consumed by `zuraffa` and
`zuraffa_agent` tooling). The normative reference is
[docs/ast-v8-wire-contract.md](https://github.com/arrrrny/zuraffa_ui/blob/master/docs/ast-v8-wire-contract.md),
with the v7 → v8 migration inventory and the retirement of the v7 serializer;
the v1 API coverage audit lives in
`specs/1100-uinode-system/contracts/uinode-api.md`.