The UINode layer is the generative-UI substrate of this package: a constrained JSON vocabulary in, a native zuraffa_ui widget tree out, with no host-side JSON interpretation anywhere in between. This page documents the pipeline as one continuous architecture — the envelope and node union that constitute the intermediate representation, the single-walk parser that gates hostile input, the renderer that maps nodes to widgets, and the cross-cutting contracts (theme tokens, action IDs, lifted state, canonical JSON) that make the pipeline deterministic and round-trippable. It is written for developers who need to extend the vocabulary, embed the renderer in a host, or reason about failure behavior under agent-authored traffic.

## The Three-Stage Architecture

The pipeline has exactly three stages separated by two typed boundaries, and every design decision in the layer serves the purity of those boundaries. A **wire payload** (a JSON string or decoded map) enters `ShadNodeParser`, which either produces an immutable `ShadNodeTree` or throws a member of the sealed `UiParseException` family — parse never returns a partial tree and never throws anything else. The tree then enters `ShadNodeRenderer`, a `StatefulWidget` that recursively maps each node to a certified component via one mapper per node kind, resolving style tokens against the ambient `ShadTheme` at build time. The reverse direction (canonical JSON emission) is a third, authoring-side path that shares the node union but not the parser's tolerance rules. The critical invariant is that **nodes are pure data**: strings, numbers, booleans, enum strings, token references, nested nodes, and `ActionId` values — closures, widget instances, and raw colors are structurally unrepresentable, enforced both by the entity definitions and by a source-scanning test gate.

```mermaid
flowchart LR
    subgraph Wire
        J[JSON string / decoded Map]
    end
    subgraph Parse["ShadNodeParser (single walk)"]
        V{schemaVersion gate}
        D[_decodeNode dispatch]
        C[caps: depth 32 / nodes 500 / text 10000]
    end
    subgraph Model["ShadNodeTree (immutable)"]
        R[root: ShadNode sealed union]
    end
    subgraph Render["ShadNodeRenderer (StatefulWidget)"]
        S[NodeRenderScope store]
        M[ShadNodeMapper switch]
    end
    W[Widget tree: ShadButton, ShadCard, ...]
    K[canonicalJson: byte-stable emission]

    J --> V --> D --> C --> R
    R --> M --> W
    R --> K
    S -. lifted state .- M
```

The envelope is deliberately minimal: `ShadNodeTree` carries only `schemaVersion` and a non-null `root`, with deep equality delegated to canonical-form byte comparison because the generated node equality is identity-based for lists and maps. The layer's public surface is a single barrel (`package:zuraffa_ui/uinode.dart`) re-exported from the main `zfa.dart` barrel, and the wire names (`ShadNodeParser`, `ShadNodeRenderer`, `UiActionRegistry`, the error classes) are a cross-repo contract — the contract document states explicitly that changes to these names and shapes are breaking changes for downstream zuraffa and zuraffa_agent consumers.

