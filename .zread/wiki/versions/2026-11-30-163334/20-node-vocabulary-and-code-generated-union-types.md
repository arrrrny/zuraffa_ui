The UINode substrate exposes exactly one closed set of node kinds — **34 classes under a single `sealed` base** — and derives every wire name, equality relation and exhaustive switch from that declaration rather than storing it. This page documents how the vocabulary is authored, what the Zorphy generator emits on top of it, where the wire discriminator actually lives, and which four parallel tables must stay in lockstep when the vocabulary changes. It assumes familiarity with the pipeline described in [UINode Pipeline: From Wire JSON to Widget Tree](19-uinode-pipeline-from-wire-json-to-widget-tree); parsing behavior and error taxonomy belong to [Parsing, Validation and Typed Error Reporting](21-parsing-validation-and-typed-error-reporting).

## The Three-Layer Vocabulary Stack

The vocabulary is not a hand-written class hierarchy. It is a **codegen seam**: a minimal abstract declaration in a single library, a generator that emits the concrete union, and hand-written extensions layered back onto the generated types. The declaration is deliberately thin — each node is nothing but a set of getters, and the base contributes exactly one member, `id`, described as the host-stable identity for action targets and controller binding.

```mermaid
graph TD
    A["nodes.dart (hand-written)<br/>@Zorphy(explicitSubTypes: 34 entries)<br/>abstract class $$ShadNode { String? get id }"]
    B["zorphy builder<br/>zorphy ^2.5.1 (dev_dependency)"]
    C["nodes.zorphy.dart (generated, 9821 lines)<br/>sealed class ShadNode<br/>34 concrete classes + Patch/Fields/enums"]
    D["nodes.dart extensions (hand-written)<br/>extension ShadNodeX on ShadNode<br/>String get widgetType"]
    E["Consumers: parser, canonical_json, ShadNodeMapper"]

    A --> B --> C
    C --> D
    C --> E
    D --> E
```

