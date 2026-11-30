The `zuraffa_ui` package deliberately exposes **three public import surfaces** rather than one. Each surface answers a different question: *what may a skin author name?*, *what does the raw engine actually contain?*, and *how does generative UI cross the wire?* The three files `lib/zuraffa_ui.dart`, `lib/zfa.dart`, and `lib/uinode.dart` are thin barrels over a shared `src/` tree, and the boundaries between them are not conventions — they are enforced by compile-time and file-scanning tests. Understanding which surface to import is the single most important decision a consumer makes, because it determines whether raw `Shad*` engine names are even reachable.

Sources: [zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L20), [zfa.dart](lib/zfa.dart#L1-L17), [uinode.dart](lib/uinode.dart#L1-L19)

## The Three Surfaces at a Glance

The package lineage matters here: `zuraffa_ui` is a fork of upstream `shadcn_ui`, and the fork keeps the engine's `Shad*` spelling intact so upstream merges stay mechanical. The three barrels are layered so that the certified vocabulary sits *on top of* the engine, and the generative-UI substrate sits *beside* both. The diagram below shows the dependency direction — arrows point from an importer toward the surface it consumes, and the dashed edges show the internal re-exports that stitch the surfaces together.

```mermaid
graph TD
    Skin["Skin author<br/>import: zuraffa_ui.dart"]
    Engine["Engine consumer<br/>import: zfa.dart"]
    Gen["Generative-UI host<br/>import: uinode.dart"]

    SkinBarrel["Skin Barrel<br/>lib/zuraffa_ui.dart<br/>certified Zfa* only"]
    EngineBarrel["Engine Barrel<br/>lib/zfa.dart<br/>Shad* + Zfa* aliases"]
    UINodeBarrel["UINode Surface<br/>lib/uinode.dart<br/>nodes · tree · actions · renderer"]

    Skin --> SkinBarrel
    Engine --> EngineBarrel
    Gen --> UINodeBarrel

    EngineBarrel -. "export zuraffa_ui.dart" .-> SkinBarrel
    EngineBarrel -. "export uinode.dart" .-> UINodeBarrel
    SkinBarrel -. "src/identified/*" .-> Identified["Certified layer"]
    EngineBarrel -. "src/components · theme · utils" .-> RawEngine["Raw Shad* engine"]
    UINodeBarrel -. "src/uinode/*" .-> Substrate["Generative-UI substrate"]
```

The critical asymmetry is that the **engine barrel re-exports the other two**, but never the reverse. A single `import 'package:zuraffa_ui/zfa.dart'` therefore reaches the engine, the certified vocabulary, *and* the UINode layer at once, while the skin barrel stays deliberately narrow. This one-directional layering is what lets a skin be typed purely in `Zfa` names without the raw engine ever leaking into scope.

Sources: [zfa.dart](lib/zfa.dart#L194-L199), [zuraffa_ui.dart](lib/zuraffa_ui.dart#L11-L19)

## The Skin Barrel: `package:zuraffa_ui/zuraffa_ui.dart`

The skin barrel is the **certified vocabulary** and nothing else. Its own doc comment states the rule plainly: only identified `Zfa*` names are exported, and raw `Shad*` engine names are internal — reachable only through the engine library. It exports exactly nine things: the app shell, six certified components (button, card, dialog, input, sheet, toaster), the contract kit, and the theme aliases.

| Export | Role |
| --- | --- |
| `src/identified/app/zuraffa_app.dart` | `ZuraffaApp` — the certified app shell |
| `src/identified/components/zfa_button.dart` | `ZfaButton` |
| `src/identified/components/zfa_card.dart` | `ZfaCard` |
| `src/identified/components/zfa_dialog.dart` | `ZfaDialog` |
| `src/identified/components/zfa_input.dart` | `ZfaInput` |
| `src/identified/components/zfa_sheet.dart` | `ZfaSheet` |
| `src/identified/components/zfa_toaster.dart` | `ZfaToaster` |
| `src/identified/contract/skin_contract_kit.dart` | The audit bus, route observer and contract protocol |
| `src/identified/theme/zfa_theme.dart` | `ZfaTheme` / `ZfaThemeData` aliases and `ThemeMode` |

Every export path begins with `src/identified/`, and this is not incidental — a test asserts that *every* export in the barrel starts with that prefix, and a second test asserts the barrel never contains `export 'src/app.dart'`, `export 'src/components/`, `export 'src/theme/'`, or `export 'zfa.dart'`. The barrel is structurally incapable of leaking the engine. A third test compiles a 16-name vocabulary list (`ZuraffaApp`, `ZfaButton`, `ZfaButtonVariant`, `ZfaTheme`, `ZfaAuditBus`, `SkinContractKit`, and so on) directly from the barrel, so if any certified name goes missing the test file itself fails to compile.

Sources: [zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L20), [barrel_surface_test.dart](test/identified/barrel_surface_test.dart#L101-L161)

### The Contract Kit and the Alias Seam

Two exports in the skin barrel deserve special attention because they carry the *protocol* rather than a widget. The `SkinContractKit` bundles one `ZfaAuditBus` (a `ChangeNotifier` collecting `ZfaContractViolation` records) with one `ZuraffaRouteObserver` that reports a `route.unidentified` violation whenever a route is pushed without a name. The `ZfaContract` mixin gives every certified component a `contractId` (e.g. `zfa.button`) and a `contractEnabled` flag, so a runtime auditor can ask any widget in the tree which contract element it is without grepping source. The kit even freezes the closed set of certified ids: `zfa.app`, `zfa.button`, `zfa.input`, `zfa.card`, `zfa.sheet`, `zfa.dialog`, `zfa.toaster`.

The theme file is the **alias seam** — the one place where a raw engine name is legitimately allowed to stand in a type position. `ZfaTheme` is a `typedef` of `ShadTheme` and `ZfaThemeData` a `typedef` of `ShadThemeData`, zero-cost renames that upstream cannot break. The barrel-surface test explicitly exempts this single file (`aliasSeam = 'src/identified/theme/zfa_theme.dart'`) from its "no raw `Shad*` in a type position" scan, while still forbidding raw engine names everywhere else in the certified layer.

Sources: [skin_contract_kit.dart](lib/src/identified/contract/skin_contract_kit.dart#L17-L26), [skin_contract_kit.dart](lib/src/identified/contract/skin_contract_kit.dart#L120-L142), [zfa_theme.dart](lib/src/identified/theme/zfa_theme.dart#L12-L22), [barrel_surface_test.dart](test/identified/barrel_surface_test.dart#L191-L238)

## The Engine Barrel: `package:zuraffa_ui/zfa.dart`

The engine barrel is the **full raw surface** — the fork's complete `shadcn_ui` engine under its upstream `Shad*` spelling, plus every external dependency the engine builds on. It is by far the largest barrel, exporting the app, roughly fifty component files, the full form-field set, the localization delegates and generated strings, all color schemes, all component themes, and the utility extensions. It also re-exports a curated set of third-party packages (`boxy`, `flutter_svg`, `intl`, `lucide_icons_flutter`, `two_dimensional_scrollables`, `universal_image`) so a consumer never needs a direct dependency on them.

The barrel's distinctive feature is that it does not stop at raw names. It appends the generated **Zfa brand map** (`src/identified/mapping/zfa_engine_aliases.dart`) — one `Zfa*` alias per public `Shad*` engine name — and then re-exports both other barrels at the tail. This produces the layering described earlier: `zfa.dart` is a superset. A consumer who wants the certified vocabulary *without* the raw engine names is told, in the file's own doc comment, to import `zuraffa_ui.dart` instead.

```mermaid
graph LR
    subgraph "lib/zfa.dart export order"
    A["External packages<br/>boxy · svg · intl · lucide"] --> B["src/app + components + theme + utils"]
    B --> C["zfa_engine_aliases.dart<br/>generated Zfa* brand map"]
    C --> D["export uinode.dart"]
    D --> E["export zuraffa_ui.dart"]
    end
```

The brand map itself is a generated file (`GENERATED FILE — do not edit by hand`, regenerated by `scripts/generate_zfa_aliases.dart`). Its aliasing rule is mechanical: an alias is the engine name with its first `Shad` replaced by `Zfa`, so `ShadShadows` becomes `ZfaShadows`, while prefixed shapes keep their prefix — `showShadDialog` becomes `showZfaDialog`. Eight names are deliberately *not* re-aliased because they are already identified elsewhere (`ShadButton`, `ShadCard`, `ShadDialog`, `ShadInput`, `ShadSheet`, `ShadToaster`, `ShadTheme`, `ShadThemeData`), and extension declarations cannot be aliased in Dart at all, so they are reached by dot notation rather than by name.

Sources: [zfa.dart](lib/zfa.dart#L19-L199), [zfa_engine_aliases.dart](lib/src/identified/mapping/zfa_engine_aliases.dart#L1-L34)

## The UINode Surface: `package:zuraffa_ui/uinode.dart`

The UINode surface is the **generative-UI substrate** — the `json → node tree → widget tree` and back pipeline. It is intentionally the smallest of the three barrels, a single re-export of `src/uinode/uinode.dart`, which in turn exports the layer's public names exactly once: the action handler, the node vocabulary (hiding the `$$ShadNode` codegen-only abstract), the props, the renderer scope and renderer, the canonical-JSON tooling, the parser, the tree envelope, and the typed error types.

The doc comment is explicit that this surface is a **cross-repo wire contract**: node names, JSON shapes, and action IDs are shared with `zuraffa` and `zuraffa_agent`, so any change here is a breaking change. The internal structure reflects that contract discipline. The node vocabulary lives in one library by necessity — zorphy generates the union base as a Dart `sealed` class, which can only be implemented inside its declaring library, so all node classes share a single file with one generated part to preserve exhaustive-switch checking. Nodes are pure data; serialization is owned by `ShadNodeParser` and `canonicalJson`, and the wire discriminator (`widgetType`) is derived from the type rather than stored.

The surface test pins the vocabulary to exactly 27 node kinds plus value kinds — components like `button`, `card`, `select`, `dialog`, `toast` and structural primitives like `row`, `column`, `stack`, `padding`, `expanded`, `listView`, `image`, `icon`. It also compile-checks that the contract names (`ShadNodeParser`, `UiActionRegistry`, `UiTreeTooLarge`, `UiVersionError`, `UiParseError`, `UiNodeEvent`) resolve from the barrel. Actions on this surface are semantic IDs only — a node's `action` carries a name and args but never behavior; the host registers handlers on a `UiActionRegistry`, and dispatch failures surface through typed callbacks rather than exceptions.

Sources: [uinode.dart](lib/uinode.dart#L1-L19), [uinode.dart](lib/src/uinode/uinode.dart#L1-L15), [nodes.dart](lib/src/uinode/nodes/nodes.dart#L1-L34), [uinode_surface_test.dart](test/uinode/uinode_surface_test.dart#L1-L41), [ui_action_handler.dart](lib/src/uinode/actions/ui_action_handler.dart#L1-L45)

## Choosing a Surface

The decision reduces to a single question: *should raw engine names be reachable in this file?*

| Surface | Import | Exposes | Raw `Shad*` names? | Use when |
| --- | --- | --- | --- | --- |
| **Skin barrel** | `package:zuraffa_ui/zuraffa_ui.dart` | Certified `Zfa*` vocabulary + contract kit | No — structurally impossible | Building a skin on the certified shell |
| **Engine barrel** | `package:zuraffa_ui/zfa.dart` | Everything: engine + aliases + both other barrels | Yes | Reaching an engine component not yet certified |
| **UINode surface** | `package:zuraffa_ui/uinode.dart` | Node union, parser, renderer, actions, errors | No | Rendering or producing generative-UI trees |

Because the engine barrel re-exports the other two, importing `zfa.dart` is always safe but broad; importing `zuraffa_ui.dart` is the disciplined default for skins; importing `uinode.dart` is the narrow choice for generative-UI hosts and their cross-repo consumers. The [Package Architecture and the Fork Lineage Model](11-package-architecture-and-the-fork-lineage-model) explains *why* the fork keeps the `Shad*` spelling that makes this three-way split necessary, and the [UINode Pipeline: From Wire JSON to Widget Tree](19-uinode-pipeline-from-wire-json-to-widget-tree) walks the substrate end to end.

Sources: [zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L9), [zfa.dart](lib/zfa.dart#L194-L199), [barrel_surface_test.dart](test/identified/barrel_surface_test.dart#L46-L62)

## Enforcing the Boundaries

The three surfaces would erode into one without the acceptance tests in `barrel_surface_test.dart`, which read the repository *as files* and gate every boundary. The **package-identity** group asserts the raw engine lives at `lib/zfa.dart` and that the upstream `lib/shadcn_ui.dart` path is gone. The **barrel-surface** group enforces the `src/identified/` prefix rule and the "no raw engine re-export" rule described above. The **import-hygiene** group scans `lib`, `test`, `example`, `playground`, and `cli` for any residual `package:shadcn_ui/` import — building the search needle from fragments so the test file never contains the literal it scans for — and fails if a single offender remains. Together these tests make the three-library split a structural guarantee rather than a style preference, which is what allows the fork to keep merging upstream mechanically while still presenting a clean, certified public API.

Sources: [barrel_surface_test.dart](test/identified/barrel_surface_test.dart#L19-L99), [barrel_surface_test.dart](test/identified/barrel_surface_test.dart#L163-L189)

## Where to Go Next

To understand the forces that produced this split, read [Package Architecture and the Fork Lineage Model](11-package-architecture-and-the-fork-lineage-model) and [The Identified Layer: Certified Components and the Contract Protocol](12-the-identified-layer-certified-components-and-the-contract-protocol). For the mechanics of the generated aliases that populate the engine barrel, see [The Zfa Brand Map and Alias Code Generation](13-the-zfa-brand-map-and-alias-code-generation). For the generative-UI substrate behind the third surface, continue to [UINode Pipeline: From Wire JSON to Widget Tree](19-uinode-pipeline-from-wire-json-to-widget-tree) and [Node Vocabulary and Code-Generated Union Types](20-node-vocabulary-and-code-generated-union-types).