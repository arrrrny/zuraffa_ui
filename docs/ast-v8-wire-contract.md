# v8 AST wire contract (ZUI-001)

The authoritative wire contract of the v8 UI AST lives in `lib/src/ast/`:

| File | Role |
|------|------|
| `ui_style.dart` | `UiStyle` presentation value |
| `ui_node.dart` | polymorphic `UiNode` hierarchy (one library, by zorphy's sealed-union requirement) |
| `ui_screen_document.dart` | `UiScreenDocument` aggregate root |

Every class is a zorphy 3 archetype: the abstract `$Name` declaration is the
source, the `Name` implementation, wire codec (`fromWire`/`toWire`), patch,
lenses, `resolvePath` and descriptor are generated into the sibling
`.zorphy.dart` part by `zfa build`. Zorphy output is standardized on the
`.zorphy.dart` suffix (the v7 tree's `nodes.zorphy.dart` already used it), so a
single `**/*.zorphy.dart` exclude covers every generated part.

## Node envelope

`UiNode` is a sealed union whose wire discriminator is **`nodeType`** (not
zorphy's default `kind`).

```json
{
  "nodeType": "zfa_row_node",
  "contractId": "layout.row",
  "children": [ { "nodeType": "zfa_text_node", "contractId": "display.text", "text": "hello" } ],
  "visibleWhen": "user.signedIn",
  "style": { "background": "card", "radius": 8 }
}
```

- `nodeType` is the snake_case tag of the concrete branch. The layout branch
  is itself a sealed union of seven typed variants, so a layout node's tag is
  its variant's: `zfa_column_node`, `zfa_row_node`, `zfa_stack_node`,
  `zfa_grid_node`, `zfa_card_node`, `zfa_scroll_node`,
  `zfa_responsive_scaffold_node`. The display branch is the same shape with
  six variants: `zfa_text_node`, `zfa_badge_node`, `zfa_image_node`,
  `zfa_price_tag_node`, `zfa_icon_node`, `zfa_progress_node`. The remaining
  branches are `interactive_ui_node`, `collection_ui_node`, `slot_ui_node`,
  `async_boundary_ui_node`.
- Common fields on every node: `contractId` (required), `visibleWhen`
  (optional), `style` (optional `UiStyle`).
- Branch fields: `children` (layout), `bind` (display), `enabled` +
  `enabledWhen` (interactive), `items` (collection), `slotName` +
  `slotParams` (slot), `bind` + `loadingNode` + `errorNode` + `contentNode` +
  `retryIntent` (async boundary).
- Display props (ZUI-010): every display variant carries the reactive `bind`
  URI, and each variant owns only the props its renderer reads:
  `zfa_text_node` (`text`, `template`), `zfa_badge_node` (`text`, `variant`),
  `zfa_image_node` (`src`, `alt`, `fit`, `width`, `height`, `size`),
  `zfa_price_tag_node` (`price`, `compareAtPrice`, `compareAtBind`,
  `currency`), `zfa_icon_node` (`icon`, `text`, `variant`, `size`, `alt`) and
  `zfa_progress_node` (`value`, `indeterminate`, `alt`). The `template`'s
  `${<binding uri>}` segments resolve reactively. All are typed scalars or
  token names — never a widget, closure or raw color, and a variant cannot
  carry a sibling's prop (a progress payload has no `src`).
- Interactive props (ZUI-011): `interactiveType` selects the renderer
  (`button`, `input`, `toggle`, `select`, `slider`; absent keeps the
  foundation placeholder). A value is addressed by a `ui:<jsonPointer>` `bind`
  and edited through the host's `ZfaUiStateBinder` (a typed `ZorphyLens` plus
  the root signal's patch), so a form edits `UiState.editDraft` with no
  reflection. Kind-specific optional props: `label`, `valueType` (input
  coercion), `variant` (button), `placeholder`, `helperText`, `options`
  (select), `min`, `max`, `step` (slider), and the raw intent templates
  `onTapIntent` / `onSubmittedIntent`, dispatched through
  `UiActionDispatcher`. An in-flight intent digest disables its button and
  shows a spinner.
- Decoding is a trust boundary: `UiNode.fromWire` returns a
  `ZorphyBoundaryResult`; an unknown `nodeType` or a mistyped field is a
  structured `BoundaryErr` naming the JSON pointer, never a thrown `TypeError`.
- Slot props (ZUI-013): `slotName` is the registered slot id and
  `slotParams` is an optional `Map<String, Object?>` handed to the slot
  builder verbatim. The allowlist is the only door to native code; an
  unregistered id renders a diagnosed fallback. Typed reads go through the
  `ZfaSlotParams` extension (`stringParam`, `doubleParam`, …) so a mistyped
  wire value is null, never a cast error.
- Async-boundary props (ZUI-013): `bind` is a `domain:` binding URI resolving
  to a zuraffa v8 `AsyncSlice`; `loadingNode`, `errorNode` and `contentNode`
  are optional nested templates for the idle/loading, failed and ready states
  (a failed slice with no `errorNode` renders a diagnosed error card), and
  `retryIntent` is a raw intent template the error affordance dispatches. A
  ready slice with `isRefreshing` shows a top progress indicator above the
  content.
- Encoding is depth-capped (`maxDepth`, default 64) and throws a named
  `StateError` past the cap.

`UiStyle` is a value object with optional `background`, `foreground`, `border`
(theme-token names) and `radius`.

## Screen document envelope

`UiScreenDocument` is an entity whose principal key is `screenId`:

```json
{
  "screenId": "home",
  "title": "Home",
  "schemaVersion": 1,
  "root": { "nodeType": "zfa_column_node", "contractId": "layout.page", "children": [] },
  "initialLocalParams": { "theme": "dark" }
}
```

`UiScreenDocumentPatch` changes fields piecewise (`withScreenId`, `withTitle`,
`withSchemaVersion`, `withRoot`, `withInitialLocalParams`); an unchanged field
keeps the target's value. `UiScreenDocument.resolvePath('/root/children')`
descends into the node AST.

`schemaVersion` is the document's own protocol version, carried in the payload.
It is independent of the zorphy descriptor's `schemaVersion`, which versions
the codec envelope.

The v8 AST is still unreleased, so its tag vocabulary may change without a
version bump: the layout branch's tags moved from the single `layout_ui_node`
to the seven variant tags above before any v8 payload shipped.

Since ZUI-020 the document schema is versioned and negotiated
(`UiScreenSchemaVersion`, `docs/migration-v8.md`): `schemaVersion` is the
document protocol version, writers emit `8`, and the boundary parser reads
`1..8`, refusing a newer document. A breaking wire change bumps the current
version; the v7 → v8 AST migration is `bin/migrate_ui_v8.dart`.

## v7 → v8 inventory

`lib/uinode.dart` (spec 1100) is the existing v7 serializer. Its vocabulary is
`ShadNode` with a `widgetType` discriminator. The v8 foundation AST has six
structural branches, so the inventory maps each v7 node to the branch that
owns its shape, or to a ZUI-020 migration diagnostic.

| v7 `widgetType` | v8 branch | Notes |
|---|---|---|
| `row`, `column`, `stack`, `padding`, `expanded`, `sizedBox`, `card` | `LayoutUiNode` | children-carrying containers |
| `cardHeader`, `cardFooter` | `SlotUiNode` | named slots of the card layout |
| `listView` | `CollectionUiNode` | ordered items |
| `tabs`, `tab` | `CollectionUiNode` | tab strip is a collection |
| `tabPane` | `SlotUiNode` | pane is a named slot of the tabs |
| `text`, `badge`, `progress`, `separator`, `image`, `icon` | `DisplayUiNode` | presentational content |
| `button`, `input`, `select`, `selectOption`, `checkbox`, `switch`, `radioGroup`, `radioOption`, `formItem` | `InteractiveUiNode` | user-actuatable |
| `tooltip`, `sheet`, `dialog`, `popover`, `toast` | `InteractiveUiNode` | overlays triggered by interaction |
| `unknown` (unrecognized wire type) | ZUI-020 diagnostic | v8 has no raw-preserving placeholder |

Field-level outcomes:

- **Actions.** v7 nodes carry `ActionId` resolved by `UiActionRegistry`.
  `InteractiveUiNode` now carries wire intent templates (`onTapIntent`,
  `onSubmittedIntent`) that the v8 `UiActionDispatcher` decodes and submits;
  the v7 registry remains the authority for existing v7 documents, and the
  remaining `ActionId` vocabulary is a ZUI-020 migration item. No consumer
  contract is dropped silently.
- **Theme tokens.** v7 style strings map to `UiStyle` token fields; the token
  vocabulary itself is the v7 renderer's and is unchanged.

## Compatibility status of `lib/uinode.dart`

- **Preserved.** The v7 parser, canonical JSON, renderer and action registry
  are untouched by this change; their 98-test slice stays green. Valid v7
  documents keep their exact canonical bytes.
- **Malformed v7 documents** keep their typed `UiError` diagnostics.
- **Not reinterpreted.** A v7 document (`widgetType`) is never silently
  accepted as v8 (`nodeType`) or the reverse: the discriminators differ and
  each decoder rejects the other's envelope.
- **Not a competing authority.** The v8 AST has no renderer entrypoint yet
  (ZUI-002+ builds it); the v7 path remains the only render path until ZUI-020
  retires it. The v8 contract is authoritative for new AST consumers, the v7
  contract for existing ones, and the inventory above is the bridge.
- **Breaking-change record.** v8 is a new protocol, not a v7 extension: node
  names, discriminator and envelope differ. v7 consumers are unaffected until
  they opt into the v8 entrypoints.
- **Internal until the renderer lands.** `lib/src/ast/` and
  `lib/src/registry/zfa_theme_scope.dart` have no barrel export yet: they are
  reached through `package:zuraffa_ui/src/...` only, on purpose, until
  ZUI-002+ ships the renderer that consumes them. Exporting them is a ZUI-002+
  decision, not an oversight.

## Generator provenance

- zorphy / zorphy_annotation `3.3.3` (pinned exactly), Dart SDK `3.14.0`.
  `3.3.4` changed `ZorphyEntityDescriptor.fromWire`; the committed generated
  code targets `3.3.3`, so both constraints stay exact until it is regenerated.
- Declarations were produced with `dart run zorphy:zorphy_cli create` where the
  CLI can express them; two declarative adjustments are documented in place:
  `discriminator: 'nodeType'` (the CLI has no discriminator flag) and
  `initialLocalParams` (the CLI splits `--field` values on commas, so a generic
  `Map<String, Object?>` cannot pass through it).
- The v2→v3 codemod defect met during this migration is reported as
  [arrrrny/zorphy#961](https://github.com/arrrrny/zorphy/issues/961).