The generator is a **dev dependency only**; consumers of the published package receive the generated part file, never the builder. Note the asymmetry recorded in the build configuration: `build.yaml` registers the theme-extension and slang builders but not the Zorphy builder, and the file's own header explains that `zfa build` refuses it for that reason — this repository is not a Zorphy code-generation project in the CLI's sense, it merely consumes one generator.
Sources: [nodes.dart](lib/src/uinode/nodes/nodes.dart#L1-L23), [build.yaml](build.yaml#L1-L13), [pubspec.yaml](pubspec.yaml#L39-L50)

The barrel export makes the layering visible to callers by **hiding the authored abstract and re-exporting the generated sealed type under the same public name**: `export 'nodes/nodes.dart' hide $$ShadNode;`. Downstream code therefore sees `ShadNode` as sealed and exhaustive, and never encounters the `$$`-prefixed declaration that exists only to be fed to the generator.
Sources: [uinode.dart](lib/src/uinode/uinode.dart#L1-L15)

## Why the Union Lives in One Library

A `sealed` class can only be implemented inside its declaring library, so a node hierarchy split across files by component family cannot compile. The header of `nodes.dart` records this as an explicit workaround for an upstream misfire and states the consequence plainly: all node classes live in this single library with one generated part, and splitting by family is blocked until the upstream report is resolved. This is the structural reason the file is 395 lines of declarations plus a 9,821-line generated part rather than a directory of per-family files.

The second constraint in the same declaration is subtler and version-sensitive. Since Zorphy 2.5.0 a `$$` base is emitted `sealed` **only when the base itself declares its subtypes** via `explicitSubTypes`; the bare `@Zorphy()` that sealed the base under 2.4.x now leaves it `abstract`, which silently breaks the exhaustive switch in the canonical writer. The annotation therefore enumerates all 34 subtypes by their generated `$`-prefixed names, and the comment explains that the declaration is exact precisely because every kind sits in this one library.
Sources: [nodes.dart](lib/src/uinode/nodes/nodes.dart#L1-L9), [nodes.dart](lib/src/uinode/nodes/nodes.dart#L25-L75)

## Anatomy of the Generated Surface

For each declared subtype the generator emits a **complete value type**, not merely fields. `ButtonNode` is representative: a generative constructor with named parameters, `final` fields, `copyWith`, a `copyWithField` that dispatches on a field descriptor, a type-named `copyWithButtonNode`, a `patchWithButtonNode` that applies a patch map entry-by-entry, structural `==` and `hashCode` over every field, and a `toString` that prints all fields.

| Generated artifact | Shape | Purpose |
|---|---|---|
| Concrete class | `class ButtonNode implements ShadNode` | The value type; `implements`, not `extends` |
| `copyWith` | named params, `x ?? this.x` | Immutable update |
| `copyWithField<T>` | `switch (field.name)` | Descriptor-driven update; throws `ArgumentError.value` on unknown names |
| `patchWithX` | patch-map fold | Composable partial update via `Patch`/`Function` values |
| `enum ButtonNode$` | one entry per field | Field identity for patches and queries |
| `class ButtonNodePatch` | `withLabel(...)` builders | Accumulating patch construction |
| `abstract final class ButtonNodeFields` | `static const label = Field<...>('label', _$label)` | Query construction |
| `extension ButtonNodePropertyHelpers` | `hasLabel`, `noLabel`, `labelRequired` | Null/shape convenience; `labelRequired` throws `StateError` |
| `extension ButtonNodeCompareE` | `compareToButtonNode(other)` → diff map | Structural diffing |

At the union level the generator adds four extensions: `ShadNodePolymorphicE` with an `isXNode`/`asXNode` pair per subtype, `ShadNodePropertyHelpers` for the inherited `id`, an `abstract final class ShadNodeFields` exposing `id`, and `ShadNodeCompareE`. The `is`/`as` pairs are the escape hatch for callers who need a nullable downcast without a full switch — but note that nothing in `lib/` or `test/` currently uses them; the codebase commits to exhaustive `switch` instead.
Sources: [nodes.zorphy.dart](lib/src/uinode/nodes/nodes.zorphy.dart#L11-L13), [nodes.zorphy.dart](lib/src/uinode/nodes/nodes.zorphy.dart#L15-L47), [nodes.zorphy.dart](lib/src/uinode/nodes/nodes.zorphy.dart#L519-L677), [nodes.zorphy.dart](lib/src/uinode/nodes/nodes.zorphy.dart#L289-L321)

One generated field name is a deliberate escape from a Dart keyword: `FormItemNode` declares `bool? get required_`, and the trailing underscore is stripped at every boundary — the wire key is `required`, the parser reads `'required'` into `required_`, the canonical writer emits `'required': node.required_`, and the renderer forwards `required_: n.required_` into the mapper.
Sources: [nodes.dart](lib/src/uinode/nodes/nodes.dart#L207-L214), [canonical_json.dart](lib/src/uinode/tree/canonical_json.dart#L168), [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L754)

## The Wire Discriminator Is Derived, Not Stored

The single most consequential design decision in the vocabulary is that `widgetType` is **computed from the runtime type by an exhaustive switch**, never stored as a field. The rationale in the source is explicit: a stored discriminator would leak into every constructor and invite mismatches such as `button` nodes labeled `card`. Because `ShadNode` is `sealed`, the switch has no default arm — adding a class without a wire name, or deleting one without updating the switch, is a compile error rather than a runtime surprise.

`UnknownNode` is the sole exception, and the exception is principled: it is the one kind whose discriminator **is** data, namely the unrecognized type exactly as it appeared on the wire, alongside the untouched original object. That makes forward-compatible round-tripping possible without weakening the closed-world guarantee for every known kind.
Sources: [nodes.dart](lib/src/uinode/nodes/nodes.dart#L11-L18), [nodes.dart](lib/src/uinode/nodes/nodes.dart#L351-L394), [nodes.dart](lib/src/uinode/nodes/nodes.dart#L82-L89)

The vocabulary is consequently described by **four parallel tables**, each answering a different question and each keyed by the same wire strings:

| Table | Location | Question it answers | Failure mode if it drifts |
|---|---|---|---|
| `explicitSubTypes` | `nodes.dart` annotation | Which classes form the sealed union? | Base emitted `abstract`; exhaustive switches stop compiling |
| `ShadNodeX.widgetType` | `nodes.dart` extension | What wire name does this class carry? | Compile error (no default arm) |
| `_decoders` / `_allowedKeys` | `shad_node_parser.dart` | Which types parse, and which keys are legal? | Wire type unparseable or keys unvalidated |
| `_keyOrder` | `canonical_json.dart` | In what order are keys emitted? | Canonical form loses byte-stability |
| `supportedWidgetTypes` pin | `uinode_surface_test.dart` | Is the certified v1 set unchanged? | Test failure — vocabulary change is a contract change |

The parser's `_allowedKeys` map doubles as the schema: `_checkKeys` rejects any key that is neither `widgetType` nor in the allowed set for that type, producing an error that names both the offending key and the allowed list. `supportedWidgetTypes` is derived from `_decoders.keys`, so the runtime query and the parse table cannot disagree.
Sources: [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L262-L276), [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L555-L627), [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L134-L136), [canonical_json.dart](lib/src/uinode/tree/canonical_json.dart#L15-L77)

## Data-Only Props and Hand-Written Value Objects

The declaration obeys a hard constraint from the specification: node props must be **data only** — strings, numbers, booleans, enums, token references and nested nodes — with closures, widget instances and raw color values unrepresentable. Reading the 34 declarations confirms the discipline: the richest types appearing in a prop position are `ActionId`, `PaddingSpec`, `List<$$ShadNode>`, and the option/pane value kinds. Style props are plain `String?` token names resolved against the ambient theme at render time.

Two value objects are hand-written rather than generated, and the reasons are contract-level. `ActionId` is a semantic reference of the shape `{"action": name, "args": {...}}`, opaque to this layer and resolved by the host registry; its `hashCode` uses `Object.hashAllUnordered` over entries so structurally equal args hash equally, matching its `mapEquals`-based `==`. `PaddingSpec` exists as a class specifically so the **canonical JSON key order is fixed by contract**: an all-around inset collapses to `{"all":…}`, otherwise all four edges are emitted in the fixed order `bottom, left, right, top` including zeros, on the stated principle that stable keys matter more than a smaller payload.
Sources: [nodes.dart](lib/src/uinode/nodes/nodes.dart#L91-L349), [props.dart](lib/src/uinode/nodes/props.dart#L3-L40), [props.dart](lib/src/uinode/nodes/props.dart#L42-L112), [data-model.md](specs/1100-uinode-system/data-model.md#L65-L72)

## Vocabulary Coverage and the Count Discrepancy

The certified v1 vocabulary is **33 wire types plus the unknown fallback**: 24 component kinds (including the `cardHeader`/`cardFooter`/`selectOption`/`radioOption`/`tab`/`tabPane` value kinds) and 9 structural primitives. The surface test pins that set as an exact `equals` matcher and states the policy — additions and removals are contract changes and must land there. The coverage audit's section heading, however, reads "27 node kinds (24 component + 9 structural)", a count that does not add up; treat the test as authoritative and the heading as stale.

| Group | Count | Members |
|---|---|---|
| Component kinds | 24 | `button`, `badge`, `text`, `card`, `cardHeader`, `cardFooter`, `input`, `select`, `selectOption`, `checkbox`, `switch`, `radioGroup`, `radioOption`, `formItem`, `tabs`, `tab`, `tabPane`, `progress`, `separator`, `tooltip`, `sheet`, `dialog`, `popover`, `toast` |
| Structural primitives | 9 | `row`, `column`, `stack`, `padding`, `expanded`, `sizedBox`, `listView`, `image`, `icon` |
| Forward-compat | 1 | `unknown` (`UnknownNode`, discriminator as data) |
| **Total classes in the sealed union** | **34** | the 33 above + `UnknownNode` |

Sources: [uinode_surface_test.dart](test/uinode/uinode_surface_test.dart#L1-L27), [coverage-audit.md](specs/1100-uinode-system/coverage-audit.md#L1-L33)

## Exhaustiveness as the Change Gate

Adding a node kind is a **five-point edit** enforced partly by the compiler and partly by tests. The compiler catches the union declaration and the `widgetType` switch; the test suite catches the parse table, the canonical key order and the certified-set pin.

```mermaid
graph LR
    A["1. Declare $XNode<br/>in nodes.dart"] --> B["2. Add $XNode to<br/>explicitSubTypes"]
    B --> C["3. Add case to<br/>ShadNodeX.widgetType<br/>(compile error until done)"]
    C --> D["4. Add _decoders entry<br/>+ _allowedKeys entry"]
    D --> E["5. Add _keyOrder entry<br/>+ canonical _nodeMap arm<br/>+ ShadNodeMapper arm"]
    E --> F["6. Extend surface pin<br/>+ seeded generator"]
    F --> G["build_runner regenerates<br/>nodes.zorphy.dart"]
```

The union contract is tested directly: `union_test.dart` builds one instance of every kind and asserts both `node.widgetType` and a **local exhaustive switch** over `ShadNode` agree on the wire name, which means a missing generator case or a renamed wire string fails in two independent places. `round_trip_test.dart` then closes the loop with a seeded generator (`Random(1100)`) that produces three prop variations per kind and asserts `parse(canonical(t))` is byte-identical, plus an explicit assertion that the generator covers every entry of `supportedWidgetTypes`. `UnknownNode`'s raw payload is round-tripped separately, verifying both the preserved discriminator and a preserved interior key.
Sources: [union_test.dart](test/uinode/nodes/union_test.dart#L10-L47), [union_test.dart](test/uinode/nodes/union_test.dart#L49-L114), [round_trip_test.dart](test/uinode/nodes/round_trip_test.dart#L1-L38), [gen.dart](test/uinode/helpers/gen.dart#L1-L18)

## Where to Go Next

The vocabulary is the substrate; the surrounding pages cover what happens on either side of it. [UINode Pipeline: From Wire JSON to Widget Tree](19-uinode-pipeline-from-wire-json-to-widget-tree) traces how a decoded map becomes a `ShadNodeTree` and then a widget tree. [Parsing, Validation and Typed Error Reporting](21-parsing-validation-and-typed-error-reporting) details the single-walk validator, the cap enforcement and the `UiParseException` hierarchy that the `_allowedKeys` table feeds. [Canonical JSON and Tree Equality](23-canonical-json-and-tree-equality) explains why `_keyOrder` exists and how byte-equality becomes the diffing currency, while [Action Registry and Renderer-Scoped State](22-action-registry-and-renderer-scoped-state) covers the `ActionId` resolution path that this page leaves opaque. For the contract protocol that certified components must satisfy before they earn a node kind, see [The Identified Layer: Certified Components and the Contract Protocol](12-the-identified-layer-certified-components-and-the-contract-protocol).