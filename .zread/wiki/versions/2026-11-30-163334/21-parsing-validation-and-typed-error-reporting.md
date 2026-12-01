The UINode substrate accepts untrusted, machine-authored JSON and must convert it into a typed widget tree without ever crashing the host application. That requirement — **hostile input in, typed diagnostics out** — is the entire design pressure behind `ShadNodeParser` and the `UiParseException` family. This page dissects that boundary: the two entry points, the single-pass decoder, the error taxonomy, the composition caps, and the validation walk that produces a report instead of a tree. It is the reference layer beneath [UINode Pipeline: From Wire JSON to Widget Tree](19-uinode-pipeline-from-wire-json-to-widget-tree) and the enforcement mechanism for the vocabulary described in [Node Vocabulary and Code-Generated Union Types](20-node-vocabulary-and-code-generated-union-types).

Sources: [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L8-L21), [ui_errors.dart](lib/src/uinode/tree/ui_errors.dart#L1-L5)

## Two Entry Points, One Walk

The parser exposes exactly two operations over the same decoding machinery, and the distinction between them is the first architectural decision an integrator must internalize. `parse(Object? json)` is a **gate**: it returns a `ShadNodeTree` or throws, and it never returns a partial tree. `validate(Object? json)` is a **report**: it returns a `UiParseReport` whose `errors` list is the agent/CI contract, and it never builds a widget. Both accept either an encoded JSON string or an already-decoded map, and both funnel through `_decodePayload` before diverging.

```mermaid
flowchart TD
    A["Object? json"] --> B{"String?"}
    B -- "yes" --> C["jsonDecode"]
    C -- "FormatException" --> X1["UiParseError(malformed, root)"]
    B -- "no" --> D{"Map?"}
    D -- "no" --> X2["UiParseError(malformed, root)"]
    D -- "yes" --> E["normalise keys to String"]
    E --> F{"schemaVersion"}
    F -- "null" --> G["currentSchemaVersion"]
    F -- "int >= 1" --> H["accept as authored"]
    F -- "other" --> X3["UiParseError(malformed, root)"]
    H -- "> current" --> X4["UiVersionError(found, supported)"]
    G --> I{"has 'root'?"}
    H --> I
    I -- "no" --> X5["UiParseError(arity, root)"]
    I -- "yes" --> J{"entry point"}
    J -- "parse" --> K["_decodeNode → ShadNodeTree"]
    J -- "validate" --> L["_collect → UiParseReport"]
```

The asymmetry is deliberate: `parse` fails fast at the first violation because a tree is indivisible, while `validate` accumulates because a report is only useful when it is complete. The parser's own doc comment states the contract plainly — parse never returns a partial tree and never throws anything outside the `UiParseException` family.

Sources: [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L35-L74), [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L138-L199), [uinode-api.md](specs/1100-uinode-system/contracts/uinode-api.md#L21-L30)

## Envelope Decoding and the Version Contract

Before any node is examined, the envelope is normalized and versioned. `_decodePayload` is the only place that distinguishes a `String` from a `Map`: a string is decoded with `jsonDecode` and a `FormatException` is re-thrown as `UiParseError(kind: malformed, path: 'root')`; a `Map<String, dynamic>` passes through; any other `Map` is re-keyed with `k.toString()` so that non-string keys cannot leak into the schema check; anything else is `malformed` with the offending runtime type named in the message.

The version policy implements FR-8 exactly: an **absent** `schemaVersion` is accepted as the current version, a positive integer is accepted as authored, and a value greater than `currentSchemaVersion` raises `UiVersionError` carrying both `found` and `supported` — never a silent misparse of a future wire. Note the ordering subtlety that a non-integer or non-positive version is classified as `malformed` rather than as a version error; only a *newer* integer is a `UiVersionError`. The envelope must also contain a `root` key, whose absence is an `arity` violation at path `root`.

Sources: [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L145-L176), [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L178-L199), [spec.md](specs/1100-uinode-system/spec.md#L196-L201)

## Node Dispatch: Closed Keys, Open Types

The decoder's central tension is resolved by applying opposite policies at two different granularities. **Unknown `widgetType` values are tolerated; unknown keys on a known type are rejected.** A node whose `widgetType` is absent, empty, or not a string is a `schema` violation, but a node whose type is a well-formed string with no registered decoder becomes an `UnknownNode` preserving `widgetType`, `id`, and the untouched `raw` map. Conversely, `_checkKeys` rejects any key on a known type that is not in `_allowedKeys[type]` (with `widgetType` always permitted), which makes the v1 schema closed and typos detectable — the `'colo'` instead of `'color'` case is the canonical illustration.

This produces a clean forward-compatibility story: a future wire may add node *types* and still parse (degrading to `UnknownNode`), but it may not add *keys* to existing types without a major version bump. The decoder table pairs each wire type with a builder closure that reads props exclusively through typed readers, so no node is constructed from an unvalidated `dynamic`.

| Reader | Contract | Failure kind |
| --- | --- | --- |
| `_reqStr` / `_optStr` | non-empty / nullable string, text cap applied | `schema` |
| `_optBool` / `_optDouble` / `_optInt` | strict runtime type, no coercion | `schema` |
| `_optEnum` | membership in a fixed vocabulary set | `enumValue` |
| `_optToken` / `_optStyleToken` | token name; raw color rejected first | `colorRejected` then `enumValue` |
| `_optAction` | `{action: String, args: Map}` object | `schema` |
| `_reqChild` / `_childrenList` | exactly-one / array of nodes | `arity` / `schema` |
| `_options` / `_panes` / `_buttonActions` | required array with per-entry key check | `arity` / `schema` |

Two entries deserve special mention because they are not plain node lists. `_buttonActions` decodes `dialog.actions` through `_childrenList` and then rejects any entry that is not a `ButtonNode`, refusing to silently drop data. `_panes` handles `tabs.panes` where pane entries carry **no** `widgetType` on the wire, so it applies the `tabPane` key set directly and names paths `<path>/panes[i]`.

Sources: [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L205-L276), [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L280-L419), [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L1020-L1088), [parse_entry_test.dart](test/uinode/parse_entry_test.dart#L49-L111)

## The Typed Error Family

Every hostile-tree outcome is one of a small closed set of types, all rooted in a `sealed` base so that host code can switch exhaustively. `UiParseException` carries the two fields that make a diagnostic actionable — `path` (rooted at `root`, e.g. `root/content[2]/child`) and `message` — and three concrete subtypes add the discriminating payload.

```mermaid
classDiagram
    class UiParseException {
        <<sealed>>
        +String path
        +String message
        +toString() String
    }
    class UiParseError {
        +UiParseErrorKind kind
    }
    class UiTreeTooLarge {
        +UiCapKind cap
    }
    class UiVersionError {
        +int found
        +int supported
    }
    class UiParseReport {
        +List~UiParseException~ errors
        +bool ok
    }
    class UiNodeEvent {
        +String kind
        +String? path
    }
    UiParseException <|-- UiParseError
    UiParseException <|-- UiTreeTooLarge
    UiParseException <|-- UiVersionError
    note for UiParseReport "not an exception: the validate() outcome"
    note for UiNodeEvent "not an exception: the render-time channel"
```

`UiParseErrorKind` partitions rule violations into five causes, and the partition is what allows a host to distinguish an authoring bug from a hostile payload. `UiCapKind` names which composition limit was hit. One precision note for readers comparing this code against the design record: research D4 describes `UiTreeTooLarge` as a subtype of `UiParseError`, while the implementation extends the sealed base `UiParseException` directly — the code is the contract, and the practical consequence is that `catch (UiParseError)` does **not** catch cap violations.

| Type | Discriminator | Raised when |
| --- | --- | --- |
| `UiParseError` | `schema` | unknown key, wrong prop type, wrong value shape, non-object node |
| `UiParseError` | `enumValue` | prop outside its allowed vocabulary (`variant: 'mega'`) |
| `UiParseError` | `arity` | missing `root`, missing required child, missing `options`/`panes` |
| `UiParseError` | `colorRejected` | raw color where a theme-token name belongs |
| `UiParseError` | `malformed` | payload is not a JSON object, or `schemaVersion` is not a positive int |
| `UiTreeTooLarge` | `depth` / `nodes` / `textLength` | a composition cap was exceeded |
| `UiVersionError` | `found` / `supported` | wire major version is newer than the runtime |

Sources: [ui_errors.dart](lib/src/uinode/tree/ui_errors.dart#L8-L101), [research.md](specs/1100-uinode-system/research.md#L61-L76), [uinode-api.md](specs/1100-uinode-system/contracts/uinode-api.md#L51-L58)

## Composition Caps and Depth Accounting

Three caps bound the parser's resource envelope, all configurable per instance and all enforced **during** the walk rather than after it: `maxDepth` (default 32), `maxNodes` (default 500), and `maxTextLength` (default 10 000). Enforcing depth during descent is what makes the recursion safe — the parser cannot stack-overflow on a hostile tree because the limit is checked on entry to `_decodeNode`, before the recursive call is made.

| Cap | Default | Checked at | Boundary |
| --- | --- | --- | --- |
| `maxDepth` | 32 | `_decodeNode` entry, `depth > maxDepth` | depth 32 parses, 33 raises |
| `maxNodes` | 500 | `_visitedNodes` increment, `> maxNodes` | 500 nodes parse, 501 raises |
| `maxTextLength` | 10 000 | `_checkTextLength`, on every string read | 10 000 chars pass, 10 001 raises |

Depth accounting is threaded explicitly rather than inferred, and the threading is complete: `_reqChild`, `_childrenList`, `_options`, `_panes`, `_buttonActions`, and the `trigger`/`header`/`footer` decoders all pass `depth + 1` (or forward the current depth for list children, which are one level down by construction). A regression test pins this by nesting `sheet.trigger` chains 33 deep and asserting the `depth` cap fires — the exact shape that previously slipped past because `trigger` forwarded depth unchanged. The node counter is a parser-instance field reset once per `parse` call, so the root itself counts as node one.

Sources: [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L16-L33), [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L205-L220), [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L322-L334), [parser_test.dart](test/uinode/parser_test.dart#L19-L116)

## Validation as a Report: Path Semantics and the Multi-Error Walk

`validate` is not `parse` with the tree discarded — it is a second traversal with different error semantics, and understanding the difference matters when wiring it into CI. The envelope checks short-circuit into a single-element report (a bad version or a missing `root` yields exactly one error, because there is no tree left to walk). Below the envelope, `_collect` records the first violation per node and then descends into children so that sibling errors are all reported.

Descent is restricted by an explicit allowlist, `_childKeys` = `{content, children, child, header, footer, trigger, field, actions}`, with a dedicated branch for `panes`. This allowlist is the fix for a subtle false-positive class: a naive walk that descended into every `Map` would treat `padding`, `action`, and `args` objects as nodes and report spurious `widgetType` errors at `<path>/padding`. Because `UnknownNode` carries its payload in `raw` and option entries (`tabs`, `options`) are not nodes, the walk stops at unknown types entirely — there is nothing valid left to descend into.

Two behaviors are worth internalizing before relying on `validate` as a gate. First, errors are de-duplicated by `(path, message)` pair, so a repeated identical violation at the same path is reported once. Second, and more consequentially, `_collect` resets `_visitedNodes` to zero on entry, which means the **node and depth caps are enforced per subtree during validation, not globally** — a tree that `parse` rejects at 501 nodes can produce a `validate` report that is `ok` if the excess is spread across sibling subtrees. Use `parse` when the cap is the property you need to guarantee; use `validate` for schema diagnostics.

Sources: [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L41-L132), [parser_test.dart](test/uinode/parser_test.dart#L142-L203), [spec.md](specs/1100-uinode-system/spec.md#L219-L220)

## Theme-Token Purity at the Boundary

FR-5 and FR-16 make the parser the enforcement point for a rule that the type system alone cannot express: node props are `String`, so a raw color is a well-typed value that must nonetheless be refused. The parser applies a single regex — `^(#[0-9a-fA-F]{3,8}|0x[0-9a-fA-F]{6,8}|rgba?\(\s*[\d.,\s]+\))$` — inside both `_optToken` and `_optStyleToken`, and it runs **before** the enum membership check so that `#FF0000` is reported as `colorRejected` rather than as a confusing `enumValue` miss. Because every string prop flows through `_optStr`, the text-length cap is applied to token names as well.

The runtime half of the guarantee is a source-level gate: `prop_purity_test.dart` scans `lib/src/uinode/nodes` and `lib/src/uinode/tree` for the identifiers `Color` and `ColorSwatch` and fails if either appears, keeping the node and tree layers color-free while leaving the renderer free to resolve tokens against the ambient theme.

Sources: [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L307-L334), [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L954-L979), [prop_purity_test.dart](test/uinode/prop_purity_test.dart#L9-L68), [spec.md](specs/1100-uinode-system/spec.md#L184-L186)

## Forward Compatibility: UnknownNode and Render-Time Events

Parse-time tolerance and render-time tolerance are two halves of one policy. At parse time, an unrecognized `widgetType` yields `UnknownNode{widgetType, raw, id}` and its siblings are unaffected — the tree round-trips byte-stably because `raw` is preserved verbatim. At render time, `ShadNodeMapper` handles `UnknownNode` through `_unknown`, which branches on the renderer's `debugFallbacks` flag: `true` (the default) renders a visible `ShadUnknownPlaceholderMapper` naming the offending type, while `false` publishes a `UiNodeEvent(kind: 'unknownNodeOmitted', path: …)` and returns `SizedBox.shrink()`.

`UiNodeEvent` is deliberately **not** an exception. It is the render-time channel for conditions that must not throw — the renderer's contract is that a hostile or forward-dated tree degrades visibly rather than crashing the host. The event carries an optional `path` so a host can correlate the omission with the authored location, and the release-mode test asserts both the event count and that the omitted path is `children[1]`.

Sources: [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L237-L244), [shad_node_renderer.dart](lib/src/uinode/render/shad_node_renderer.dart#L32-L70), [shad_node_renderer.dart](lib/src/uinode/render/shad_node_renderer.dart#L454-L465), [renderer_unknown_test.dart](test/uinode/renderer_unknown_test.dart#L20-L63), [ui_errors.dart](lib/src/uinode/tree/ui_errors.dart#L103-L116)

## Host Integration: Mapping Failures to Behavior

The practical value of the typed family is that a host can map each class of failure to a distinct response without inspecting message strings. The table below is the recommended dispatch, derived from the sealed hierarchy and the two entry points.

| Observed condition | Detection | Recommended host behavior |
| --- | --- | --- |
| Payload is not JSON / not an object | `UiParseError(malformed)` from `parse` | reject the response, log the raw payload |
| Wire is from a newer major | `UiVersionError.found` vs `.supported` | refuse to render; surface a version-mismatch state |
| Tree is too large | `UiTreeTooLarge.cap` | reject, or re-parse with a larger configured cap |
| Authoring rule violated | `UiParseError.kind` | surface the `path` to the author; the path is the fix location |
| Unknown node type | no throw; `UnknownNode` in the tree | render as-is; optionally observe `unknownNodeOmitted` |
| CI / agent self-check | `UiParseReport.ok` | fail the build and print `errors` in walk order |

For the validation-only path the shape is minimal: construct a parser (optionally with non-default caps), call `validate`, and branch on `report.ok`. Because `UiParseReport.ok` is `errors.isEmpty` and `UiParseReport.ok()` is a named constructor for the empty case, a host never needs to construct the report itself.

Sources: [ui_errors.dart](lib/src/uinode/tree/ui_errors.dart#L88-L101), [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L142-L176), [uinode.dart](lib/uinode.dart#L1-L15)

## Verification and Gates

The parser's guarantees are pinned by four test files that map one-to-one onto the behaviors documented above, which is the pattern the rest of the repository follows for contract surfaces. `parse_entry_test.dart` covers string/map equivalence, the missing-version default, the four `UiParseErrorKind` causes reachable from a single node, and `UnknownNode` tolerance with sibling preservation. `parser_test.dart` covers the three caps including the `trigger`-chain depth regression, the version policy in both directions, validation-mode reporting, the prop-map false-positive regression, and the dialog-actions type check. `prop_purity_test.dart` is the static gate. `renderer_unknown_test.dart` covers the debug/release split.

The vocabulary itself is pinned by `uinode_surface_test.dart`, which asserts `ShadNodeParser().supportedWidgetTypes` equals the certified v1 set — additions and removals are contract changes and must land in that test. The same file performs a compile-time surface check that `ShadNodeParser`, `UiTreeTooLarge`, `UiVersionError`, `UiParseError`, and `UiNodeEvent` are all exported from `package:zuraffa_ui/uinode.dart`.

One narrow edge is worth knowing when hardening a host: `padding` is the only prop decoded outside the typed readers, via `PaddingSpec.fromJson`. A non-numeric inset value (e.g. `{"all": "x"}`) surfaces as a Dart cast error rather than a `UiParseError`, because the `Map` shape check passes and the cast happens inside the value object. Every other prop is guarded by a reader that throws only typed failures.

Sources: [parse_entry_test.dart](test/uinode/parse_entry_test.dart#L21-L141), [parser_test.dart](test/uinode/parser_test.dart#L118-L233), [uinode_surface_test.dart](test/uinode/uinode_surface_test.dart#L8-L40), [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L457-L472)

## Where to Go Next

The parser is the first stage of the pipeline; the node classes it produces are specified in [Node Vocabulary and Code-Generated Union Types](20-node-vocabulary-and-code-generated-union-types), and the `ActionId` values it validates are resolved at interaction time by [Action Registry and Renderer-Scoped State](22-action-registry-and-renderer-scoped-state). For the byte-stable emission that makes `UnknownNode` round-trip meaningful, continue to [Canonical JSON and Tree Equality](23-canonical-json-and-tree-equality). To see how these gates are enforced mechanically rather than by review, read [TDD Lane, Verification and Mutation Testing](25-tdd-lane-verification-and-mutation-testing), and for the end-to-end flow from wire to widget, return to [UINode Pipeline: From Wire JSON to Widget Tree](19-uinode-pipeline-from-wire-json-to-widget-tree).