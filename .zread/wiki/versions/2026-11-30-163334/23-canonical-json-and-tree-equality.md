Every generative-UI system eventually faces the same question: when an agent, a test, and a runtime each hold a "tree," how do you know they hold the *same* tree? The UINode layer answers this by defining a **canonical form** — a single, byte-stable JSON serialization — and then deriving deep equality from it. This page explains how that canonical form is constructed, why key order is fixed by contract, and how the layer's equality operators are wired so that structurally identical trees compare equal even when their wire input differed. The scope is deliberately narrow: parsing and validation live on the [Parsing, Validation and Typed Error Reporting](21-parsing-validation-and-typed-error-reporting) page, and the node vocabulary itself on [Node Vocabulary and Code-Generated Union Types](20-node-vocabulary-and-code-generated-union-types).

Sources: [canonical_json.dart](lib/src/uinode/tree/canonical_json.dart#L1-L13), [uinode.dart](lib/src/uinode/uinode.dart#L1-L15)

## The Problem: Equality Without a Canonical Form
The node classes are code-generated data holders whose `operator ==` compares fields directly. That works for scalars, but it breaks for the two field types that carry structure: `List` and `Map`. A generated `CardNode` compares its `content` list with `content == other.content`, which is Dart's **identity** comparison for lists — two structurally identical but separately-constructed lists are *not* equal. The same holds for any nested node collection. The tree envelope therefore documents an explicit caveat: because generated node equality is identity-based for lists and maps, `ShadNodeTree` does not rely on it. Its `hashCode` is `Object.hash(schemaVersion, root.hashCode)` and is deliberately **not** equality-consistent, so trees must never be used as map keys. Deep comparison is instead routed through the canonical form.

Sources: [nodes.zorphy.dart](lib/src/uinode/nodes/nodes.zorphy.dart#L1387-L1397), [shad_node_tree.dart](lib/src/uinode/tree/shad_node_tree.dart#L5-L33)

## Canonical Form: The Contract
The `canonicalJson` function emits a tree as a JSON string with three guarantees. First, the **envelope** always leads with `schemaVersion` then `root`, in that order. Second, each node begins with `widgetType`, then `id` (only when present), then the kind's remaining props **in the documented schema order** — the order is not the wire order and not the field-declaration order, but a fixed table maintained per widget type. Third, any prop whose value is `null` (absent) is **omitted entirely**, so a sparse node never serializes empty keys. The result is injective: the same tree always produces the same bytes, and different trees produce different bytes. That injectivity is exactly what lets equality be defined as byte-equality of canonical forms.

Sources: [canonical_json.dart](lib/src/uinode/tree/canonical_json.dart#L1-L13), [canonical_json.dart](lib/src/uinode/tree/canonical_json.dart#L77-L93)

The key-order table is the heart of the contract. It is a `Map<String, List<String>>` keyed by `widgetType`, listing each kind's props in emission order — for example `button` emits `label, variant, size, action`, while `card` emits `title, description, content, header, footer`. The serializer builds each node map by walking that order list and copying only the props that are present, which is how "schema order" and "omit absent props" are enforced in a single pass.

Sources: [canonical_json.dart](lib/src/uinode/tree/canonical_json.dart#L15-L75), [canonical_json.dart](lib/src/uinode/tree/canonical_json.dart#L270-L287)

## How a Node Becomes Canonical
Serialization does **not** live on the node entities; it is owned entirely by the tree tooling, keeping the data classes pure. The private `_nodeMap` function performs an exhaustive `switch` over the sealed `ShadNode` union, producing a per-kind map of present props. Nested children recurse through `_nodeMap` (via `map(_nodeMap)` for lists and a small `let` helper for single optional children), so the canonical form is computed depth-first over the whole tree. Action references serialize through `ActionId.toJson()`, and padding specs through their own `toJson`, both of which are hand-written specifically to keep their key order fixed by contract.

Sources: [nodes.dart](lib/src/uinode/nodes/nodes.dart#L11-L18), [canonical_json.dart](lib/src/uinode/tree/canonical_json.dart#L95-L268), [props.dart](lib/src/uinode/nodes/props.dart#L42-L45)

The diagram below shows the two entry points and how they share one recursive core. `canonicalJson` wraps a root node in the versioned envelope; `canonicalNodeJson` emits a single node without the envelope. Both delegate to `_nodeMap`, whose exhaustive switch is what guarantees every current and future node kind is serialized in a defined order.

```mermaid
flowchart TD
    A["canonicalJson(tree)"] -->|"schemaVersion + root"| E["_nodeMap(root)"]
    B["canonicalNodeJson(node)"] --> E
    E -->|"exhaustive switch on ShadNode"| S["per-kind present-prop map"]
    S -->|"recurse via map(_nodeMap) / let"| E
    S -->|"order by _keyOrder[widgetType], drop nulls"| J["jsonEncode -> byte-stable string"]
    J --> EQ["shadNodeEquals: byte-equality of canonical forms"]
```

Sources: [canonical_json.dart](lib/src/uinode/tree/canonical_json.dart#L77-L99), [canonical_json.dart](lib/src/uinode/tree/canonical_json.dart#L294-L296)

## Unknown Nodes and Forward Compatibility
The union is `sealed`, and one of its members is `UnknownNode` — the placeholder for a `widgetType` the runtime does not recognize. Parsing tolerates unknown types and preserves their raw object verbatim so future trees round-trip. In the canonical form, an unknown node emits its preserved keys (minus `widgetType` and `id`, already handled) in their **original wire order**, appended after the standard prefix. This is the one deliberate exception to schema ordering: an unknown node has no schema, so its wire order *is* its canonical order. The `_rawWithoutKnownKeys` helper strips the two structural keys before this append.

Sources: [nodes.dart](lib/src/uinode/nodes/nodes.dart#L77-L89), [canonical_json.dart](lib/src/uinode/tree/canonical_json.dart#L265-L292)

## Tree Equality in Practice
Two functions define equality. `shadNodeEquals(a, b)` short-circuits on `identical` and otherwise compares `canonicalNodeJson(a)` to `canonicalNodeJson(b)` — byte equality of canonical forms, which is well-defined precisely because the form is injective. `shadTreeEquals(a, b)` additionally requires matching `schemaVersion` before delegating to node equality on the roots. `ShadNodeTree.operator ==` simply calls `shadTreeEquals`, so `==` on trees is deep and structural, in contrast to the identity-based list comparison inside the generated node operators.

Sources: [canonical_json.dart](lib/src/uinode/tree/canonical_json.dart#L86-L93), [shad_node_tree.dart](lib/src/uinode/tree/shad_node_tree.dart#L25-L30)

| Concern | Mechanism | Consequence |
| --- | --- | --- |
| Node field equality (scalars) | Generated `operator ==` | Correct for strings/numbers/bools |
| Node field equality (lists/maps) | Generated `==` uses identity | Structurally equal lists compare unequal |
| Tree / deep equality | `shadTreeEquals` via canonical bytes | Structural, order-insensitive on input |
| Tree hashing | `Object.hash(schemaVersion, root.hashCode)` | Not equality-consistent — do not key maps by tree |
| Action args equality | `ActionId` uses `mapEquals` + unordered hash | Order-insensitive, deep |

Sources: [nodes.zorphy.dart](lib/src/uinode/nodes/nodes.zorphy.dart#L1387-L1397), [shad_node_tree.dart](lib/src/uinode/tree/shad_node_tree.dart#L5-L33), [props.dart](lib/src/uinode/nodes/props.dart#L24-L36)

## Why This Matters: The Diffing Currency
The canonical form is described in the source as "the diffing currency between agents and tests." Because the parser accepts **any** key order on input but the serializer always emits the fixed schema order, two payloads that differ only in key ordering parse to trees with identical canonical forms. This is verified by the test suite: serializing the same tree twice yields identical bytes; a button authored with keys in one order canonicalizes to `widgetType, id, …props…`; and the `contracts/uinode-api.md` example round-trips to a byte-exact string. That byte-exactness is what makes golden-file testing and agent-to-agent comparison reliable.

Sources: [canonical_json.dart](lib/src/uinode/tree/canonical_json.dart#L4-L8), [canonical_json_test.dart](test/uinode/canonical_json_test.dart#L9-L76)

```mermaid
flowchart LR
    W1["Wire JSON (key order A)"] --> P["ShadNodeParser.parse"]
    W2["Wire JSON (key order B)"] --> P
    P --> T["ShadNodeTree"]
    T --> C["canonicalJson -> fixed schema order"]
    C --> D["byte-identical output"]
    D --> G["golden test / agent diff"]
```

Sources: [shad_node_parser.dart](lib/src/uinode/tree/shad_node_parser.dart#L142-L176), [canonical_json_test.dart](test/uinode/canonical_json_test.dart#L25-L41)

## Where to Go Next
Canonical JSON and tree equality sit at the base of the UINode substrate, feeding both validation and the render pipeline. To understand how trees are validated before they ever reach the canonical form, read [Parsing, Validation and Typed Error Reporting](21-parsing-validation-and-typed-error-reporting). For the node kinds whose prop order this page depends on, see [Node Vocabulary and Code-Generated Union Types](20-node-vocabulary-and-code-generated-union-types). To see how a validated tree becomes widgets, continue to [UINode Pipeline: From Wire JSON to Widget Tree](19-uinode-pipeline-from-wire-json-to-widget-tree).