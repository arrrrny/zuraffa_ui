# v8 AST wire contract (ZUI-001)

The authoritative wire contract of the v8 UI AST lives in
`packages/zuraffa_ast/lib/src/ast/` (pure Dart, #194; `zuraffa_ui` re-exports it
and keeps the Flutter-bound theme tokens in its own `lib/src/ast/`):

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
  is itself a sealed union of ten typed variants, so a layout node's tag is
  its variant's: `zfa_column_node`, `zfa_row_node`, `zfa_stack_node`,
  `zfa_grid_node`, `zfa_card_node`, `zfa_scroll_node`, `zfa_wrap_node`,
  `zfa_tabs_node`, `zfa_accordion_node`, `zfa_responsive_scaffold_node`. The
  display branch is the same shape with twelve variants: `zfa_text_node`,
  `zfa_badge_node`, `zfa_image_node`, `zfa_price_tag_node`, `zfa_icon_node`,
  `zfa_progress_node`, `zfa_divider_node`, `zfa_spacer_node`,
  `zfa_avatar_node`, `zfa_alert_node`, `zfa_metric_node`,
  `zfa_rating_node`. The remaining branches are `interactive_ui_node`,
  `collection_ui_node`, `slot_ui_node`, `async_boundary_ui_node`.
- Common fields on every node: `contractId` (required), `visibleWhen`
  (optional), `style` (optional `UiStyle`).
- Branch fields: `children` (layout), `bind` (display), `enabled` +
  `enabledWhen` (interactive), `items` (collection), `slotName` +
  `slotParams` (slot), `bind` + `loadingNode` + `errorNode` + `contentNode` +
  `retryIntent` (async boundary).
- Layout props (ZUI-009): every layout variant carries `children`, `gap`,
  `flex` and `padding`; the arrangement variants add their own knobs:
  `mainAxisAlignment` / `crossAxisAlignment` (column, row), `alignment` / `fit`
  (stack), `crossAxisCount` / `mainAxisSpacing` / `crossAxisSpacing` /
  `childAspectRatio` (grid), `axis` (scroll), `elevation` + `onTapIntent`
  (card), `alignment` / `crossAxisAlignment` / `spacing` / `runSpacing` (wrap),
  `labels` / `initialIndex` (tabs), `labels` / `allowMultiple` / `initialOpen`
  (accordion), and the `appBar` / `body` / `bottomBar` / `drawer` / `rail` slots
  (responsive scaffold). A card with `onTapIntent` is a whole-surface tap
  target dispatched through the action dispatcher.
- Display props (ZUI-010): every display variant carries the reactive `bind`
  URI, and each variant owns only the props its renderer reads:
  `zfa_text_node` (`text`, `template`, `maxLines`, `overflow`, `textAlign`),
  `zfa_badge_node` (`text`, `variant`),
  `zfa_image_node` (`src`, `alt`, `fit`, `width`, `height`, `size`),
  `zfa_price_tag_node` (`price`, `compareAtPrice`, `compareAtBind`,
  `currency`), `zfa_icon_node` (`icon`, `text`, `variant`, `size`, `alt`),
  `zfa_progress_node` (`value`, `indeterminate`, `alt`),
  `zfa_divider_node` (`orientation`, `thickness`),
  `zfa_spacer_node` (`size`), `zfa_avatar_node` (`src`, `fallback`, `size`),
  `zfa_alert_node` (`title`, `text`, `variant`, `icon`),
  `zfa_metric_node` (`label`, `value`, `delta`, `trend`) and
  `zfa_rating_node` (`score`, `maxScore`, `count`). The `template`'s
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
(theme-token names), `radius`, `typography` and `spacing` (semantic token
names), per-breakpoint `breakpoints` overrides, and the additive layout fields
`flex`, `width`, `height`, `maxWidth`, `margin` (a spacing token name or a
length) and `alignment`. `ZfaStyledNode` applies the layout fields uniformly:
`flex` also reaches display leaves through `layoutChildren` (a text or
progress node flexes inside a row without a wrapper column), and a token
margin resolves through the same `ZfaThemeTokens` as spacing.

## Screen document envelope

`UiScreenDocument` is an entity whose principal key is `screenId`:

```json
{
  "screenId": "home",
  "title": "Home",
  "schemaVersion": 8,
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
version bump: the branch tags moved from the single `layout_ui_node` to the
concrete variant tags above — ten layout, twelve display and four remaining,
26 tags in all — before any v8 payload shipped.

Since ZUI-020 the document schema is versioned and negotiated
(`UiScreenSchemaVersion`, `docs/migration-v8.md`): `schemaVersion` is the
document protocol version, writers emit `8`, and the boundary parser reads
`1..8`, refusing a newer document. A breaking wire change bumps the current
version; the v7 → v8 AST migration is `bin/migrate_ui_v8.dart`.

## v7 → v8 inventory

`lib/uinode.dart` (spec 1100) was the v7 serializer, retired in ZUI-33-02
(#154). Its vocabulary was `ShadNode` with a `widgetType` discriminator. The
v8 foundation AST has six structural branches, so the inventory below maps
each v7 node to the branch that owns its shape, or to a migration diagnostic.
The table is kept as the historical bridge for v7 documents processed by
`bin/migrate_ui_v8.dart`.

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
  the retired v7 registry was the authority for existing v7 documents, and
  the remaining `ActionId` vocabulary is a migration item. No consumer
  contract is dropped silently.
- **Theme tokens.** v7 style strings map to `UiStyle` token fields; the token
  vocabulary itself is the v7 renderer's and is unchanged.

## Retirement of `lib/uinode.dart`

- **Retired.** ZUI-33-02 (#154) deleted `lib/uinode.dart`, `lib/src/uinode/**`
  and the v7 test corpus. The v8 AST and its renderer are the only dynamic-UI
  path in this package.
- **Not reinterpreted.** A v7 document (`widgetType`) is never silently
  accepted as v8 (`nodeType`) or the reverse: the discriminators differ and
  each decoder rejects the other's envelope. Old v7 documents are migrated
  with `bin/migrate_ui_v8.dart` (see `docs/migration-v8.md`).
- **Migration provenance.** The v7 → v8 inventory above records what each v7
  node mapped to, so a migration decision stays auditable after the v7 code
  is gone.

## The public document API (`package:zuraffa_ui/ast.dart`)

The AST is reachable without a `src/` import: `lib/ast.dart` exports the
document/node/patch wire API (and `zfa.dart` re-exports it). The pure-Dart half
of it lives in its own package, `packages/zuraffa_ast` (#194), importable as
`package:zuraffa_ast/zuraffa_ast.dart`: a headless consumer with no Flutter SDK
in its dependency graph gets the whole v8 AST. `package:zuraffa_ui/ast.dart` is
kept Flutter-free for the same reason (#199) — the Flutter-bound theme tokens
(`ZfaThemeTokens`, `ZfaResolvedStyle`, `UiColorToken`, …) stay in `zuraffa_ui`
and are exported by `zfa.dart`/`dynamic_ui.dart`, never by `ast.dart`. The
barrel also carries the generic helpers a
scraper-family package needs when it projects a document, with the ownership
split the v8 direction asks for (#167):

| Primitive | Owner | Notes |
|-----------|-------|-------|
| `ZfaBindingUri` | this package | the binding grammar (`store:`, `store-query:`, `ui:`, `domain:`, `local:`) and its strict parser; the same package exports `uiScreenJsonSchema()` with the token and icon catalogs |
| `ContractId` | this package | dotted identity + encoded-segment builder; the AST keeps `contractId` as a wire `String` |
| `IntentTemplate`, `UiActionTemplate` | this package | the typed `{intent, …args}` wire map and the `${…}`-interpolating form |
| `LocalizationKey`, `LocalizationCatalog` | this package | the key and the `{name}` resolver; the actual strings are app content |
| `ProjectionGuard`, `ProjectionViolation` | this package | sanitize-and-audit; the attribute allowlist is passed in |
| `WireViolation`, `WireResult` | this package | the public violation/result vocabulary (the generated codecs report zorphy's `FieldViolation` at the boundary) |
| `UiScreenPatchFrame` | this package | contract-addressed leaf patch: decode, validate, apply |
| `UiScreenLivePatchFrame` | this package | a generated `UiScreenDocumentPatch` plus the live-protocol revision |

Two patch shapes exist on purpose. `UiScreenLivePatchFrame` wraps the
generated Zorphy patch (field-path addressed) for the live renderer;
`UiScreenPatchFrame` is decoded from a wire payload whose ops address a leaf
by `contractId` + field, and it re-decodes the document through the strict
node codec before returning it, so an op can only land on a field the node
vocabulary declares.

## Generator provenance

- zorphy / zorphy_annotation `^3.11.8`, `zuraffa_core` `^8.0.0-dev.72`,
  Dart SDK `>=3.11.0 <4.0.0`.
  The committed generated code is regenerated with `dart run build_runner
  build` after every zorphy bump, never hand-edited.
- Declarations were produced with `dart run zorphy:zorphy_cli create` where the
  CLI can express them; two declarative adjustments are documented in place:
  `discriminator: 'nodeType'` (the CLI has no discriminator flag) and
  `initialLocalParams` (the CLI splits `--field` values on commas, so a generic
  `Map<String, Object?>` cannot pass through it).
- The v2→v3 codemod defect met during this migration is reported as
  [arrrrny/zorphy#961](https://github.com/arrrrny/zorphy/issues/961).
- Where domain projections built on this AST live:
  [listing-projection-ownership.md](listing-projection-ownership.md) (issue #168).
