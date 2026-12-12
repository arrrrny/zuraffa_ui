# v8 schema contract and the v7 → v8 migration (ZUI-020)

This document is the compatibility contract for `UiScreenDocument`. It covers
three things that used to be prose only:

1. the **document schema version** and how it is negotiated;
2. the **exported JSON Schema** (`schema/ui_screen_document.schema.json`);
3. the **v7 → v8 migration** (`bin/migrate_ui_v8.dart`).

## 1. Three versions, three meanings

Do not conflate them:

| Version | Where | Owner |
|---------|-------|-------|
| `UiScreenDocument.schemaVersion` | the document payload | `UiScreenSchemaVersion` (this repo) |
| `UiScreenPatchFrame.protocolVersion` | a live-patch frame | `UiScreenPatchFrame.currentProtocolVersion` |
| `ZorphyEntityDescriptor.schemaVersion` | the generated codec envelope | zorphy |

Only the first is negotiated here.

### The document version policy

`UiScreenSchemaVersion` (`lib/src/migration/ui_schema_version.dart`):

- `current = 8` — the version every **writer** stamps. The migration tool emits
  it; a hand-built document should too.
- `minimum = 1` — the oldest version the runtime still **reads**. Documents
  stamped with an older version are read through the same additive node
  vocabulary, mirroring the v7 `ShadNodeParser` policy.
- `legacyV7 = 1` — the version v7 `ShadNodeTree` documents carried, named so
  the migration can say where it came from.

`UiScreenBoundaryParser` enforces the range on both paths:

- raw wire (`parse`): the version is checked **before any node is
  constructed**;
- typed documents and live patch frames (`validate`): the version is checked
  on the document a patch produced, without a wire round-trip.

A bad version is a structured `FieldViolation` at `/schemaVersion`, never a
cast or a thrown `TypeError`:

| Code | Meaning |
|------|---------|
| `missing_schema_version` | absent (`negotiate` only; `fromWire` reports the required field) |
| `invalid_schema_version` | not an integer (a JSON double, a string, a bool) |
| `unsupported_schema_version` | an integer outside `1..8` |

A **newer** document is refused rather than best-effort decoded; an older one
is read. Unknown `nodeType` variants are refused the same way: the zorphy
codec reports a `FieldViolation` at `/nodeType` listing the accepted variants.

## 2. The exported JSON Schema

`schema/ui_screen_document.schema.json` is a JSON Schema draft 2020-12
document exported from the v8 AST. It describes canonical v8 output:

- the envelope: required `screenId`, `title`, `schemaVersion`, `root`,
  `initialLocalParams`, no additional properties;
- `schemaVersion`: an integer in `1..8` (writers emit `8`);
- `$defs/uiNode`: `oneOf` every `nodeType` variant, each pinned by
  `nodeType: {const: …}` with its own required fields and property set;
- `$defs/uiStyle`: the presentation value object;
- `x-resource-limits`: the runtime's caps (`maxDepth` 32, `maxNodes` 500,
  `maxCollectionSize` 200, wire depth 64, raw depth `maxDepth * 2 + 8`).

### Additional-property policy (chosen explicitly)

- **Readers ignore unknown optional fields** by default
  (`ZorphyWireMode.tolerant`): a v9 producer adding an optional field is
  forward-compatible with an v8 reader.
- **Strict readers reject them** (`ZorphyWireMode.strict`) with
  `unknown_field`, and the **exported schema rejects them** too
  (`additionalProperties: false`), because it describes what a producer may
  emit, not what a reader tolerates.
- Unknown **variants** are never ignored: an unknown `nodeType` is a hard
  boundary error in both modes.

The schema is validated against the whole migrated corpus, against a table of
invalid documents, and against the generated AST itself: the node-type
vocabulary and every variant's field set are read back from
`lib/src/ast/ui_node.zorphy.dart` and compared with the schema, so a node or
field added to the AST without a schema update fails CI.

## 3. Migrating v7 documents

### The command

```bash
# dry run (the default): writes nothing, prints every decision
dart run bin/migrate_ui_v8.dart test/uinode/fixtures/

# write the migrated documents next to the sources as <name>.v8.json
dart run bin/migrate_ui_v8.dart --apply test/uinode/fixtures/

# overwrite in place; the original bytes are kept at <file>.v7.bak (rollback)
dart run bin/migrate_ui_v8.dart --apply --in-place path/to/screen.json

# machine-readable report
dart run bin/migrate_ui_v8.dart --json path/to/screen.json

# fail (exit 2) when any document reports manual work
dart run bin/migrate_ui_v8.dart --strict path/to/screen.json
```