Sources: [uinode.dart](lib/src/uinode/uinode.dart#L1-L15), [shad_node_tree.dart](lib/src/uinode/tree/shad_node_tree.dart#L1-L34), [uinode-api.md](specs/1100-uinode-system/contracts/uinode-api.md#L1-L28), [uinode.dart](lib/uinode.dart#L1-L19)

## Stage One: The Wire Envelope and the Node Union

Everything entering the pipeline is an envelope of the form `{"schemaVersion": 1, "root": {...}}`, where each node object is discriminated by a `widgetType` string. The vocabulary is closed and certified: 24 component kinds (button, badge, text, card/cardHeader/cardFooter, input, select/selectOption, checkbox, switch, radioGroup/radioOption, formItem, tabs/tab/tabPane, progress, separator, tooltip, sheet, dialog, popover, toast) plus 9 structural primitives (row, column, stack, padding, expanded, sizedBox, listView, image, icon), with `UnknownNode` as the forward-compatibility escape hatch. The union base `$$ShadNode` is declared `abstract` in source and generated as a `sealed` class by Zorphy — a constraint that forces all node classes into one library, documented in the source as a workaround for an upstream generator limitation. The wire discriminator is **derived, not stored**: an extension's exhaustive switch maps each class to its wire name, so a node labeled `button` can never masquerade as a `card`, and adding a class without a wire name is a compile error. `UnknownNode` is the sole exception — its discriminator is data, the unrecognized string exactly as it appeared on the wire, alongside the untouched raw map.

| Aspect | Component nodes | Structural nodes | UnknownNode |
|---|---|---|---|
| Count in v1 | 24 kinds (18 families) | 9 kinds | 1 kind |
| Children | typed lists / single nodes | typed lists / single nodes | raw map, uninterpreted |
| Discriminator source | derived from class | derived from class | stored wire string |
| Styling currency | theme-token strings | token strings / numeric spacing | none (opaque) |
| Round-trip guarantee | byte-stable canonical | byte-stable canonical | raw preserved verbatim |

Two hand-written value objects complete the data model: `ActionId` (a name plus verbatim args map, with deep order-insensitive equality and hashing so structurally equal actions from separately parsed nodes compare equal) and `PaddingSpec` (logical insets with a fixed canonical key order — an all-around inset collapses to `{"all":…}`, otherwise the four edges emit in alphabetical order, zeros included). Both live in the nodes library precisely because they must be color-free and closure-free like every other prop.

Sources: [nodes.dart](lib/src/uinode/nodes/nodes.dart#L1-L99), [nodes.dart](lib/src/uinode/nodes/nodes.dart#L351-L395), [props.dart](lib/src/uinode/nodes/props.dart#L1-L112), [uinode_surface_test.dart](test/uinode/uinode_surface_test.dart#L1-L41)

## Stage Two: Parsing as a Gate, Validation as a Report

`ShadNodeParser` exposes two entry points over the same schema tables, and the distinction is architectural rather than cosmetic. `parse` is a **gate**: it walks the payload once and throws the first `UiParseException` subtype it encounters — `UiParseError` (schema, enumValue, arity, colorRejected, malformed), `UiTreeTooLarge` (depth/nodes/textLength caps), or `UiVersionError` (a `schemaVersion` newer than the runtime's supported major). `validate` is a **report**: it runs the same walk in multi-error mode, descending only into keys that hold child nodes (`content`, `children`, `child`, `header`, `footer`, `trigger`, `field`, `actions`, plus pane contents), collecting every violation with its node path and building zero widgets — the CI and agent-side self-check contract. Both entry points accept either an encoded JSON string or an already-decoded map, normalizing through a single `_decodePayload` that converts non-string-keyed maps and rejects non-object payloads as malformed.

The dispatch core is a table of per-type decoder closures keyed by wire name, gated by an `_allowedKeys` table that rejects any unknown key on a known type before decoding begins. Around that core sit the uniform prop readers — `_reqStr`/`_optStr` with text-length checks, `_optBool`, `_optDouble`, `_optInt`, `_optEnum` with per-prop vocabularies, `_optAction` for the `{action, args}` shape, `_reqChild`/`_childrenList` for arity — and two token-aware readers: `_optToken` and `_optStyleToken` run a color-shaped regex (`#hex`, `0x…`, `rgb()/rgba()`) *before* the enum membership check, so a raw color surfaces as `colorRejected` rather than a misleading enum miss. Composition caps are enforced during descent (depth incremented through every child edge including trigger chains, node counter incremented per `_decodeNode` call), which makes the single walk O(n) and structurally incapable of stack-overflowing on a depth-1000 payload.

```mermaid
flowchart TD
    A[payload: String or Map] --> B[_decodePayload]
    B --> C{schemaVersion}
    C -- newer major --> E1[UiVersionError]
    C -- ok / absent=current --> D{root present?}
    D -- no --> E2[UiParseError arity]
    D -- yes --> F[_decodeNode: depth/count caps]
    F --> G{widgetType known?}
    G -- no --> H[UnknownNode: raw preserved]
    G -- yes --> I[_checkKeys then decoder]
    I --> J[prop readers: types, enums, tokens]
    J --> K[ShadNodeTree]
    H --> K
```

The version policy is deliberately asymmetric: a missing `schemaVersion` is accepted as the current version, an equal-or-older version parses, and a newer major fails with `UiVersionError` carrying both `found` and `supported` — never a silent misparse of a future wire. Unknown types are tolerated at parse (counted as one node, raw preserved) so agent-side toolchains can round-trip trees authored against newer vocabularies; the debug/release degradation decision is deferred entirely to the renderer.

Sources: [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L15-L176), [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L205-L334), [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L555-L624), [ui_errors.dart](lib/src/uinode/tree/ui_errors.dart#L1-L116), [parser_test.dart](test/uinode/parser_test.dart#L18-L140)

## Stage Three: Rendering, Lifted State and Action Dispatch

`ShadNodeRenderer` is a `StatefulWidget` whose state implements a small host seam (`ShadNodeRenderHost`: the action registry, the debug-fallback flag, and an event channel) and wraps its subtree in a `NodeRenderScope` — an `InheritedWidget` over a plain `Map<String, Object?>` store. The recursive `ShadNodeMapper` is a `StatelessWidget` whose build is one exhaustive switch over the sealed union: each case either delegates to a dedicated mapper from `node_mappers.dart` or handles plumbing inline (children recursion with structural paths like `root/content[2]`, action dispatch, state reads/writes). Interactive nodes invert the usual ownership: the mapper reads the current value from the scope (`NodeRenderScope.state<T>(context, _stateKey) ?? node.value`), and writes changes back via `NodeRenderScope.put`, while the mapper's own `setState` drives the local rebuild — the store write deliberately does not notify, so re-renders stay scoped to the interactive widget.

The **state key** is `node.id ?? path`, which produces two distinct sharing semantics worth internalizing: within one renderer, two nodes sharing an `id` share one state slot by design (host-addressable controllers), while two renderers of the same tree never share state because each renderer owns its own store map. Paths derive from tree structure, so identical JSON re-renders deterministically, and pane children carry pane-indexed paths (`panes[i]`) specifically so same-shaped panes cannot collide. Action dispatch is fire-and-forget through `UiActionRegistry.dispatch`, which never throws: an unregistered name surfaces through `onUnknownAction`, a throwing handler through `onHandlerError`, and with no observers installed the failure is reported via `FlutterError` in debug and swallowed in release — sibling interactions stay live in every case.

| Concern | Mechanism | Failure mode |
|---|---|---|
| Interactive state | `NodeRenderScope` store keyed by `id ?? path` | none — per-renderer isolation |
| Style resolution | ambient `ShadTheme` at mapper build time | token restyle, zero tree edits |
| Actions | `UiActionRegistry` name → handler | typed callbacks, never a crash |
| Unknown node (debug) | `ShadUnknownPlaceholderMapper` visible box | none — placeholder renders |
| Unknown node (release) | omitted + `UiNodeEvent('unknownNodeOmitted')` | observable, non-fatal |
| Overlay auto-open | post-frame `_open()` with `stateKey`-named routes | route named `zfa.overlay.sheet.<key>` |

Overlay nodes (sheet, dialog, popover) share one `ShadOverlayTriggerMapper` that renders the trigger, opens the native overlay on tap, auto-opens once on mount when `open: true`, and names its pushed routes from the node's state key so host route observers can identify them. Hand-built trees that violate arity (a `TooltipNode` with a null child, which the entity permits but the parser rejects) degrade to an empty box rather than crashing the build — the renderer is defensive even against trees that never passed through the parser.

Sources: [shad_node_renderer.dart](lib/src/uinode/render/shad_node_renderer.dart#L32-L83), [shad_node_renderer.dart](lib/src/uinode/render/shad_node_renderer.dart#L233-L264), [shad_node_renderer.dart](lib/src/uinode/render/shad_node_renderer.dart#L456-L465), [renderer_scope.dart](lib/src/uinode/render/renderer_scope.dart#L1-L37), [ui_action_handler.dart](lib/src/uinode/actions/ui_action_handler.dart#L27-L104), [renderer_form_test.dart](test/uinode/renderer_form_test.dart#L97-L148), [renderer_overlay_test.dart](test/uinode/renderer_overlay_test.dart#L166-L228)

## Cross-Cutting Contracts: Tokens, Purity and Canonical Form

Three contracts cut across all stages and are what make the pipeline safe for agent traffic. **Theme-token purity**: style props are token-name strings resolved through the ambient theme at render time, and raw colors are rejected twice — at parse by the color regex in the token readers, and at test time by a source gate that scans `nodes/` and `tree/` for any `Color`/`ColorSwatch` token and fails if one appears. The renderer is the only layer allowed to touch color, and it does so exclusively through `ShadTheme.of(context)`. **Action opacity**: an `ActionId` never carries behavior; args pass through the registry verbatim, and the registry's handlers are host-registered closures that exist only in the host's Dart process — nothing callable ever travels through JSON. **Byte-stable canonical form**: `canonicalJson` emits compact JSON with a fixed per-type key order (`widgetType`, `id`, then props in schema order, absent props omitted), making the canonical form the diffing currency between agents and tests; `shadNodeEquals`/`shadTreeEquals` define deep equality as byte-equality of canonical forms, and the round-trip suite proves `canonical(parse(canonical(tree))) == canonical(tree)` for every node kind over a seeded prop-space generator.

| Contract | Enforced at | Test evidence |
|---|---|---|
| No raw colors in props | parse regex + source scan gate | `prop_purity_test.dart` |
| Byte-stable key order | hand-written canonical walker | `canonical_json_test.dart` |
| Every kind round-trips | seeded generator, 3 variations/type | `nodes/round_trip_test.dart` |
| Vocabulary is exactly the certified set | pinned `supportedWidgetTypes` set | `uinode_surface_test.dart` |
| ≥20 fixtures render | 21 committed JSON fixtures | `golden_test.dart` (Linux-gated) |
| Unknown nodes degrade, never throw | debug/release split | `renderer_unknown_test.dart` |

The golden suite deserves one note for contributors: goldens are Linux-rendered artifacts (macOS drifts ~0.2% on shadows and handles), so comparisons run only on Linux CI while other platforms verify parse-and-render-without-throw; regeneration happens exclusively on Linux with `--update-goldens`. The end-to-end host experience is intentionally two calls — `ShadNodeParser().parse(jsonString)` then `ShadNodeRenderer(tree: tree, actions: UiActionRegistry(handlers: {...}))` — with zero host-side JSON handling, which is the acceptance bar the spec sets for the author→render path.

Sources: [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L307-L334), [canonical_json.dart](lib/src/uinode/tree/canonical_json.dart#L1-L93), [prop_purity_test.dart](test/uinode/prop_purity_test.dart#L1-L69), [round_trip_test.dart](test/uinode/nodes/round_trip_test.dart#L1-L41), [golden_test.dart](test/uinode/golden_test.dart#L1-L43), [quickstart.md](specs/1100-uinode-system/quickstart.md#L72-L88)

## Extending the Pipeline

Adding a node kind is a coordinated edit across five sites, each of which fails loudly if skipped: declare the `$XxxNode` abstract in the single nodes library and add it to `explicitSubTypes` (the sealed exhaustiveness contract), regenerate the Zorphy part, add the wire name to the `ShadNodeX` exhaustive switch (compile error if missing), add the allowed-keys set and decoder closure to the parser's schema tables, and add the mapper case to `ShadNodeMapper.build` plus the canonical key order and emission case. The vocabulary is versioned: additions are minor schema bumps that older runtimes absorb via `UnknownNode`, while removals or renames are major bumps gated by `UiVersionError`. The coverage audit records what v1 deliberately excludes — tier-1 simple variants (avatar, alert, textarea, slider, …) as additive follow-ups, tier-2 interaction-heavy families (accordion, calendar, table, …) as pending their own state-model specs — so the boundary of the certified vocabulary is a documented decision rather than an accident.

Sources: [nodes.dart](lib/src/uinode/nodes/nodes.dart#L25-L75), [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L626-L952), [shad_node_renderer.dart](lib/src/uinode/render/shad_node_renderer.dart#L102-L231), [canonical_json.dart](lib/src/uinode/tree/canonical_json.dart#L15-L75), [coverage-audit.md](specs/1100-uinode-system/coverage-audit.md#L1-L77), [uinode-api.md](specs/1100-uinode-system/contracts/uinode-api.md#L96-L102)

## Where to Go Next

The vocabulary itself — every node class, its prop surface, and the code-generation seam that produces the sealed union — is documented in [Node Vocabulary and Code-Generated Union Types](20-node-vocabulary-and-code-generated-union-types). For the typed error taxonomy and the multi-error validation walk in depth, continue to [Parsing, Validation and Typed Error Reporting](21-parsing-validation-and-typed-error-reporting). The action registry and renderer-scoped state model get their own treatment in [Action Registry and Renderer-Scoped State](22-action-registry-and-renderer-scoped-state), and the byte-stability and deep-equality machinery in [Canonical JSON and Tree Equality](23-canonical-json-and-tree-equality). To see how the UINode surface sits among the package's three public libraries, return to [Three Public Libraries: Skin Barrel, Engine Barrel and UINode Surface](14-three-public-libraries-skin-barrel-engine-barrel-and-uinode-surface).