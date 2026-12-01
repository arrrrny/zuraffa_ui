The UINode substrate deliberately splits a rendered tree into two halves that never touch: **data** (what the tree *is*) and **behavior** (what happens when the user acts). This page documents the second half — the `UiActionRegistry` that resolves semantic action names into host code, and the `NodeRenderScope` that lifts interactive state out of the widget tree and into a per-renderer store keyed by structural path. Both exist to satisfy one architectural constraint: identical input JSON must produce a deterministic widget tree, and no interaction may ever crash the host. Sources: [spec.md](specs/1100-uinode-system/spec.md#L187-L210)

## Two Halves of Interaction

A node's `action` prop is not a callback. It is a value object — `ActionId(name, args)` — that is opaque to the entire render layer. The renderer's only job is to hand the name and args to a registry at the moment of interaction; the registry's only job is to find a host handler or report that it could not. State, meanwhile, never lives in the JSON: it lives in a `Map<String, Object?>` owned by the renderer's `State` object and exposed to descendants through an `InheritedWidget`. The consequence is that the widget tree is a pure function of `(tree, store)`, and the store is a pure function of the interaction history of one renderer instance.

```mermaid
flowchart LR
    JSON["Wire JSON"] -->|parse| TREE["ShadNodeTree<br/>(data only)"]
    TREE -->|render| REND["ShadNodeRenderer<br/>(StatefulWidget)"]
    REND --> STORE["Map&lt;String, Object?&gt;<br/>renderer-scoped store"]
    REND --> SCOPE["NodeRenderScope<br/>(InheritedWidget)"]
    SCOPE --> MAP["ShadNodeMapper<br/>path + node"]
    MAP -->|read / write| STORE
    MAP -->|ActionId| REG["UiActionRegistry"]
    REG -->|resolved| H["Host handler<br/>(name, args)"]
    REG -->|unknown name| U["onUnknownAction"]
    REG -->|handler threw| E["onHandlerError"]
```

Sources: [shad_node_renderer.dart](lib/src/uinode/render/shad_node_renderer.dart#L59-L83), [renderer_scope.dart](lib/src/uinode/render/renderer_scope.dart#L11-L36)

## ActionId: A Behavior-Free Wire Reference

`ActionId` is the smallest possible carrier of intent: a required non-empty `name` and an optional `args` map that is passed to the host **verbatim**. There is no `VoidCallback`, no closure, no function-typed field anywhere in the node union — the only interactive surface the wire format can express is `{action, args}`. Equality is deep on args via `mapEquals`, and `hashCode` is order-insensitive (`Object.hashAllUnordered` over entries), which matters because two structurally identical actions parsed from separate nodes must compare equal even though `Map.of` keeps their arg maps at distinct identities. Sources: [props.dart](lib/src/uinode/nodes/props.dart#L3-L40), [actions_test.dart](test/uinode/actions_test.dart#L114-L126)

Parsing is strict about shape but agnostic about content. `_optAction` rejects a non-map value, a missing or empty `action` name, and a non-map `args`; it then stringifies arg keys so the map is always `Map<String, dynamic>`. Nothing validates that the name is *known* — that is a render-time concern, and by design. Sources: [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L387-L419)

## UiActionRegistry: Resolution, Containment, Observability

The registry is a plain name→handler map plus two optional observers. It is intentionally not a stream, not a `ChangeNotifier`, and not a service locator: hosts that want nothing but a debug log pay nothing, and hosts that want structured telemetry install the two callbacks. The constructor copies the incoming map (`Map.of`), so a host mutating its own literal afterwards cannot retroactively rewire a live renderer, while `register`/`unregister` remain available for dynamic wiring.

| Member | Signature | Contract |
|---|---|---|
| `register` | `void register(String name, UiActionHandler handler)` | Adds or replaces; last write wins |
| `unregister` | `void unregister(String name)` | Idempotent removal |
| `handles` | `bool handles(String name)` | Introspection without dispatching |
| `dispatch` | `void dispatch(String name, Map<String, dynamic> args)` | **Never throws** — the central invariant |
| `onUnknownAction` | `void Function(String name)?` | Fired when no handler is registered |
| `onHandlerError` | `void Function(String name, Object error, StackTrace st)?` | Fired when a handler throws |

Sources: [ui_action_handler.dart](lib/src/uinode/actions/ui_action_handler.dart#L27-L53), [uinode-api.md](specs/1100-uinode-system/contracts/uinode-api.md#L35-L43)

`dispatch` is the only place in the layer where an exception could plausibly escape, so it is written as an exhaustive containment routine. An unresolved name short-circuits to `onUnknownAction`; a resolved handler runs inside a bare `catch` (deliberately `avoid_catches_without_on_clauses`, because handlers may throw `Error` as well as `Exception`) and short-circuits to `onHandlerError`. With no observer installed, the failure is reported through `FlutterError.reportError` under the library tag `zuraffa_ui/uinode` in debug and silently swallowed in release. Either way the call stack unwinds normally and sibling widgets remain interactive.

```mermaid
flowchart TD
    A["dispatch(name, args)"] --> B{"_handlers[name]"}
    B -- "null" --> C{"onUnknownAction?"}
    C -- "yes" --> D["onUnknownAction(name)"]
    C -- "no" --> E["debug: FlutterError.reportError<br/>release: swallowed"]
    B -- "handler" --> F["handler(name, args)"]
    F -- "returns" --> G["done"]
    F -- "throws" --> H{"onHandlerError?"}
    H -- "yes" --> I["onHandlerError(name, error, st)"]
    H -- "no" --> J["debug: reportError<br/>release: swallowed"]
```

Sources: [ui_action_handler.dart](lib/src/uinode/actions/ui_action_handler.dart#L63-L103)

The behavioral guarantee is verified end-to-end, not just at the unit level: a tree with a resolvable button, an unregistered button, and a throwing button is pumped, all three are tapped in sequence, and the assertions are that the unknown name arrives via callback, the throwing name arrives via `onHandlerError`, the sibling still increments its counter, and `tester.takeException()` is null. Sources: [actions_test.dart](test/uinode/actions_test.dart#L38-L112)

## Wiring Actions into the Render Tree

The renderer exposes a deliberately narrow seam to its mapper tree — `ShadNodeRenderHost`, with exactly three members: `actions`, `debugFallbacks`, and `publishEvent`. Mappers never see the `State` object, the store, or the widget's props directly; they see this interface. That is what makes the mapper tree testable in isolation and what keeps the state store private to one renderer instance. Sources: [shad_node_renderer.dart](lib/src/uinode/render/shad_node_renderer.dart#L19-L30)

Every dispatch funnels through one private helper, `_dispatch(ActionId?)`, which no-ops on a null action and otherwise forwards `action.name` and `action.args` untouched. The set of nodes that actually dispatch is smaller than the set of nodes that *can* carry an action, and the difference is a contract detail worth internalizing:

| Node | Interactive prop | State written to scope | Dispatches |
|---|---|---|---|
| `button` | `onPressed` | — | yes |
| `input` | `onSubmitted` | `String` on change | yes (submit) |
| `checkbox` | `onChanged` | `bool` | yes |
| `switch` | `onChanged` | `bool` | yes |
| `radioGroup` | `onChanged` | `String` | yes |
| `tabs` | `onChanged` | `String` (active value) | yes |
| `sheet` / `dialog` / `popover` | `onOpen` (trigger tap or `open: true`) | — | yes |
| `select` | `onChanged` | `String` | **no** — the node has no `action` prop |
| `tab` | — | — | **no** — mapped to a label only; the parent `tabs` action fires |
| `toast` | — | — | **no** — presentation is the host's choice |

Sources: [shad_node_renderer.dart](lib/src/uinode/render/shad_node_renderer.dart#L235-L240), [shad_node_renderer.dart](lib/src/uinode/render/shad_node_renderer.dart#L268-L394), [nodes.dart](lib/src/uinode/nodes/nodes.dart#L555-L582), [node_mappers.dart](lib/src/uinode/render/node_mappers.dart#L674-L703)

Note the asymmetry between `input` and `select`: both are text-ish fields with lifted state, but only `input` can notify the host, because `SelectNode`'s allowed-key set omits `action` entirely. A host that needs a change notification from a select must wrap it in a `formItem` or observe the surrounding tree. Similarly, `toast` carries an `action` in the entity but the mapper intentionally drops it — the class comment states that overlay presentation through the host's `ShadToaster` is the host's decision. Sources: [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L574-L574), [node_mappers.dart](lib/src/uinode/render/node_mappers.dart#L688-L702)

One implementation note that contradicts the written contract: `uinode-api.md` declares `ShadNodeRenderer extends StatelessWidget` with a required `actions`, while the shipped class is a `StatefulWidget` with an **optional** `actions` that defaults to a fresh `UiActionRegistry()`. The constructor is therefore non-`const` by design — a `const` default would canonicalize into a single shared mutable registry across every renderer in the process. Sources: [uinode-api.md](specs/1100-uinode-system/contracts/uinode-api.md#L45-L49), [shad_node_renderer.dart](lib/src/uinode/render/shad_node_renderer.dart#L32-L57)

## Renderer-Scoped State: NodeRenderScope

`NodeRenderScope` is an `InheritedWidget` wrapping a bare `Map<String, Object?>`. Its two static accessors are the entire public state API: `state<T>(context, key)` reads with a cast, `put(context, key, value)` writes. Two properties define its semantics. First, `updateShouldNotify` returns `false` unconditionally — writing state never rebuilds the subtree, because the interactive mapper that wrote it owns its own `setState` and rebuilds locally. Second, the store is created in `_ShadNodeRendererState`, so it is scoped to one `State` object and therefore to one renderer instance; two renderers of the same tree hold two independent stores. Sources: [renderer_scope.dart](lib/src/uinode/render/renderer_scope.dart#L11-L36), [shad_node_renderer.dart](lib/src/uinode/render/shad_node_renderer.dart#L59-L83)

```mermaid
flowchart TB
    subgraph R1["ShadNodeRenderer #1 (State A)"]
        S1["store A"] --> SC1["NodeRenderScope A"]
        SC1 --> M1["mappers…<br/>key = id ?? path"]
    end
    subgraph R2["ShadNodeRenderer #2 (State B)"]
        S2["store B"] --> SC2["NodeRenderScope B"]
        SC2 --> M2["mappers…<br/>key = id ?? path"]
    end
    T["same ShadNodeTree instance"] --> R1
    T --> R2
```

Sources: [shad_node_renderer.dart](lib/src/uinode/render/shad_node_renderer.dart#L72-L82), [renderer_form_test.dart](test/uinode/renderer_form_test.dart#L97-L148)

### Key derivation: the path grammar

Each `ShadNodeMapper` carries a `path` string, and the state key is `node.id ?? path`. Paths are built compositionally during the recursive descent, so they are a pure function of tree structure: `root` at the top, then `/child`, `/field`, `/trigger`, `/header`, `/footer`, `/content[i]`, `/children[i]`, `/actions[i]`, `/panes[i]` as the mapper descends. A checkbox at `root/children[0]/children[1]` is therefore addressable without any host cooperation, and re-parsing identical JSON reproduces identical keys — which is exactly the determinism FR-11 demands. Sources: [shad_node_renderer.dart](lib/src/uinode/render/shad_node_renderer.dart#L242-L264), [research.md](specs/1100-uinode-system/research.md#L78-L95)

The `id` override is the host's escape hatch: when a node carries `id`, that string replaces the path as the key, so a host can address state stably across tree edits that would otherwise shift structural paths. The precedence is strictly `id` first, path second, with no namespacing between the two — which yields one sharp edge. Because the store is untyped and reads are `as T?` casts, reusing one `id` across two node kinds with different value types (a `bool` checkbox and a `String` input, say) is a type error waiting to happen at read time. Ids should be treated as type-stable, per-renderer keys. Sources: [shad_node_renderer.dart](lib/src/uinode/render/shad_node_renderer.dart#L242-L242), [renderer_scope.dart](lib/src/uinode/render/renderer_scope.dart#L27-L29)

### Which nodes hold state, and what they store

State is read as `initial` and written on change; the mapper then seeds a native engine widget with it. The `?? n.value` fallback is what makes the JSON's `value` prop the *default* rather than the *truth* — once a user interacts, the store wins for the lifetime of that renderer.

| Node | Store type | Seed fallback | Write trigger |
|---|---|---|---|
| `input` | `String` | `n.value` | `onChanged` |
| `select` | `String` | `n.value` | `onChanged` |
| `checkbox` | `bool` | `n.value ?? false` | `onChanged` |
| `switch` | `bool` | `n.value ?? false` | `onChanged` |
| `radioGroup` | `String` | `n.value` | `onChanged` |
| `tabs` | `String` | `n.value` | `onChanged` |

Sources: [shad_node_renderer.dart](lib/src/uinode/render/shad_node_renderer.dart#L291-L394)

The write path is split across two layers in a way that matters for anyone extending the mapper set. `NodeRenderScope.put` only mutates the map; the *rebuild* comes from the mapper's own `setState` — `ShadSelectMapper`, `ShadCheckboxMapper`, and `ShadSwitchMapper` are `StatefulWidget`s that mirror the value locally and call `widget.onChanged` after `setState`, while `ShadInputMapper` and `ShadTabsMapper` are stateless and rely on the parent rebuild. The scope is therefore a *shared record*, not a reactive store: nothing subscribes to it, and `updateShouldNotify => false` guarantees it. Sources: [node_mappers.dart](lib/src/uinode/render/node_mappers.dart#L299-L352), [node_mappers.dart](lib/src/uinode/render/node_mappers.dart#L355-L424), [renderer_scope.dart](lib/src/uinode/render/renderer_scope.dart#L31-L35)

The independence guarantee is asserted with a deliberately adversarial fixture: one tree containing two checkboxes that share the *same* `id` (`shared`) but sit at different paths, rendered by two separate `ShadNodeRenderer`s. Tapping the first renderer's left checkbox must flip `checkboxes[0]` and leave `checkboxes[2]` false — proving the store, not the id, is the isolation boundary. The test's own comment records the subtlety: same-id nodes *within one renderer* share state by design. Sources: [renderer_form_test.dart](test/uinode/renderer_form_test.dart#L97-L148)

## Overlay Identity: stateKey as a Route Name

The state key does double duty for overlay nodes. `ShadOverlayTriggerMapper` receives `stateKey: _stateKey` and uses it to name the pushed route — `zfa.overlay.sheet.<key>` and `zfa.overlay.dialog.<key>` — because a nameless route is reported as `route.unidentified` by `ZuraffaRouteObserver`, and the UINode renderer is public surface. The popover branch does not push a route; it toggles a `ShadPopoverController` instead. `open: true` auto-opens once via a post-frame callback, which is what makes a JSON-authored dialog appear without a trigger node. Sources: [node_mappers.dart](lib/src/uinode/render/node_mappers.dart#L599-L648), [shad_node_renderer.dart](lib/src/uinode/render/shad_node_renderer.dart#L406-L452), [renderer_overlay_test.dart](test/uinode/renderer_overlay_test.dart#L166-L228)

## Degradation and the Event Channel

The third member of the host seam, `publishEvent`, is the release-mode counterpart to the debug placeholder. An `UnknownNode` renders a visible `ShadUnknownPlaceholderMapper` when `debugFallbacks` is true (the default); when false it emits `UiNodeEvent(kind: 'unknownNodeOmitted', path: …)` and returns `SizedBox.shrink()`. The event carries the structural path, so a host can correlate an omission with the exact subtree position — the test asserts `path` contains `children[1]` while both siblings still render. Sources: [shad_node_renderer.dart](lib/src/uinode/render/shad_node_renderer.dart#L456-L465), [ui_errors.dart](lib/src/uinode/tree/ui_errors.dart#L103-L116), [renderer_unknown_test.dart](test/uinode/renderer_unknown_test.dart#L41-L62)

## Invariants Worth Carrying Forward

Three invariants hold across both subsystems, and each is enforced by a test rather than by convention. **Dispatch never throws** — unknown names and throwing handlers are contained, and siblings stay interactive. **State is renderer-local** — the store dies with the `State` object, so identical JSON in two renderers yields two independent interaction histories. **The tree is data** — no node prop can carry behavior, a rule the source gate enforces by failing if any node prop accepts a `Color`-typed value. The design rationale is recorded as a pair of decisions: path-keyed scope over inherited controllers (state survives re-parse but not renderer teardown, and stays scope-addressable), and a registry with callbacks over a broadcast stream (no dependency for hosts that want none, still observable for hosts that do). Sources: [research.md](specs/1100-uinode-system/research.md#L78-L111), [prop_purity_test.dart](test/uinode/prop_purity_test.dart#L10-L33), [data-model.md](specs/1100-uinode-system/data-model.md#L84-L92)

## Where to Go Next

The action and state layers are the last two pieces of the render path; the substrate itself is documented in [UINode Pipeline: From Wire JSON to Widget Tree](19-uinode-pipeline-from-wire-json-to-widget-tree), and the node classes whose `action` and `id` props this page consumes are enumerated in [Node Vocabulary and Code-Generated Union Types](20-node-vocabulary-and-code-generated-union-types). For the validation pass that decides whether an `ActionId` is even well-formed before any renderer sees it, see [Parsing, Validation and Typed Error Reporting](21-parsing-validation-and-typed-error-reporting); for the byte-stable serialization that makes `ActionId` equality meaningful across parses, see [Canonical JSON and Tree Equality](23-canonical-json-and-tree-equality).