| Option | Effect |
|--------|--------|
| `--apply` | write instead of dry-run (default: dry run) |
| `--in-place` | overwrite the source after copying it to `<file>.v7.bak` |
| `--out-dir <dir>` | write `<name>.v8.json` into `<dir>` |
| `--screen-id <id>` / `--title <t>` | override the v8 envelope |
| `--json` | print the structured report |
| `--strict` | exit 2 when a document reports manual work |

Exit codes: `0` ok, `1` at least one document failed, `2` `--strict` and manual
work, `64` bad usage, `66` no documents found.

### What it does

The codemod (`lib/src/migration/ui_v8_codemod.dart`) reads a v7
`ShadNodeTree` wire document and builds a **typed** v8 `UiScreenDocument`:
every node goes through its v8 `fromTrusted` constructor, never through text
substitution. The result is re-validated through `UiScreenBoundaryParser`
before it is returned.

**Idempotence.** A payload whose root already carries a v8 `nodeType` is
decoded, not migrated: `changed` is `false` and the same document comes back.
Running the tool twice is a no-op.

**Contract-id stability.** A v7 node `id` becomes the v8 `contractId`
verbatim. Nodes without an id get a deterministic path-derived id
(`v7.root.children.0`); a duplicate id is disambiguated with a `.2`, `.3`
suffix. The same input always produces the same ids.

### The mapping

The v7 → v8 inventory in `docs/ast-v8-wire-contract.md` is the baseline; the
codemod records every deviation as a diagnostic.

| v7 | v8 |
|----|----|
| `row`, `column`, `stack` | `ZfaRowNode`, `ZfaColumnNode`, `ZfaStackNode` (children, gap, alignment) |
| `padding`, `expanded`, `sizedBox` | a layout wrapper carrying `padding` / `flex`; unsupported size fields are reported |
| `card` | `ZfaCardNode`; title/description become display children |
| `cardHeader`, `cardFooter` | `ZfaColumnNode` folded into the card's children (the `card.header` / `card.footer` slots have no default builder) |
| `progress`, `text`, `badge`, `image`, `icon`, `separator` | `DisplayUiNode` |
| `button`, `input`, `select`, `checkbox`, `switch`, `radioGroup` | `InteractiveUiNode` |
| `formItem` | `ZfaColumnNode` (label, field, helper, error text) |
| `tabs` | `ZfaColumnNode` flattening the pane content |
| `listView` | `CollectionUiNode` (`listView`) |
| `tooltip`, `sheet`, `dialog`, `popover`, `toast` | a column of their content, with the overlay shell reported |
| unknown `widgetType` | a text placeholder plus an `unsupportedNode` diagnostic |

### The structured report

Every diagnostic names:

- `document` — the source file;
- `jsonPointer` — the RFC 6901 pointer of the v7 value;
- `kind` — `droppedField`, `approximatedNode`, `unsupportedNode` or
  `decision`;
- `reason` — what happened;
- `targetApi` — the v8 API to use instead, or `none`.

A `decision` is informational; the other three are **manual work**: a v7
capability the v8 AST does not carry. Typical items: text `style`/`align`
tokens, `SizedBox` width/height, `ListView` spacing/shrinkWrap/reverse, input
`obscure`/`keyboard`/`errorText`, overlay shells, `ActionId` → intent
templates.

`lib/uinode.dart` is **not** removed by this change: the v7 parser and
renderer stay authoritative for existing v7 documents until every consumer
has migrated.

## 4. Evidence

The corpus is the 21 v7 fixtures in `test/uinode/fixtures/`; each one is
parsed by the real v7 parser first. For every fixture,
`test/migration/ui_v7_document_corpus_test.dart` proves: typed migration,
boundary validation, wire round-trip, rendering through the v8 renderer, a
patch apply/invert round-trip, a live-frame version check, idempotence and
well-formed diagnostics.

```bash
flutter test --concurrency=2 \
  test/migration/ui_v7_document_corpus_test.dart \
  test/schema/ui_screen_schema_validation_test.dart
```
