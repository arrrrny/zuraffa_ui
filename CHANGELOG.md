## 8.0.0-dev.82 - 2027-01-02

Lockstep 8.0.0-dev.82 release: `zorphy`/`zorphy_annotation ^5.0.1` (`ZorphyDescriptorField`, regenerated `*.zorphy.dart` parts), `zuraffa_core ^8.0.0-dev.82`, `zuraffa_flutter >=8.0.0-dev.82 <9.0.0`, `zuraffa_ast ^8.0.0-dev.82`, `zuraffa_ci ^1.5.16`, `zuraffa_mutation_gate ^0.20.7`, `zuraffa_mutation_test ^2.0.13`, `build_runner ^2.17.2`, Dart `^3.14.0`, Flutter `>=3.50.0`.

## 8.0.0-dev.73 - 2027-01-01

Release 8.0.0-dev.73: zuraffa_core ^8.0.0-dev.73, zorphy/zorphy_annotation ^3.11.9 (3.11.9 contains the #1396/#1424 dart-format fix), and zuraffa_ui / zuraffa_ast / zuraffa_ui_testing bump with the root to 8.0.0-dev.73. zuraffa_flutter stays on its published 8.0.0-dev.72 line (dev.73 not yet published; the existing range already permits it).

## 8.0.0-dev.72 - 2026-12-30

Release 8.0.0-dev.72: core/codegen 8.0.0-dev.72, zorphy 3.11.8, zuraffa_ci 1.5.13, mutation_test 2.0.11, mutation_gate 0.20.2

## 8.0.0-dev.70 - 2026-12-28

8.0.0-dev.70 train line: zuraffa_core ^8.0.0-dev.70, zorphy 3.11.7, zuraffa_ci 1.5.12, mutation_gate 0.20.1, mutation_test 2.0.9; zuraffa_ast and zuraffa_ui_testing bump with the root to 8.0.0-dev.70.

## 8.0.0-dev.68 - 2026-12-27

Carries the #412 fix (xray resolve bound metric text, merged 2026-12-26) and the #438 workspace alignment (zuraffa_core ^8.0.0-dev.68, zorphy ^3.11.6, playground bare catch, MigrationNodes.dart rename). Unblocks zik_zak#1242.

dev.68 release: widen the `zuraffa_flutter` constraint to
`>=8.0.0-dev.66 <9.0.0` so the zuraffa_flutter 8.0.0-dev.68 verification
facade resolves (arrrrny/zuraffa_ui#459, unblocking the zuraffa_flutter
verification harness, which pins `zuraffa_ui ^8.0.0-dev.61` and takes the
facade by path). `zuraffa_core` was already on the dev.68 line;
`zuraffa_ast` stays on its own line. The range keeps the published dev.66
resolvable for the publish while explicitly allowing the dev.68 facade.

## 8.0.0-dev.66 - 2026-12-25

8.0.0-dev.66 train line (core/codegen/zuraffa/flutter dev.66), zorphy 3.11.4, mutation_gate 0.19.0, mutation_test 2.0.7, zuraffa_ci 1.5.8.

## 8.0.0-dev.63 - 2026-12-23

dev.63 release: zorphy 3.11.2, zuraffa_ci 1.5.7, mutation_test 2.0.5, mutation_gate 0.18.7

## 8.0.0-dev.61 - 2026-12-23

dev.61 release: zorphy 3.11.1, zuraffa_ci 1.5.5, mutation_test 2.0.4, mutation_gate 0.18.6

## 8.0.0-dev.60 - 2026-12-22

dev.60 release: zorphy 3.11.0, zuraffa_ci 1.5.4, mutation_test 2.0.3, mutation_gate 0.18.5

## 8.0.0-dev.59 - 2026-12-22

dev.59 release: zorphy 3.11.0, zuraffa_ci 1.5.4, mutation_test 2.0.3, mutation_gate 0.18.5

## 8.0.0-dev.58 - 2026-12-21

- Mono-version fleet alignment to 8.0.0-dev.58; internal dependencies refreshed; xml override 7.1.0.

## 8.0.0-dev.51 - 2026-12-19

- Mono-version fleet alignment to 8.0.0-dev.51: the root package and every workspace member (`packages/zuraffa_ast`, `packages/zuraffa_ui_testing`) ship one version.
- **FIX**: the workspace-root `.pubignore` no longer hides workspace members from their own `dart pub publish` (#211).
- **FIX**: price-tag and button rows shrink at narrow widths (#217).
- **FIX**: the committed `api.txt` golden is refreshed to the dev.47 dependency family.
- **CHORE**: take the upgrades held at 8.0.0-dev.47 (zorphy `^3.9.6`, `zuraffa_mutation_gate ^0.12.0`).
- **CI**: the API job runs `zci api-golden check` (#207).
- **DOCS**: point the AST ownership prose and the v8 migration doc at `zuraffa_ast` (#209).

## 8.0.0-dev.47 - 2026-12-17

8.0.0-dev.47: zorphy 3.9.6 line alignment

## 8.0.0-dev.46 - 2026-12-17

8.0.0-dev.46: carry the closed-upstream fix #2156 so locked consumers can proceed

## 8.0.0-dev.45 - 2026-12-17

Zuraffa 8.0.0-dev.45: zorphy ^3.9.5, zuraffa_core ^8.0.0-dev.45

## 8.0.0-dev.41

- **CHORE**: the remaining pure-Dart v8 libraries move into `packages/zuraffa_ast` (#196): the binding grammar (`ZfaBindingUri`), schema versioning (`UiScreenSchemaVersion`), the trust-boundary validator (`UiScreenBoundaryParser`), the interpolating action template (`UiActionTemplate`), and the JSON-pointer/template-span helpers they share. `zuraffa_ui` keeps re-export shims at the old `lib/src/` paths, so `package:zuraffa_ui/ast.dart` exports the same declarations, while a headless consumer can now use them without pulling the Flutter SDK.
- **CHORE**: the pure-Dart half of the v8 AST moves to `packages/zuraffa_ast`, a workspace member importable as `package:zuraffa_ast/zuraffa_ast.dart` (#194): a consumer with no Flutter SDK in its dependency graph can now `import` the document/node/patch API and run `dart test`. `package:zuraffa_ui/ast.dart` keeps exporting the same declarations (the moved libraries are re-export shims), and the Flutter-bound theme tokens (`ZfaThemeTokens`, `ZfaResolvedStyle`) stay in `zuraffa_ui`. The repo root becomes a pub workspace.
- **BREAKING**: `package:zuraffa_ui/ast.dart` no longer exports the Flutter-bound theme-token library (#199): `UiColorToken`, `UiSpacing`, `UiTypographyToken`, `ZfaThemeTokens`, `ZfaResolvedStyle` and their resolution extensions stay reachable through `zfa.dart`/`dynamic_ui.dart`. A pure-Dart consumer of the AST entrypoint now compiles without the Flutter SDK; a consumer that imported only `ast.dart` for those symbols must import `zfa.dart` or `dynamic_ui.dart` instead.
- Mono-version fleet alignment to 8.0.0-dev.41 (root package and `packages/zuraffa_ui_testing`).
- **FEAT**: Inspector xray (#181): `ZfaXrayTreeSnapshot.capture` deterministically serializes the rendered `UiNode` tree (contract id, node type, semantics label, text/value, visibility, enabled state, slot name + canonical params, locale, text direction) and `ZfaXrayDiff.between` computes the structural `added`/`removed`/`changed` diff keyed by contract id; `ZfaXraySeam` is the registration seam the generated `zfa_xray.dart` probes plug into. `UiScreenRenderer` and `ZfaContractInspectorOverlay` install the probe in `initState` and retire it in `dispose` inside a `!kReleaseMode` branch, so a release build const-folds the surface away.
- **FEAT**: Deferred locale loading (#177): slang generates with `lazy: true`, so every secondary locale is a deferred library loaded on demand; `GlobalShadLocalizations` loads through `ShadLocale.build()` and falls back to English when that load fails. The RTL parity audit mirrors directional glyphs, widens table/tabs/sheet/dialog alignments to `AlignmentGeometry`, and wraps long button/breadcrumb labels.
- **BREAKING**: `ShadLocale.buildSync()` throws for a non-base locale until its deferred library has loaded, on native as well as web; read strings through `build()` or the localizations delegate.
- **FEAT**: SDUI collections build lazily inside a bounded viewport (`ZfaListViewNode`, grids, `ZfaDataTableNode`), `UiNode.style` applies to every rendered node, `ZuraffaApp` forwards its desktop props, and reduced-motion handling is uniform (#175).
- **FIX**: Confirmed controller/notifier/animation leaks are disposed across the certified components and the v8 render-context caches are reused and bounded (#174); `context_menu` no longer nests `Expanded` under the button's own `Flexible` (#187, restores master green).
- **CHORE**: `zorphy`/`zorphy_annotation` move to `^3.9.1` and `zuraffa_core` to `^8.0.0-dev.40`, an `api.txt` golden and a diff-scoped mutation gate join CI, the v8 monoliths are split into part files, and live-UI coverage grows (#176).
- **CHORE**: CI workflows are hardened (`author_association` gates on the claude jobs, `eval` removed from check-imports, explicit top-level permissions) and `publish.yaml` triggers on unprefixed semver tags (#173).

## 8.0.0-dev.40

- Mono-version fleet alignment to 8.0.0-dev.40.
- **FEAT**: `package:zuraffa_ui/ast.dart` ships in a published release for the first time (#167, #172): the public v8 document/node/patch wire API (`UiNode`, `UiScreenDocument`, both patch frames, `ContractId`, `IntentTemplate`, `LocalizationKey`/`LocalizationCatalog`, `ProjectionGuard`, the `WireViolation`/`WireResult` vocabulary), re-exported from `zfa.dart` with no `src/` import. `8.0.0-dev.37` was published before the barrel merged (PR #171).
- **FEAT**: Deferred locale loading (#177): slang `lazy: true` turns every secondary locale into a deferred library, so an app compiles only the active locale up front; `GlobalShadLocalizations` loads a non-base locale through `ShadLocale.build()` and falls back to English when that load fails (offline, or a tab opened before a deploy), because Flutter defers the first frame for an async delegate and would otherwise never draw one.
- **BREAKING**: `ShadLocale.buildSync()` throws for every non-base locale until its deferred library has loaded, on native as well as web: slang emits `deferred as` imports on every platform and the Dart VM enforces the loaded check. Read strings through `build()` (or the localizations delegate) instead of calling `buildSync()` directly.
- **FEAT**: `ShadTableTheme.cellAlignment` and `ShadTabsTheme.tabBarAlignment` now accept `AlignmentGeometry` instead of `Alignment` (#177), so `AlignmentDirectional` values type-check for RTL parity. Source-compatible for setters; a consumer that reads either value as `Alignment` must narrow it.

## 8.0.0-dev.37

- **FEAT**: `package:zuraffa_ui/ast.dart` is the public v8 document/node/patch wire API (#167): the AST entities, `UiScreenDocument`, both patch frames, the binding grammar, `IntentTemplate`/`UiActionTemplate`, `LocalizationKey`/`LocalizationCatalog`, `ProjectionGuard`, `ContractId` and the `WireViolation`/`WireResult` vocabulary, with no `src/` import. `UiScreenPatchFrame` is the contract-addressed leaf patch (validated through the strict node codec); the live-protocol Zorphy wrapper is renamed `UiScreenLivePatchFrame` and moved to the AST layer. `zfa.dart` re-exports the barrel.

- **CHORE**: `zorphy`/`zorphy_annotation` move to `^3.8.2` and the committed `dependency_overrides:` blocks are retired (the platform floor is now a direct dev constraint). `packages/zuraffa_ui_testing` and `example/` follow the same pins, and the `*.zorphy.dart` parts are regenerated against zorphy 3.8.2.

- **DOCS**: README documents the v8 dynamic-UI surface (`UiScreenDocument`, `UiScreenBoundaryParser`, `UiScreenRenderer.fromWire`/`.live`, `UiExpressionEvaluator`) and the exported JSON Schema (`schema/ui_screen_document.schema.json`), with pointers to `docs/migration-v8.md`, `docs/ast-v8-wire-contract.md` and the v7→v8 migration tool (ZUI-018, #107). No code changes; the schema is already guarded against AST drift by `test/schema/ui_screen_schema_validation_test.dart`.
- **CHORE**: `zorphy`/`zorphy_annotation` move to `^3.8.0` and `zuraffa_core` to `^8.0.0-dev.37` (arrrrny/zuraffa#2444; committed `*.zorphy.dart` regenerated). The previous `>=3.6.1 <3.7.0` zorphy cap combined with `zuraffa_core ^8.0.0-dev.34` no longer resolved at all: `8.0.0-dev.34` is retracted and every later `zuraffa_core` requires zorphy `^3.7.0`/`^3.8.0`. The new range still overlaps the `dws_*` v8 family's `^3.3.6` / `^8.0.0-dev.21` constraints, so `dws_screen_flutter` can align on one resolution. The regenerated parts also hold their collections with `List.unmodifiable`/`Map.unmodifiable` instead of copies, so a consumer that mutated a node's collection in place must copy it first.
- **CHORE**: `zorphy_annotation`/`zorphy` move to the exact 3.6.0 pin (committed `*.zorphy.dart` regenerated) and `zuraffa_core` to `^8.0.0-dev.27` (#147). The new descriptor/patch surface needs two adaptations: `UiScreenPatchFrame.changedPaths` delegates to the wrapped patch, and the binding resolver decodes principal keys through a local `Object?`-keyed mirror of `zfaDecodePrincipalKey`, whose `K extends Object` bound cannot be satisfied at this layer's erased `ZorphyEntityBase<Object?>` (arrrrny/zuraffa_core#285). `build_runner` stays at the resolvable 2.16.2 and `xml` at the fleet-wide 7.1.0 override.

## 8.0.0-dev.33

- **BREAKING**: The v7 `uinode` stack is retired: `lib/uinode.dart` and `lib/src/uinode/**` are deleted and `lib/zfa.dart` no longer exports them. The v8 renderer (`UiScreenRenderer`, `LiveUiScreenRenderer`, `SlicePreviewHost`) is the UI-node surface; the v7 wire corpus survives as migration fixtures under `test/migration/fixtures`.
- **FEAT**: `UiRenderContext.navigation` (an optional `ZfaNavigationPort`) is threaded through `UiScreenRenderer.fromDocument`/`fromWire`/`live`, `LiveUiScreenRenderer` and `SlicePreviewHost`. Interactive nodes and the action dispatcher support declarative `navigate` actions (`mode`, `name`, `pathParameters`, `queryParameters`); a navigation action with no port fails deterministically with `BoundaryViolationFailure` instead of throwing.
- **BREAKING**: `ShadProvider` and the provider index are no longer exported from `lib/zfa.dart`; the provider primitives stay internal to the shadcn components.
- **CHORE**: Align on the fleet mono-version 8.0.0-dev.33 with `zorphy`/`zorphy_annotation` `>=3.6.1 <3.7.0` and `zuraffa_core` `^8.0.0-dev.34`. The zorphy cap is deliberate: 3.7.0 declares `intentDigest()`/`toWire()` on the archetype bases, but zuraffa_core 8.0.0-dev.34's committed generated code does not compile against it yet, so the upgrade is held until zuraffa_core regenerates.

## 8.0.0-dev.27

- Mono-version fleet alignment to 8.0.0-dev.27: the whole family ships at one version.
- **CHORE**: The v8 display branch is a sealed union like layout (#130). `$DisplayUiNode` splits into `$ZfaTextNode`, `$ZfaBadgeNode`, `$ZfaImageNode`, `$ZfaPriceTagNode`, `$ZfaIconNode` and `$ZfaProgressNode`, each carrying only the props its renderer reads — a progress payload can no longer carry an image `src` — and renderer dispatch is an exhaustive type switch instead of a `displayType` string. The display renderer widgets are renamed `ZfaTextDisplay`, `ZfaBadgeDisplay`, `ZfaImageDisplay`, `ZfaPriceTagDisplay`, `ZfaIconDisplay` and `ZfaProgressDisplay`, because the old names now belong to the AST variants; `UiRenderContext.localParams` is an unmodifiable view. The wire tag vocabulary changes from `display_ui_node` to the six variant tags (v8 is unreleased, so no migration).
- **FEAT**: `UiScreenRenderer.live` (`LiveUiScreenRenderer`, `UiScreenPatchFrame`) renders one stored `UiScreenDocument` live, morphing the widget tree in place as `ZorphyPatch` deltas stream over a `ZfaLink` (ZUI-014, #101). Each frame is validated before it lands: protocol version, duplicate/revision-gap ordering (with an optional snapshot `resync`), and the boundary invariants (unique contract ids, supported schema version, well-formed bindings) via the new `UiScreenBoundaryParser.validate`, which checks a typed document without a wire round-trip. Nodes are keyed by contract id, so focus, text and scroll offsets survive an insertion above them. Rejected frames are reported through `onIssue` and never replace the current screen.
- **FEAT**: `UiExpressionEvaluator` and `UiExpression` (exported from `lib/zfa.dart`) add a closed, sandboxed expression language for `UiNode.visibleWhen` and `InteractiveUiNode.enabledWhen` (ZUI-006, #93). The language has literals, `store:`/`ui:`/`domain:` references with `.length`/`.isEmpty`, comparisons, `&&`/`||`/`!` and parentheses — no calls, arithmetic or assignment. Compilation yields a reactive `ZfaComputed<bool>`; malformed or mistyped sources surface a `UiExpressionDiagnostic` and fail closed to `false` instead of throwing.
- **FIX**: Overlay nodes declared in a UI-node tree (`widgetType: sheet | dialog`) now push a named route — `zfa.overlay.sheet.<stateKey>` / `zfa.overlay.dialog.<stateKey>`, from the node's `id` (else its path) — instead of an unnamed `RouteSettings(none, null)` that `ZuraffaRouteObserver` reports as a `route.unidentified` contract violation. The uinode renderer is public surface (exported from `lib/zfa.dart` and documented in `docs/src/content/docs/Utils/uinode.md`), so it carried the same gap #81 closed for the imperative helpers (arrrrny/zuraffa_ui#81).
- **FIX**: `ZfaDialog.show` and `ZfaSheet.show` now accept an optional `RouteSettings? routeSettings` and forward it to `showShadDialog`/`showShadSheet`, so a consumer-presented dialog or sheet carries its route name instead of pushing an unnamed `RouteSettings(none, null)` that `ZuraffaRouteObserver` reports as a `route.unidentified` contract violation. Additive and non-breaking: a consumer that passes nothing keeps today's behaviour (zuraffa_ui#81).
- **FIX**: Re-export `ThemeMode` from the package barrel (`package:zuraffa_ui/zuraffa_ui.dart`) so a consumer that imports only the certified vocabulary names the SAME `ThemeMode` `ShadApp`/`ZuraffaApp` accept — material_ui's, not the Flutter SDK's. Since 7.6.0 adopted shadcn_ui 0.60.0's breaking `package:flutter/material.dart` -> standalone `material_ui` migration, the shell's `themeMode` parameter is material_ui's `ThemeMode`, a nominally distinct type from the SDK's; a consumer importing `package:flutter/material.dart` for `ThemeMode` and passing it to the shell failed to compile with "The argument type 'ThemeMode/*1*/' can't be assigned to the parameter type 'ThemeMode/*2*/?'". Consumers now take the family's type from the zuraffa_ui import (arrrrny/zuraffa#2110).

## 7.6.0 - 2026-11-19

- **BREAKING**: `ShadApp.themeMode` (and `ZuraffaApp.themeMode`) now takes `material_ui`'s `ThemeMode`, not the framework's same-named enum — `material_ui` re-declares it rather than re-exporting the framework type, so the two are distinct and passing one where the other is expected fails with `argument_type_not_assignable`. Both barrels now export `ThemeMode` from `material_ui` — the engine barrel `package:zuraffa_ui/zfa.dart` and the certified skin barrel `package:zuraffa_ui/zuraffa_ui.dart` — so a migrating app writes `hide ThemeMode` on its framework `package:flutter/material.dart` import and types its `themeMode` values against the engine's enum with no direct `material_ui` dependency. See the 0.60.0 entry for the wider material_ui migration.
- **FEAT**: `ZuraffaApp.router` — the certified app shell now accepts the same router inputs `ShadApp.router` does (`routerConfig`, `routeInformationProvider`/`routeInformationParser`, `routerDelegate`, `backButtonDispatcher`) and mounts the `ScaffoldMessenger`, violation chrome, audit bus and consumer `builder` exactly like the navigator constructor. Route-push auditing stays with the delegate's own navigator: add `SkinContractKit().observer` to its `observers` (a `RouterConfig` cannot carry observers — an SDK constraint, documented on the constructor).
- **FEAT**: `materialTheme()` now derives `snackBarTheme` from the shell colour scheme (background `primary`, text/action/close-icon `primaryForeground`), so Material snack bars stop rendering as the M3 near-black slab; consumer `materialThemeBuilder` still overrides.
- **FEAT**: First release carrying `ShadItem` and its companions (`ShadItemMedia`, `ShadItemContent`, `ShadItemTitle`, `ShadItemDescription`, `ShadItemActions`, `ShadItemHeader`, `ShadItemFooter`, `ShadItemGroup`, `ShadItemSeparator`, sizes, variants) with all `ZfaItem*` aliases — a Material-free row primitive for surfaces that paint their own background (dialogs, sheets, cards).
- ZuraffaApp now also forwards `materialThemeBuilder`.

## 0.61.2

- **FIX**: The controller wins over `initialValue` on `ShadRadioGroup`, `ShadSelect`, and their form fields. Only an internal controller follows `initialValue` (#734, #739).

## 0.61.1

- **FIX**: Localizations are compiled into the main web bundle instead of deferred locale chunks, preventing stale tabs from requesting missing chunks after a deployment. The bundle grows by about 18 KB gzipped.

## 0.61.0

- **CHORE**: Allow `lucide_icons_flutter` 4.x (the constraint is now `>=3.0.0 <5.0.0`). Regular icons, such as `LucideIcons.activity`, do not change. In 4.x, the weight icons moved to separate libraries: `LucideIcons.activity300` is now `LucideIcons300.activity` in `package:lucide_icons_flutter/lucide_icons_300.dart`. `shadcn_ui` exports only the regular icons. If your app uses weight icons, import the weight library directly, or keep `lucide_icons_flutter` on 3.x until you migrate.

## 0.60.0

- **BREAKING**: Migrate from the deprecated `package:flutter/material.dart` and `package:flutter/cupertino.dart` to the standalone `material_ui` and `cupertino_ui` packages. The minimum Flutter version is now 3.47. The types in these packages are different from the SDK types, so apps must migrate too: run `flutter pub add material_ui` (and `cupertino_ui` if you use Cupertino), then `dart fix --apply --code=migrate_design_widgets`. `dart fix` does not rewrite `export` directives, so update any `export 'package:flutter/material.dart'` or `export 'package:flutter/cupertino.dart'` by hand. If you import `flutter_localizations` for `GlobalMaterialLocalizations` or `GlobalCupertinoLocalizations`, remove that import and use `GlobalMaterialLocalizations.delegates` from `material_ui`, which also includes the Cupertino and Widgets delegates. Otherwise the names are ambiguous and the file does not compile. See the [Flutter migration guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui). Dependencies that still use `package:flutter/material.dart` (for example, one that calls `showDatePicker`) no longer get a Material theme or `MaterialLocalizations` from `ShadApp`, and throw "No MaterialLocalizations found". Until they migrate, wrap them with the temporary `MaterialUiCompatibilityBridge` from `material_ui`, for example `ShadApp(builder: (context, child) => MaterialUiCompatibilityBridge(child: child!))`. The bridge is deprecated, so it reports a `deprecated_member_use` info.

## 7.5.0 - 2026-11-15

Release 7.5.0: Signal-backed view-state migration template with SignalScope ownership (#2076); signal listener/subscription cleanup on eager-delivery throw (#2081, #2083); UseCase/StreamUseCase catch-all SEVERE logs now carry the cause (#2077, #2079); dependencies upgraded and pinned to latest resolvable.

## 7.4.2 - 2026-11-13

- Mono-version fleet alignment to 7.4.2; internal dependencies refreshed; xml override 7.1.0.

## 7.4.1 - 2026-11-11

Fleet release 7.4.1: core adds zfa tunnel (Cloudflare-hosted MCP servers), MCP streamable-HTTP transport with usecase tools, blocking lifecycle hooks (#2032), typed tool param coercion (#2061); whole fleet mono-aligned to 7.4.1.

## 7.3.6 - 2026-11-02

- Mono-version fleet alignment to 7.3.6; internal dependencies refreshed; xml override 7.1.0.

## 7.3.2 - 2026-10-31

Mono-version fleet alignment to 7.3.2: outbound send port lands in zuraffa_intents (shareText/shareFiles behind ShareIntentService); the whole family ships at one version.

## 7.3.0 - 2026-10-28

- Mono-version fleet alignment: the whole zuraffa family ships at 7.3.0 together with the core.
- `zuraffa` dependency constraints unified to ^7.3.0; cross-family constraints move with the release.
- Fleet-wide `dependency_overrides: xml: 7.1.0`; README install guides refreshed to 7.3.0.

## 7.2.0 - 2026-10-28

- Mono-version fleet alignment: the whole zuraffa family now ships at the same version as the core.
- `zuraffa` dependency constraint unified to ^7.2.0 across the fleet.
- zuraffa_storage now wraps the maintained `zuraffa_minio` fork instead of the abandoned `minio` package (xml 7 compatible).
- Fleet-wide `dependency_overrides: xml: 7.1.0` policy; README install guides refreshed to the release version.

## 0.4.0

- **FEAT**: the UINode layer — every certified component as serializable
  data (`json → node tree → widget tree`, and back). 34 node kinds
  (`ShadNode` sealed union: 24 component + 9 structural + `unknown`) with a
  Zorphy entity model, `ShadNodeParser` (schema validation, composition
  caps depth 32 / 500 nodes / 10k text, typed `UiTreeTooLarge` /
  `UiVersionError` / `UiParseError`, unknown-widget tolerance), byte-stable
  `canonicalJson`, `validate()` CI self-check, `ShadNodeRenderer` mapping
  every node to its engine component with theme-token styling and lifted
  interaction state, and `UiActionRegistry` resolving semantic action IDs
  (unknown actions and throwing handlers surface as typed events, never
  crashes). Import `package:zuraffa_ui/uinode.dart` (also re-exported from
  `zfa.dart`). The wire contract is cross-repo (zuraffa, zuraffa_agent);
  see `specs/1100-uinode-system/contracts/uinode-api.md` and the coverage
  audit for the v1 vocabulary and exclusions. Spec 1100 / issue #4
  (ZikZak Wave U foundation). Zorphy sealed-base codegen workaround:
  arrrrny/zuraffa#1717. New docs page: `Utils/uinode`.
- **FEAT**: `ShadListSection.sticky` opt-out flag on `ShadStickySectionList`
  (#33): a section created with `sticky: false` (e.g. a headerless ad
  placeholder) never becomes the active section — the pinned bar keeps the
  previous listing's title across its band, `onSectionChanged` skips it
  entirely, and its inline header stays visible as it scrolls past. Default
  `true`, so existing consumers are unchanged.
- **FIX**: UINode hardening from review and CI (#25): the renderer mapper
  imports `widgets` instead of `material` (check-imports gate), the
  `lucide_icons_flutter` floor is raised to `3.1.17`, the analyze infos the
  gate flagged are fixed, and the golden fixtures are regenerated on
  Linux-rendered Flutter 3.47.4.
- **Base fork SHA**: `a6e7688` (upstream `shadcn_ui` 0.57.0 + fixes; no new
  upstream sync since 0.3.1).

## 0.3.1

- **FIX**: `ShadStickySectionList` no longer flickers the pinned title when
  scrolling past a headerless ad section (#28, reopened report #31). Inline
  headers are measured in list-viewport coordinates (a bar-height change can
  no longer feed back into section detection), the active section is the last
  one whose header reached the viewport top — selected deterministically and
  evaluated in a deduped post-frame callback so every decision uses the
  positions on screen. The pinned bar clears the top safe-area inset, and the
  section title never paints twice during a transition (the active section's
  inline header renders transparent while keeping its exact size). A
  regression test pins the zero-padding consumer geometry (headerless
  `SizedBox.shrink()` ad sections, `headerPadding`/`inlineHeaderPadding`
  zero). Consumer apps on 0.3.0 still flicker — this release is the fix.
- **FEAT**: the Zfa alias map skips zorphy `$$` written abstracts (#24).
- **FIX**: generated form field ids are unique (upstream #707).
- **FIX**: engine follows upstream `a6e7688` (post-`b7c4ad0` fixes); the
  generated brand map and `cli/hashes.json` are regenerated on top.
- **CHORE**: `scripts/local_ci.sh` runs the pull_request workflow's jobs and
  steps locally, step-for-step (`--plan`/`--list`/`--job`); AGENTS.md carries
  the reference. `flutter test` concurrency is capped at 2 everywhere (fleet
  guard, arrrrrny/forklift#176). The sync-upstream conflict procedure was
  exercised and TDD-verified for real (#27).
- **Base fork SHA**: `a6e7688` (upstream `shadcn_ui` 0.57.0 + fixes).

## 0.3.0

- **BREAKING**: the raw engine library is `lib/zfa.dart` (was `lib/shad.dart`);
  `package:zuraffa_ui/shad.dart` no longer resolves. That library also carries
  a generated `Zfa*` alias for every public engine name (256 aliases across 120
  libraries — `scripts/generate_zfa_aliases.dart`) and re-exports the certified
  barrel, so `import 'package:zuraffa_ui/zfa.dart';` reaches the whole Zfa
  vocabulary from one line. Consumer code never types a `Shad*` name;
  `test/identified/zfa_alias_coverage_test.dart` fails on drift.
- **FEAT**: `ZfaButton` gains the engine's variants — `raw`, `destructive`,
  `outline`, `secondary`, `ghost`, `link` — plus `mainAxisAlignment`;
  `ZfaInput` gains `padding`/`leading` and takes the engine's `Widget`
  `placeholder`; `ZfaToaster.of(context).show(ZfaToast(...))` mirrors
  `ShadToaster.of`. A skin can now build its screens without spelling a single
  engine name.
- **FEAT**: `.github/workflows/sync-upstream.yml` subscribes the fork to
  `nank1ro/flutter-shadcn-ui` daily (03:00 UTC + manual dispatch). Conflicts
  are never auto-resolved: the job aborts, opens a `sync`-labelled issue with
  the resolution procedure, and fails. A clean merge must keep every entry of
  `.github/FORK_OWNED_FILES` (the identified layer, the package identity, the
  check-imports gate), and the brand map + `cli/hashes.json` are regenerated on
  top of the merge. `AGENTS.md` records the policy.
- **FIX**: engine synced to upstream `b7c4ad0` (`shadcn_ui` 0.57.0). A
  `ShadDialog` no longer bakes status-bar/navigation-bar padding into a centred
  card (`SafeArea` moves to the route level — this is what `ZfaDialog` renders
  now; pass `useSafeArea: false` to restore the old behaviour), the same fix
  lands for non-expandable `ShadSheet`s, and cross-axis safe-area insets no
  longer leak into constrained sheets (#681, #685).
- **FIX**: the `check-imports` gate ignores matches inside comments, so a doc
  example may show an import line again while every real import is still
  caught (line numbers included in the report).
- **CHORE**: `cli/hashes.json` follows the merged tree; the generated agent
  skill's Basic Setup example reads the Zfa surface.
- **Base fork SHA**: `b7c4ad0` (upstream `shadcn_ui` 0.57.0).

## 0.2.0

- **FEAT**: `ShadStickySectionList` (with `ShadListSection` and the matching
  `ShadStickySectionListTheme`) — a scrollable list with one sticky header that
  tracks the active section by measuring the live inline headers, plus an
  `onSectionChanged` callback. Wired through `ShadThemeData` and both default
  theme variants, with tests, example pages and a sheet guide for the
  pinned-title-with-list pattern.
- **FIX**: the packaged font families still named the old package —
  `kDefaultFontFamily`/`kDefaultFontFamilyMono` now resolve
  `packages/zuraffa_ui/Geist` instead of the pre-repackage path, which silently
  fell back to the platform font.
- **FIX**: `ZuraffaApp.theme`/`darkTheme` are typed `ZfaThemeData`, so the
  certified barrel no longer exposes a raw `Shad*` type.
- **CHORE**: the localization output is regenerated with the current `slang`
  builder.
- **CHORE**: the CLI package is renamed `shadcn` → `zuraffa`, and the generated
  agent skill moves to `skills/zuraffa-ui-flutter`.
- Package identity reframed end to end: pubspec repository URL, README, the
  prohibited-import CI check (it still matched the old barrel path), the publish
  workflow (it called the upstream reusable workflow instead of this repo's own),
  `CONTRIBUTING.md` and the issue/PR templates.

## 0.1.0

End-to-end repackage of the shadcn_ui fork as `zuraffa_ui` (spec #1099) — the
skin lane's certified vocabulary.

- **Base fork SHA**: `afc95690e53629324ddbf094ca78021f56848bd4` (arrrrny/zuraffa-ui)
- **Upstream**: nank1ro/flutter-shadcn-ui, `shadcn_ui` 0.56.3
- Package renamed `shadcn_ui` → `zuraffa_ui` (pubspec, barrel, package URIs);
  version reset to `0.1.0` — zuraffa_ui owns its own semver timeline, breaking
  shadcn upstream bumps become internal fixes.
- Raw `Shad*` engine moved to `lib/shad.dart` (internal library, content
  unchanged); `lib/zuraffa_ui.dart` is the package barrel exporting the
  identified surface only.
- New `lib/src/identified/` layer (isolated from upstream merges):
  `ZuraffaApp` (route-contract observer + audit bus + violation chrome mounted
  by default), `ZfaButton`, `ZfaInput`, `ZfaCard`, `ZfaSheet`, `ZfaToaster`,
  `ZfaDialog` — each carrying the typed contract protocol
  (`contractId`/`contractEnabled`) — plus `ZfaTheme`/`ZfaThemeData` aliases
  and the `SkinContractKit` promoted from the 006 pilot (#1102).
- The fork's component tests carried over (import URIs rewritten) and extended
  with identification + contract-kit tests in `test/identified/`.

## 0.59.0

- **FEAT**: Add new component `ShadItem` and all of its related components (#705).

## 0.58.0

- **FEAT**: Add `ShadToggle` and `ShadToggleGroup` components (#723).

## 0.57.4

- **FIX**: `ShadRadioGroupFormField` calls `onChanged` once per selection change. A controller update ran `didChange` (which already notifies `onChanged`), then called `onChanged` again, and the inner `ShadRadioGroup` listener called `didChange` a third time (#735).

## 0.57.3

- **FIX**: Opening a `ShadContextMenu` now closes another one that is already open. All context menus shared one tap region group, so a tap on another menu's trigger counted as a tap inside every open menu. Each menu now has its own tap region group, shared with its submenus. `kContextMenuGroupId` is deprecated and no longer used (#728).

## 0.57.2

- **FIX**: `ShadTabs` tab bar decoration now respects `tabBarConstraints` when `tabBarAlignment` is set, instead of stretching to the full width (#695).

## 0.57.1

- **FIX**: Form fields without an `id` could get the same generated id in large forms (the id came from a 20-bit hash), which seeded a field with another field's value, dropped entries from `ShadForm.value`, or threw a `TypeError` when the fields had different types. Generated ids are now unique, and explicit ids starting with `__shad_field_` are reserved for them (#707).

## 0.57.0

- **FIX**: `ShadDialog` no longer bakes unnecessary status bar/navigation bar padding into a centered dialog. `SafeArea` is now applied at the route level (matching Material's `Dialog`) instead of inside the dialog card, fixing a large blank space above the title on Android (#681).
- **FIX**: `ShadSheet` no longer bakes unnecessary status bar/navigation bar padding into non-expandable sheets, matching the `ShadDialog` fix. Also fixes cross-axis safe-area insets (e.g. side gutters) leaking into narrower, constrained sheets that don't actually touch the screen edge (#685).
- **CHANGE**: A `ShadDialog` with a non-centered alignment (e.g. `Alignment.bottomCenter`) no longer paints into the safe-area strip; the barrier colour now shows in the status-bar / gesture-bar region. Pass `useSafeArea: false` to restore the old behaviour.

## 0.56.3

- **FIX**: Hide a `ShadTooltip` shown by a tap when another page or dialog opens on top of it, so it is not shown again once that page or dialog is dismissed.

## 0.56.2

- **FIX**: Guard `ShadSelect`'s `animateToTop`/`animateToBottom` against a detached `ScrollController`. The scroll-to-top/bottom buttons kick off an animation on hover, but if the popover closed before or during it, reading `scrollController.offset`/`.position` threw `Bad state: No element` out of the async loop (the scroll listener already had this `hasClients` guard) (#686).

## 0.56.1

- **FIX**: Expose `ShadInput.enabled` in the semantics tree so assistive technologies and web tests can distinguish enabled and disabled inputs.

## 0.56.0

- **BREAKING**: `slang` 4.18 renames the generated localization classes: `ShadLocalizationsDataTimePickerEn`, `ShadLocalizationsDataDatePickerEn`, `ShadLocalizationsDataInputEn` and `ShadLocalizationsDataKeyboardToolbarEn` are now `ShadLocalizationsData$timePicker$en`, `ShadLocalizationsData$datePicker$en`, `ShadLocalizationsData$input$en` and `ShadLocalizationsData$keyboardToolbar$en`.
- **CHORE**: Opt into `slang_build_runner`'s `legacy` builder. `dart run build_runner build` failed on a fresh checkout with `InvalidOutputException: Asset already exists`, because slang's default builder writes through build_runner's asset writer and cannot overwrite the committed `strings*.g.dart`. The `slang` header timestamp is also disabled, so regenerating produces identical output instead of a spurious diff on every run.

## 0.55.1

- **FIX**: Regression on `ShadSheet`'s opaque parameter; default is back to `false`.

## 0.55.0

- **FEAT**: Add expandable/resizable `ShadSheet` (#655): new `expandable`, `initialSize`, `minSize`, `maxSize`, `snap`, `snapSizes`, `snapAnimationDuration`, `snapAnimationCurve`, `snapFlingVelocity`, `dragHandle`, `dragHandleBuilder`, `showDragHandle`, `dragHandleExtent`, `onSizeChanged` and `controller` parameters, a public `ShadSheetController` (`animateTo`/`jumpTo`), `ShadSheetResizeHandle`, and matching `ShadSheetTheme` fields.
- **FEAT**: `showShadDialog` accepts `opaque`; `showShadSheet` now follows keyboard insets so sheets move with the keyboard.

## 0.54.0

- **FEAT**: `ShadTextTheme.fromGoogleFont` now accepts a `custom` parameter to include custom text styles in the Google Font text theme.
- **CHORE**: Migrate Geist and GeistMono fonts from individual weight-specific `.otf` files to variable font `.ttf` files, reducing the number of bundled font assets from 18 to 2.
- **BREAKING**: Minimum Flutter version raised to `3.41.0` (Dart `3.11.0`) for variable font weight support.

## 0.53.6

- **FIX**: Add `!hasSize` check to `MouseAreaSurfaceRenderBox.hitTest` to prevent assertion failure during early pointer events on desktop.

## 0.53.5

- **FIX**: `ShadDatePicker` now correctly falls back to `datePickerTheme.buttonDecoration` when no explicit `buttonDecoration` is provided.

## 0.53.4

- **FEAT**: Add per-tab `maintainState` support to `ShadTab`. Individual `ShadTab` widgets can now override the global `ShadTabs.maintainState` setting.

## 0.53.3

- **FIX**: Keyboard navigation in `ShadSlider` now works correctly with the Shift and arrow keys. (thanks to @Isakdl)

## 0.53.2

- **FIX**: `ShadInput` context menu now stays open after tapping **Select All**, allowing the user to then tap **Copy** or **Cut**.
- **FIX**: Hide **Select All** from the context menu when all text is already selected.

## 0.53.1

- **FIX**: `ShadThemeData.merge` now properly merges the `ShadColorScheme` instead of replacing it. The `custom` color maps are combined, with the overriding theme's values taking precedence for duplicate keys.

## 0.53.0

- **FEAT**: Use native browser context menu on web and support `onPasteFiles`.

## 0.52.3

- **FIX**: Add missing `groupId` to `ShadSelectMultipleFormField` constructors.

## 0.52.2

- **FIX**: Add `uncheckedColor` to `ShadCheckbox` to allow customizing the color of the checkbox when unchecked. (thanks to @Isakdl)

## 0.52.1

- **FIX**: i18n localization for `ShadInput.defaultContextMenuBuilder`.

## 0.52.0

- **FEAT**: Add built-in i18n support with 70+ locales using [slang](https://pub.dev/packages/slang). The `GlobalShadLocalizations` delegate is automatically included by `ShadApp`. Access translations via `ShadLocalizations.of(context)`.

## 0.51.0

- **REFACTOR**: `ShadInput.defaultContextMenuBuilder` now uses `ShadContextMenu` with `ShadContextMenuItem` for consistent styling with the rest of the component library.
- **FEAT**: Add `onTapDown` to `ShadContextMenuItem` for cases where the action must fire immediately on pointer down (e.g. text selection context menus).
- **FIX**: `ShadInput` now dismisses the context menu when the user types.
- **DEPRECATED**: `ShadTextSelectionToolbar` and `ShadToolbarButton` — use `ShadContextMenu` with `ShadContextMenuItem` instead.

## 0.50.3

- **FIX**: Cascade resize behavior in ShadResizable now properly propagates remaining drag delta when a panel collapses to minSize.

## 0.50.2

- **FIX**: Add missing "Select All" button to `ShadInput` default context menu.

## 0.50.1

- **FIX**: `ShadDatePicker.didUpdateWidget` ignored `selected` and `selectedRange` null values.
- **REFACTOR**: Make all form fields state public, to easily create a `GlobalKey` in the rare case you need it.

## 0.50.0

- **FEAT**: Add `fallback` to `ShadAnchorAuto` to have another optimal position as fallback.
- **FIX**: `ShadMenubar` now uses `ShadAnchor` instead of `ShadAnchorAuto` to always show the popover below the item.

## 0.49.0

- **FEAT**: `ShadContextMenuRegion` now automatically supports tap to open the context menu on Android and iOS. Added `tapEnabled` parameter to override the default behavior on any platform.

## 0.48.0

- **FEAT**: Add `defaultContextMenuBuilder` implementation for `ShadInput` to show Cut/Copy and Paste buttons. This introduces the following new widgets: `ShadTextSelectionToolbar` and `ShadToolbarButton`.

## 0.47.0

- **FEAT**: `ShadAnchor` and `ShadAnchorAuto` now accept `AlignmentGeometry` instead of `Alignment`.

## 0.46.4

- **FIX**: `ShadForm.onChanged` now fires with the updated value already present in `formKey.currentState!.value`.

## 0.46.3

- **FIX**: `ShadSelectMultipleFormField` `onChanged` not firing after first selection due to in-place Set mutation.

## 0.46.2

- **FIX**: `ShadAnchorAuto` with followerAnchor: bottomCenter breaks tooltip visibility #575

## 0.46.1

- **FIX**: Add `forceErrorText` to `ShadSelectMultipleFormField`, `ShadSelectFormField` and `ShadTimePickerFormField` in constructors where it was missing.

## 0.46.0

- **FIX**: Do not remove form field value when the form field is disabled.
- **FIX**: Revert last change about `readOnly` parameter.

## 0.45.2

- **FIX**: Add missing `readOnly` parameter to form fields.

## 0.45.1

- **FEAT**: Add `rawValue` method to `ShadForm` to get the raw form value without considering transformations.
- **FIX**: Form Fields now correctly retrieve the latest value from `ShadForm` as initial value.
- **FIX**: `ShadForm` now correctly resets to `initialValue`s when calling `reset()`.
- **REFACTOR**: Rename ShadForm `getInitialValue` method into `getFieldValue`.

## 0.45.0

- **FEAT**: Add dot notation support for nested form values in `ShadForm`. Field IDs like `user.email` are automatically converted to nested maps like `{'user': {'email': value}}`. The `initialValue` should be provided as a nested map structure, and the form will automatically extract values based on field IDs.
- **FEAT**: Add `fieldIdSeparator` parameter to `ShadForm` to customize the separator used for nested form values (defaults to `.`). You can use any string as a separator (e.g. `/`, `:`), or set it to `null` to disable dot notation support entirely.
- **FEAT**: Add `toNestedMap`, `getByPath` and `deepMerge` extension methods on `Map<String, dynamic>`.
- **FEAT**: Add `deepCopy` extension method to `Map`, `List` and `Set` to create deep copies of collections.

## 0.44.1

- **FIX**: `ShadForm` initial values were not considered when getting the form value for form fields that were not registered with the same `id`. Now, even custom values are returned, even if there is no form field associated with that `id`.

## 0.44.0

- **REFACTOR**: Deprecated `valueTransformer` in favor of `toValueTransformer`.
- **FEAT**: Add `fromValueTransformer` to form fields to easily transform the form initial value to the field value.
- **DOCS**: Add documentation about `fromValueTransformer` and `toValueTransformer` in form.

## 0.43.4

- **FIX**: `ShadForm` scroll to form fields without an associated `id`.

## 0.43.3

- **FIX**: Add `onPressed` to `ShadSelectMultipleFormField`.

## 0.43.2

- **FIX**: Correctly disable back and forth buttons in `ShadCalendar` when reaching min/max date.

## 0.43.1

- **FIX**: Improve `ShadPortal` scroll and resize handling.

## 0.43.0

- **BREAKING CHANGE**: Rename `icon` into `leading` in `ShadDatePicker` and `ShadDatePickerFormField` and add `trailing`.

## 0.42.1

- **CHORE**: Add `selectedIconColor` to `ShadOptionTheme` to allow customizing the color of the selected icon.

## 0.42.0

- **BREAKING CHANGE**: The old `setValue` has been renamed into `setFieldValue` to better reflect its purpose, and now accepts a `notifyField` boolean parameter (defaults to `true`) to control whether to notify the form field of the value change.
- **BREAKING CHANGE**: `ShadFormBuilderFieldState.setInternalError` has been renamed into `setError` for consistency.
- **BREAKING CHANGE**: `ShadFormState.removeInternalFieldValue` has been renamed into `removeFieldValue` for consistency.
- **BREAKING CHANGE**: Now `setValue` takes a `Map<String, dynamic>` as value and updates the entire form value. It also accepts a `notifyFields` boolean parameter (defaults to `true`) to control whether to notify the changed form fields of the value changes.

## 0.41.0

- **FEAT**: Add `setValue` to `ShadForm` to manipulate the value of a form field programmatically.
- **BREAKING CHANGE**: The map stored by `ShadForm` now uses `String` as a key instead of `Object`. Every form field `id` must be a `String` now. This change was made for convenience with JSON serialization.

## 0.40.6

- **FIX**: Add `maxLength` parameter to `ShadTextarea` (thanks to @mickey35vn).

## 0.40.5

- **FIX**: `ShadSonner` height normalization for stacked toasts with different heights.

## 0.40.4

- **FIX**: `ShadPopover` dismissal animation when multiple popovers were opened quickly one after another. This affected components like `ShadContextMenu` and `ShadMenubar`.
- **FIX**: `ShadMenubar` onPressed behavior, so mobile taps now open/close the menubar items correctly.

## 0.40.3

- **FIX**: `ShadButton` constraints regression when using a `LayoutBuilder` as child.

## 0.40.2

- **FIX**: `ShadSelectFormField` `onChanged` callback being fired twice when changing the value.

## 0.40.1

- **FIX**: `ShadInput` constraints are applied at the top of the widget and not to the inner editable text.
- **CHORE**: Run the Dart formatter.

## 0.40.0

- **FEAT**: Add new component `ShadBreadcrumb` and all of its related components (thanks to @MoazSalem).
- **FIX**: Update `ShadButton` to allow for more flexibility with height and width properties (thanks to @MoazSalem).
- **FIX**: Get `closeIcon` from theme in `ShadTheme` (thanks to @DMouayad).
- **FIX**: Merge of `ShadDecoration` in the component themes.

## 0.39.14

- **CHORE**: Downgrade Dart SDK constraint to `3.6.0` to temporarely fix the pub dev score issue about the Dart formatter (see [#9091](https://github.com/dart-lang/pub-dev/issues/9091))

## 0.39.13

- **FIX**: Provide more fallback colors to `ShadCalendar`.

## 0.39.12

- **FIX**: `weekNumbersHeaderTextStyle` in `ShadCalendar` not having a default color.

## 0.39.11

- **FIX**: `ShadAvatar` with null source.

## 0.39.10

- **FIX**: Update `theme_extensions_builder` and fix merge issues in themes.

## 0.39.9

- **FIX**: Regression in `ShadSelect` where the dropdown no longer expanded to the intrinsic width of its options.
- **FIX**: Select popover not respecting anchoring point when scrolling.
- **CHORE**: Bump min Dart SDK version to `3.10.0`.

## 0.39.8

- **FIX**: Autofocus search input in select dropdown (thanks @Isakdl).

## 0.39.7

- **FIX**: `ShadOption` selectedIcon position doesn't match original shadcn/ui (thanks to @DMouayad).

## 0.39.6

- **FIX**: Assertion error when using `ShadSelect.withSearch`.

## 0.39.5

- **FEAT**: Add `onPressed` to `ShadSelect` and its form fields to provide a custom callback when the select input is pressed, instead of toggling the popover.

## 0.39.4

- **FIX**: `ShadDatePicker` selected range not updated inside `didUpdateWidget`.

## 0.39.3

- **FIX**: Remove extra gap when `actions` is empty in `ShadDialog`.
- **FEAT**: Add `titlePinned`, `descriptionPinned` and `actionsPinned` to `ShadDialog` and `ShadSheet` to control whether to pin the title, description and actions when scrolling the content.

## 0.39.2

- **FEAT**: Add `buttonTextStyle` to `ShadDateRangePickerFormField`.

## 0.39.1

- **FEAT**: Add `buttonTextStyle` to `ShadDatePicker`, `ShadDatePickerTheme` and `ShadDatePickerFormField` to customize the text style of the button that triggers the date picker popover.

## 0.39.0

- **FEAT**: Add `top`, `bottom`, `verticalGap` and `onLineCountChange` to `ShadInput`, `ShadInputFormField`, `ShadTextArea` and `ShadTextAreaFormField` to add widgets above or below the input field, and to get notified when the number of lines in the input changes.
- **CHORE**: Export `boxy` package.
- **FIX**: `ShadTextarea` double scrollbar.
- **FEAT**: Add `editableTextSize` to `ShadInput` and `ShadInputFormField` to set a fixed size for the editable text area.
- **FIX**: Disable text selection inside buttons (thanks to @Isakdl).
- **FIX**: ShadDialog always expands to constraints.maxWidth (thanks to @DMouayad).

## 0.38.5

- **FIX**: `ShadTabs` consuming extra space when `expandContent` is true for unselected tabs.

## 0.38.4

- **REFACTOR**: Remove required parameters from `ShadThemeData`, use default values instead.
- **FEAT**: Add `setInternalFieldError` to `ShadForm` to set a forced error text for a form field.

## 0.38.3

- **FEAT**: Add `maintainState` to `ShadTabs` to control whether to maintain the state of the tabs when switching between them. Defaults to `true`.
- **FEAT**: Add `canRequestFocus` to `ShadButton`.
- **FIX**: Unselected `ShadTab` which was focusable.

## 0.38.2

- **FEAT**: Add `searchFocusNode` to `ShadSelect` and `ShadSelectFormField` to provide a custom focus node for the search input.
- **FEAT**: Add `onSearchSubmitted` to `ShadSelect` and `ShadSelectFormField` to handle the submission of the search input (e.g., when the user presses the Enter key).
- **FIX**: `ShadInput` crash when removing the external `focusNode`.

## 0.38.1

- **FIX**: Fix ShadTable doesn't support RTL (thanks to @DMouayad).
- **FIX**: ShadToast & ShadSonner doesn't react to text direction change (thanks to @DMouayad).
- **FIX**: ShadSheet crash when tap outside the sheet (thanks to @pro100andrey).
- **FIX**: Feat: direction-aware dialog and toast close buttons (thanks to @DMouayad).
- **FIX**: ShadDialog - scrolling doesn’t work when constraints are set (thanks to @pro100andrey).

## 0.38.0

- **BREAKING CHANGE**: `ShadTabs.expandContent` has been removed and added to `ShadTab.expandContent` to allow expanding only specific tabs.

## 0.37.4

- **FIX**: Export `Effect` from `flutter_animate` as `AnimateEffect` to avoid name conflicts.
- **FIX**: Export `TextDirection` from `intl` as `IntlTextDirection` to avoid name conflicts.

## 0.37.3

- **FIX**: `ShadSelect` not updating the controller when the form field value changes.
- **FIX**: Remove `initialValues` from `ShadSelectMultipleFormField`, use `controller` instead.
- **FIX**: `ShadSelect.withSearch` keyboard shortcuts closing the popover when the search input is focused.

## 0.37.2

- **FEAT**: Add `backgroundColor`, `selectedBackgroundColor`, `textStyle` and `selectedTextStyle` to `ShadOptionTheme` and `ShadOption`, to customize the background color and text style of `ShadOption` (thanks to @9dan).

## 0.37.1

- **FIX**: Test fails due to pending Timer when using `Animate` and `Duration.zero`, which has been replaced with `ShadAnimate`.
- **FEAT**: Add `ShadThemeData.merge` and `ShadTheme.merge` methods to easily merge two themes together. This is useful when you want to override only a few properties of the theme for a subtree of the widget tree.

## 0.37.0

- **FEAT**: Add `tabsGap` and `tabBarAlignment` to `ShadTabs` in order to customize the gaps between tabs and the alignment of the tab bar (thanks to @9dan).
- **FIX**: Fix the resulting TextStyle applied to ShadTab (thanks to @9dan).
- **FIX**: Fix the resulting decoration applied to ShadTab (thanks to @9dan).
- **REFACTOR**: Before all text styles from `ShadTextTheme` had a color applied and `inherited` set to `false`, this prevented customizing the text styles easily. Now all text styles have `inherit` set to `true` and no color applied, so they can be customized more easily (thanks to @9dan)
- **FEAT**: Expose `TextStyle.fallback` method to easily set a fallback property to a TextStyle if it is null; for example, `textStyle.fallback(color: Colors.red)` will set the color to red if it is null, and will keep the original color if it is not null (thanks to @9dan).
- **FIX**: `ShadOption.selectedIcon` was always visible, even if the option was not selected (thanks to @DMouayad).
- **FEAT**: Allow custom exit transition duration in `showShadDialog` (thanks to @DMouayad).
- **FEAT**: Add `showHours`, `showMinutes` and `showSeconds` to `ShadTimePicker` and `ShadTimePickerFormField` to customize which fields are shown.

## 0.36.1

- **FIX**: Expose `ShadButtonSizesTheme`.
- **FEAT**: Add `textStyle` to `ShadButton` and `ShadButtonTheme` to customize the text style of the button.

## 0.36.0

- **BREAKING CHANGE**: Remove `iconData` from `ShadAlert`, use `icon` instead.
- **FEAT**: Add `iconSize` to `ShadAlert` and `ShadAlertTheme`, fallbacks to `16` from inherited `IconTheme`.

## 0.35.1

- **FIX**: The `lerp` method of themes was overriding null double values with 0.
- **FIX**: Replaced `Border` with `ShadBorder` because `Border.merge` from Flutter is a mess (sums widths of a and b).

## 0.35.0

- **BREAKING CHANGE**: The `mergeWith` method has been renamed into `merge` and the `merge` boolean has been renamed into `canMerge` (ShadThemes).
- **CHORE**: The theme generation has been automated by using the [theme_extensions_builder](https://pub.dev/packages/theme_extensions_builder) package (thanks to @pro100andrey).

## 0.34.0

- **FEAT**: Add `leading`, `trailing`, `top` and `bottom` parameters to `ShadAlert` to add widgets before, after, above or below the main content of the alert.

## 0.33.1

- **FIX**: `ShadSelect` always scrolling to the selected option when opening the popover which can now be disabled with `ensureSelectedVisible: false`.
- **CHORE**: Remove `required` from `onSearchChanged` in `ShadSelect` and `ShadSelectFormField` to make it optional, as it is not required when a custom `search` widget is provided.

## 0.33.0

- **FEAT**: Allow extending `ShadTextTheme` with custom text styles through the `custom` parameter. [See docs](https://mariuti.com/flutter-shadcn-ui/typography#extend-with-custom-styles).
- **FEAT**: Allow extending `ShadColorScheme` with custom colors through the `custom` parameter. [See docs](https://mariuti.com/flutter-shadcn-ui/theme/data/#extend-with-custom-colors).

## 0.32.2

- **FIX**: `ShadTooltip` not showing on hover.

## 0.32.1

- **FIX**: `ShadToast` constraints were not being used.
- **FIX**: `ShadToast` text direction was not taken from theme.
- **FEAT**: Add `mainAxisSize` and `mainAxisAlignment` to `ShadToast` and `ShadToastTheme`, defaults to `MainAxisSize.max` and `MainAxisAlignment.spaceBetween`.

## 0.32.0

- **REFACTOR**: Now all components are material-free. The only exception is `ShadApp` which provides platform adaptive routing and scroll behavior.

## 0.31.9

- **FIX**: `ShadSelect` not reacting to the controller and rebuilding `selectedOptionBuilder`.
- **FIX**: `ShadSelectFormField` and `ShadSelectMultipleFormField` not resetting the value on form reset.

## 0.31.8

- **FEAT**: Add support for keyboard navigation in `ShadCalendar` (thanks to @pedromassango).

## 0.31.7

- **FEAT**: Add `controller` to `ShadRadioGroup` to manually control the selected value.

## 0.31.6

- **FIX**: `ShadSwitch` on RTL direction.

## 0.31.5

- **FEAT**: Add `useSafeArea` to `ShadDialog` and `ShadSheet` to wrap the content with a `SafeArea`. Defaults to `true`.

## 0.31.4

- **FIX**: `closeOnTapOutside` of `ShadDatePicker` which wasn't passed to `ShadPopover`.

## 0.31.3

- **FIX**: Convert all `EdgeInsets` to `EdgeInsetsGeometry` to better support RTL and fix many components.

## 0.31.2

- **FEAT**: Add `ShadAccordionController` to manually control the open/close state of the `ShadAccordionItem`s.
- **FEAT**: Toggle `ShadAccordionItem` by pressing `Space` (before it worked only with `Enter`) when the header is focused.

## 0.31.1

- **FEAT**: Add `side` to `ShadSheetTheme` to set the default side of the sheet from the theme.

## 0.31.0

- **FEAT**: Modify the `ShadTooltip` component and its hover strategies to work on mobile on tap without a long press.
- **FEAT**: Add `ShadHoverStrategy.onTapOutside` to trigger unhover when tapping outside the widget.
- **FEAT**: Add `ShadHoverStrategy.onTap` to trigger hover/unhover when tapping inside the widget.
- **FEAT**: Now if an hover strategy is present in both `hoverStrategies.hover` and `hoverStrategies.unhover`, the hover will be toggled.

## 0.30.5

- **FIX**: change `ShadSeparator.margin` type to `EdgeInsetsGeometry`

## 0.30.4

- **FIX**: `ShadTextareaFormField` initial value assert due to controller being used internally.

## 0.30.3

- **FIX**: `onChanged` of `ShadInputFormField` and `ShadTextareaFormField` fired twice for any change.

## 0.30.2

- **FIX**: Expose `ShadDefaultKeyboardToolbarTheme`.

## 0.30.1+1

- **CHORE**: Remove useless import.

## 0.30.1

- **FIX**: Fix `ShadResizable` on RTL (for real this time).
- **CHORE**: Bump min Flutter SDK version to `3.35.0` to support `FormField.onReset` and `Brightness` from `'package:flutter/widgets.dart'`

## 0.30.0

- **FEAT**: Add `ShadKeyboardToolbar` and `ShadDefaultKeyboardToolbar` components to show a toolbar above the keyboard. Add `keyboardToolbarBuilder` to `ShadInput`, `ShadInputFormField`, `ShadTextArea`, `ShadTextAreaFormField`, `ShadInputOTP`, `ShadInputOTPFormField` to easily add a keyboard toolbar to these components.

## 0.29.4

- **FIX**: Fix `ShadTextTheme.copyWith` was always overwriting custom font with default `Geist` font. [#425]

## 0.29.3

- **FIX**: Ensure `ShadForm.onChanged` is called for both standard `Form` fields and `ShadFormField` widgets.
- **FIX**: Add missing `forceErrorText` parameter to `ShadFormField` widgets.

## 0.29.2

- **FIX**: Fix `ShadResizable` on RTL. Remove useless `textDirection` parameter from `ShadResizable` and `ShadResizableTheme`.

## 0.29.1

- **FIX**: Add missing `alignment` parameter to `ShadInput`, `ShadInputFormField`, `ShadTextArea` and `ShadTextAreaFormField`.

## 0.29.0

- **FIX**: Add missing popover closing animation (thanks to @DMouayad).

## 0.28.8

- **CHORE**: Resolve lint issues.

## 0.28.7

- **FIX**: Updated `ShadPopover` filter logic to use effectiveFilter instead of widget.filter.

## 0.28.6

- **REFACTOR**: Add `cursor*` customizations through theme (thanks to @GuillaumeMCK).

## 0.28.5

- **FIX**: `ShadCalendar` back and forward buttons on RTL (thanks to @HarithHaroon).

## 0.28.4

- **FEAT**: Add `cursorColor` to `ShadInput` (thanks to @GuillaumeMCK).
- **FIX**: Use `AlignmentGeometry` instead of `Alignment` inside `ShadInput`, `ShadTextarea` and their form fields (thanks to @omaralmgerbie)

## 0.28.3

- **FIX**: pass `backgroundColor` to `ShadAppBuilder` (thanks to @GuillaumeMCK)

## 0.28.2

- **FIX**: `ShadDialog` and `ShadSheet` now use `SafeArea` to prevent the content from being cut off by the system UI.

## 0.28.1

- **FIX**: Add `clearValueOnUnregister` to `ShadForm` (defaults to `false`) to prevent clearing a form field's value from the form state when the field is unregistered (aka disposed).
- **FIX**: `ShadPopover` not closing when pressing ESC (thanks to @DMouayad)

## 0.28.0

- **REFACTOR**: Update `ShadCalendar` `yearSelectorMinWidth` from `100` to `64` and `monthSelectorMinWidth` from `120` to `64`.
- **REFACTOR**: Update `ShadCalendar` position of dropdown, which is now centered in the header.
- **REFACTOR**: Add `dropdownFormatMonth` and `dropdownFormatYear` to `ShadCalendar`.
- **FIX**: Center the placeholder in `ShadAvatar`.
- **DOCS**: Fix missing `MainAxisSize.min` in `ShadCard` notification example.
- **DOCS**: Adjust sheet docs example, with some spacing between buttons.
- **FIX**: Fix the hit test behavior of `ShadContextMenuRegion`.
- **FEAT**: Expose `hitTestBehavior` from `ShadContextMenuRegion`, defaults to `HitTestBehavior.opaque` (thanks to @NonymousMorlock).
- **REFACTOR**: Set default text align of `ShadTooltip` to `null` instead of `TextAlign.center`.

## 0.27.4

- **FIX**: `ShadIconButton` icon size property isn't applied (thanks to @TahaTesser).

## 0.27.3

- **FIX**: `ShadCalendar` `initialMonth` update when the user did not interact with the month selector yet.
- **DOCS**: Fix typo in button code snippet (thanks to @piedcipher).

## 0.27.2

- **FIX**: `ShadAccordion` title overflow when the title is too long (thanks to @monteiz).
- **FIX**: `ShadContextMenuItem` hover background color.
- **CHORE**: Bump the minimum Flutter version to `3.32.0` to support the `RoundedSuperellipseBorder`.

## 0.27.1

- **FEAT**: Add `ShadRoundedSuperellipseBorder` to support the rounded superellipse border style as the primary border of any widget that uses `ShadDecoration`.

## 0.27.0

- **BREAKING CHANGE**: The secondary border of `ShadDecoration` now is drawn outward of the widget, without consuming any extra space. This change affects all components that are focusable.
- **FEAT**: Add `offset` to `ShadBorder` to set the offset between the widget and the outward secondary border.
- **REFACTOR**: Remove all deprecated parameters across the whole package, including `orderPolicy`, `ShadApp.material`, `ShadApp.cupertino` and so on.
- **REFACTOR**: Update the default `anchor` of `ShadSelect`, `ShadTooltip` and `ShadPopover` from `ShadAnchorAuto()` to `ShadAnchorAuto(offset: Offset(0, 4))`.
- **REFACTOR**: Add `checkboxPadding` to `ShadCheckbox`, `ShadCheckboxTheme` and `ShadCheckboxFormField`, defaults to `EdgeInsets.only(top: 1)`.
- **REFACTOR**: Add `radioPadding` to `ShadRadio` and `ShadRadioTheme`, defaults to `EdgeInsets.only(top: 1)`.
- **FIX**: Background color of pages for pure `ShadApp` if no `Scaffold` is used, by adding a new `backgroundColor` parameter to `ShadApp` and `ShadAppBuilder`.
- **FEAT**: Add `actionsGap` to `ShadDialog`, defaults to `8`.
- **REFACTOR**: Update `ShadTimePickerTheme` parameters: `spacing` changed from `0` to `8`, `runSpacing` changed from `0` to `4`, `gap` changed from `2` to `4`, `fieldWidth` changed from `58` to `48`, `periodHeight` changed from `50` to `42`.
- **FIX**: Lookup of correct `ShadTextareaTheme` when retrieving the `scrollbarPadding`.
- **REFACTOR**: Update `ShadCalendarTheme.dayButtonDecoration.secondaryFocusedBorder` to use a new offset and 50% opacity for improved visibility.
- **REFACTOR**: The `ShadInputOTPTheme.padding` changed from `EdgeInsets.symmetric(vertical: 4)` to `null`.
- **REFACTOR**: Change `ShadInputOTPTheme.padding` from `EdgeInsets.symmetric(vertical: 4)` to `null`.
- **REFACTOR**: Automatically select the focused `ShadTab` to prevent secondary border collisions, matching original shadcn keyboard navigation behavior.
- **REFACTOR**: Change `ShadCalendarTheme.monthSelectorMinWidth` from `130` to `120`.
- **REFACTOR**: The `ShadCalendar.yearSelector` and `ShadCalendar.monthSelector` now use a secondary focused border with 50% opacity to match other parts.
- **REFACTOR**: Update `ShadSelect` with presets example by adding padding.
- **REFACTOR**: Remove secondary border removal from `ShadInput` example with trailing icon.
- **REFACTOR**: Update `ShadMenubar.anchor.offset` from `Offset(-8, 8)` to `Offset(-4, 8)`.
- **REFACTOR**: Update `ShadPopover` example by adding a gap between input fields.
- **FIX**: `ShadSelectController` now has a `Set` instead of a `List` to prevent duplicates in the selected options, this change has been applied to `ShadSelect.initialValues` and `ShadSelectFormField` as well.

## 0.26.5

- **CHORE**: Update lower bound dependency versions.

## 0.26.4

- **CHORE**: Relax dependencies, previous versions were too strict and have been retracted.

## 0.26.3

- **CHORE**: Bump the min flutter version to `3.32.0`.

## 0.26.2

- **FIX**: Add `supportedDevices` to `ShadContextMenuRegion` to decide which devices trigger the context menu (thanks to @MousyBusiness).

## 0.26.1

- **CHORE**: Update `intl` dependency to `^0.20.2` (thanks to @jg-l)
- **CHORE**: Update all other dependencies to the latest versions.

## 0.26.0

- **BREAKING CHANGE**: Update the `appBuilder` of the `ShadApp` by removing the `ThemeData` parameter.
- **REFACTOR**: Deprecate `ShadApp.material`, `ShadApp.materialRouter`, `ShadApp.cupertino` and `ShadApp.cupertinoRouter`. Use `ShadApp.custom` instead.

## 0.25.1

- **FIX**: The scrollbar of the `ShadTextarea` component has been fixed, added `scrollbarPadding` to `ShadTextareaTheme` and `ShadInputTheme`.
- **FIX**: Focus of `ShadTextarea` on resize.

## 0.25.0

- **CHORE**: Bump dependency versions (thanks to @mayapaw).
- **FEAT**: Add `ShadTextarea` and `ShadTextareaFormField` components (thanks to @dalroy44).
- **FIX**: `ShadSelectFormField` initial value from `ShadForm` not working.

## 0.24.0

- **FEAT**: Add `Sonner` component.

## 0.23.4

- **FIX**: `ShadSelectFormField` and `ShadSelectMultipleFormField` controller not updating the parent `ShadForm`.

## 0.23.3

- **FIX**: `ShadInput` `onPressedOutside` when tapping on another `ShadInput`.
- **FEAT**: Add `groupId` to `ShadInput` and `ShadInputFormField`, defaults to `UniqueKey` instead of `EditableText`.

## 0.23.2

- **FEAT**: Add `copyWith` method to `ShadColorScheme` (thanks to @Luckey-Elijah).

## 0.23.1

- **FIX**: `ShadResizable` divider alignments when `dividerSize` is overriden.

## 0.23.0

- **FIX**: Expose `ShadMouseCursorProvider`.
- **FIX**: `ShadMenubar` anchor.
- **FIX**: `ShadBadge` should not enter the gesture arena if the `onPressed` callback is not provided.
- **FEAT**: Add `cursor` to `ShadBadge`, defaults to `SystemMouseCursors.click` if `onPressed` is provided.
- **BREAKING CHANGE**: Refactor `ShadAnchorAuto` to make it more powerful, removed `verticalOffset` and `preferBelow` in favor of `offset`, `followerAnchor` and `targetAnchor`. Now every component uses it by default.

## 0.22.5

- **FIX**: `ShadGestureDetector` global coordinates when using multiple `Navigator`s.

## 0.22.4

- **FIX**: Pass `themeMode` to `MaterialApp` (thanks to @mubareksd).
- **FIX**: Add `focusNode` to `ShadInputFormField`.

## 0.22.3

- **FIX**: `ShadTooltip` exit animation, add `duration` and `reverseDuration` to it.
- **FIX**: `ShadMenubar` no longer steals the focus.
- **FIX**: `ShadButton` stealing focus when pressed.
- **FEAT**: Add `stylusHandwritingEnabled` to `ShadInput`.

## 0.22.2

- **FIX**: Add `constraints` to `ShadInput` and `ShadInputFormField`, by default the min height is calculated based on the `style` and `placeholderStyle`.
- **FIX**: `ShadInput` style and placeholder style which are now merged instead of replaced.
- **FIX** `ShadMenubar` wrong padding used for the context menu.
- **CHORE**: Set min flutter version to `3.29.0` (thanks to @qk7b)

## 0.22.1

- **FIX**: `ShadInput` icon color.

## 0.22.0

- **FEAT**: Add `ShadMenubar` component.
- **REFACTOR**: Deprecate `ShadDivider` and `ShadDividerTheme`, use `ShadSeparator` and `ShadSeparatorTheme` instead.
- **FEAT**: Add `onTapInside`, `onTapOutside`, `onTapUpInside` and `onTapUpOutside` to `ShadContextMenu`.

## 0.21.0

- **FEAT**: Add `ShadDivider` component (thanks to @Luckey-Elijah)
- **FIX**: Pass `buttonDecoration` to `ShadButton` inside `ShadDatePicker` (thanks to @plusema86)
- **CHORE**: Add comments to all components + test many of them

## 0.20.3

- **FIX**: Validation mode on form field reset (thanks to @Mayb3Nots)

## 0.20.2

- **REFACTOR**: Deprecate `ShadTab.icon`, use `ShadTab.leading` instead. Add `trailing`.
- **FIX**: Disable scroll inside `ShadCalendar`

## 0.20.1

- **REFACTOR**: Set `debugShowCheckedModeBanner` to `false` by default in `ShadApp`.
- **FIX** Expose `ShadInputOTPTheme`.

## 0.20.0

- **FEAT**: Add `ShadIconButton` component.
- **REFACTOR**: Deprecated `ShadButton.icon`, use `ShadIconButton` for a button with just an icon and `ShadButton.leading` for a button with an icon and a text.
- **REFACTOR**: Deprecate `orderPolicy`, use `leading` and `trailing` in the component.
- **REFACTOR**: Deprecate `prefix` and `suffix` in `ShadInput`, use `leading` and `trailing` instead.
- **REFACTOR** Deprecate `searchInputPrefix` in `ShadSelect`, use `searchInputLeading` instead.

## 0.19.3

- **FIX**: Make `selectedOptionBuilder` required in `ShadSelect` (thanks to @muradab).
- **FIX**: Add `optionsBuilder` to `ShadSelect` and its form fields where it was missing.

## 0.19.2

- **FIX**: Add constraints to `ShadCard` child.

## 0.19.1

- **REFACTOR**: Rename `materialTextTheme` into `applyGoogleFontToTextTheme`.
- **FEAT**: Allow accessing the `ShadTheme` with the context, in the `materialThemeBuilder` and `appBuilder`.

## 0.19.0

- **FIX**: `ShadInput` `readOnly` not updating.
- **BREAKING CHANGE**: Rename `ShadSelect` and form fields `controller` to `popoverController`.
- **FEAT**: Add `controller` to `ShadSelect` and form fields, to control the selected values.
- **FIX**: Improve the `ShadResizable` controller handling and simplify the logic to resize the panels.
- **FIX**: `ShadResizable` handle position with `Axis.vertical`.
- **BREAKING CHANGE**: Now `ShadResizable` requires an `id`, to be able to handle when a panel is removed/added from the widget tree correctly.
- **CHORE**: Correctly set the `theme` or `darkTheme` to the internal `MaterialApp`.

## 0.18.7

- **FIX**: `ShadApp` dark theme behavior now is the same as Material. The dark theme is applied only if you provide a `darkTheme` and the user theme mode is dark

## 0.18.6

- **FIX**: `ShadTimePicker` controller not being used correctly when the component is initialized. Now each field allows a single digit instead of two.

## 0.18.5

- **FIX**: `ShadCalendar` forward button icon color.
- **CHORE**: Bump the version of `universal_image` (thanks to @brunosemfio).

## 0.18.4

- **FIX**: `ShadDatePicker` popover closes on caption selection.
- **CHORE**: Add `onNavigationNotification` to `ShadApp` (thanks to @mllrr96)
- **FIX**: `ShadDatePicker` crash when caption layout is different from label, due to misleading `Locale` type passed to `DateFormat`, thanks `dynamic` for these amazing errors.

## 0.18.3

- **FIX**: Improve `ShadAvatar` (thanks to @mickey35vn).
- **FIX**: Locale not handled in `ShadCalendar` and `ShadDatePicker`.
- **REFACTOR**: Remove `optionsOrderPolicy` from `ShadSelectTheme` and move it to `ShadOptionTheme` with the name `orderPolicy`.

## 0.18.2

- **FIX**: `InputOTP` component with RTL directionality.

## 0.18.1

- **FIX**: Set `ShadCard` clipBehavior to `Clip.antialias`, add `clipBehavior` to `ShadCard` and `ShadCardTheme`.
- **FIX**: Use `selectedDecoration` in `ShadTabs` (thanks to @thisisamank)
- **FEAT**: Add colorSelector to the ShadcnUI docs (thanks to @0xharkirat)
- **FEAT**: Add `hourLabel`, `minuteLabel`, `secondLabel`, `periodLabel`, `hourPlaceholder`, `minutePlaceholder`, `secondPlaceholder` and `periodPlaceholder` to `ShadTimePickerTheme`.

## 0.18.0

- **BREAKING CHANGE**: Remove `applyIconColorFilter` from `ShadButton`.
- **BREAKING CHANGE**: Remove `ShadImage` component. Prefer using the `Icon` widget for `IconData`, the `Image` widget for normal images, and `SvgPicture` (from the [flutter_svg package](https://pub.dev/packages/flutter_svg) for SVG images. If you want a fallback, use `UniversalImage`.
- **BREAKING CHANGE**: Rename `iconSrc` in `iconData` around components.
- **FIX**: `TimePickerFormField` initial value.

## 0.17.6

- **FIX**: Fix the iconSize of `ShadButton`, add `iconSize` to `ShadButton`.

## 0.17.5

- **FEAT**: New `OrderPolicy`, `LinearOrderPolicy`, `ReverseOrderPolicy` and `CustomOrderPolicy` to update the order policy of the items in a list, this can be very useful to arrange the order of the parts of the shadcn components.
- **FEAT**: Add `orderPolicy` to `ShadOption`, `ShadAlert`, `ShadButton`, `ShadCheckbox`, `ShadCheckboxFormField`, `ShadDatePicker`, `ShadDatePickerFormField`, `ShadDateRangePickerFormField`, `ShadRadio`, `ShadSwitch`, `ShadSwitchFormField`, `ShadToast`.
- **FEAT**: Add `expands` to `ShadButton`, defaults to false. Use it if you want the button's child to expand to fill the available space.

## 0.17.4

- **FIX** `ShadTabs` onChanged runtime exception due to misleading type

## 0.17.3

- **FIX**: `ShadTable` protect `onExit` from setting value after dispose (thanks to @jezell)

## 0.17.2

- **FIX**: Add `allowDeselection` to `ShadCalendar.range`
- **CHORE**: Update dependencies

## 0.17.1

- **FIX**: `ShadInputOTP` text alignment and padding
- **FEAT**: Add `textInputAction` to `ShadInputOTPSlot`

## 0.17.0

- **FEAT**: Add `ShadInputOTP` and `ShadInputOTPFormField` components.
- **BREAKING CHANGE**: The `ShadBorder` no longer has default values, if you want to see the border rendered provide a color and a width greater than 0. This fixes the merge of material borders.
- **FIX**: `ShadTabs` border radius.
- **FIX**: `ShadSlider` focused thumb.
- **FIX**: `ShadResizable` resize when Directionality is RTL.
- **FIX**: Update the `destructive` color on dark mode to be more visible.
- **FIX**: Make inherited widget lookup untyped

## 0.16.3

- **FIX**: `showCursor` default value in `ShadInputFormField`

## 0.16.2

- **FIX**: `ShadTabs` and `ShadResizable` lerp
- **FIX**: `ShadTabs` focused border color in dark mode

## 0.16.1

- **FEAT**: Add parameters to `ShadFocusable`.

## 0.16.0

- **FEAT**: New `ShadTimePicker` and `ShadTimePickerFormField` components.
- **FIX**: `maxLength`, `maxLengthEnforcement` and `showCursor` not working on `ShadInput`
- **FIX**: `ShadCalendar` range day button text style when `disableSecondaryBorder` is `true`.
- **CHORE**: Set minimum Flutter version to `3.24.0`
- **CHORE**: Remove `trackColor` from `ShadSwitch` (thanks to @RaghavTheGreat)
- **FIX**: `ShadSlider` `onChanged` called on every controller update (thanks to @helightdev).

## 0.15.3

- **FIX**: `ShadDialog` and `ShadSheet` children constraints.
- **CHORE**: Replace `flutter_svg_plus` dependency with `flutter_svg` and `vector_graphics_plus` with `vector_graphics`.

## 0.15.2

- **FIX**: `ShadDialog` and `ShadSheet` children constraints.

## 0.15.1

- **FIX**: Decoration merge

## 0.15.0

- **FEAT**: New `ShadDatePicker` component.
- **FEAT**: Add `allowDeselection` property to `ShadCalendar`.
- **FIX**: `ShadSelect` crash when using `optionsBuilder`.
- **FEAT**: Add `itemCount` and `shrinkWrap` to `ShadSelect` and `ShadSelectFormField`.

## 0.14.1

- **FIX**: `ShadApp` scroll behavior.

## 0.14.0

- **BREAKING CHANGE**: Remove `onChangedNullable` from `ShadSelect` and `ShadSelectFormField`. Now the `onChanged` callback will be called with `null` when the user deselects an option if `allowDeselection` is set to `true`. (thanks to @moshOntong-IT)
- **FEAT**: Add click mouse cursor to `ShadTable` when `onRowTap` or `onColumnTap` is provided.

## 0.13.5

- **FIX**: Fix `ShadSelect` initial values on widget creation.

## 0.13.4+1

- **CHORE**: Update svg dependencies

## 0.13.4

- **CHORE**: Update svg dependencies

## 0.13.3

- **FEAT**: Add `ShadApp.custom` for custom _WidgetsApp_ implementation.

## 0.13.2

- **CHORE**: Use forked `flutter_svg` and `vector_graphics` packages.

## 0.13.1

- **CHORE**: Update `ShadImage` import due to WASM.

## 0.13.0

- **FEAT**: New `ShadCalendar` component with the `single`, `multiple` and `range` variants.

## 0.12.0

- **FEAT**: Add `axis`, `spacing`, `runSpacing`, `alignment`, `runAlignment`, `crossAxisAlignment` and `crossAxisAlignment` to `ShadRadioGroup` and `ShadRadioGroupFormField`.

## 0.11.1

- **FEAT**: Add `headers` to `ShadImage` to allow custom headers in the network requests.

## 0.11.0

- **FEAT**: Add `ShadSelect.multiple`, `ShadSelect.multipleWithSearch`, `ShadSelectMultipleFormField` and `ShadSelectMultipleFormField.withSearch` constructors.
- **FEAT**: Add `onChangedNullable` to `ShadSelect` and `ShadSelectFormField`, to allow the deselection of an option.
- Improve the `ShadSelect` focus behavior.
- Improve size of `ShadSelect` options to fit the available space.

## 0.10.0

- **BREAKING CHANGE**: Rename `children` parameter of `ShadContextMenu` and `ShadContextMenuRegion` into `items`.

## 0.9.8

- Improve the `ShadContextMenu` right click behavior on Web.

## 0.9.7

- Remove kind event from `ShadMouseArea`

## 0.9.6

- Fix: the browser context menu has been enabled again, and deactivated only for the `ShadContextMenu` component.

## 0.9.5

- Add text selection toolbar to `ShadInput` (thanks to @moshOntong-IT).

## 0.9.4

- Add gestures recognizers to `ShadTable` for rows and columns.

## 0.9.3

- Fix `ShadSelectFormField` focus when `readOnly` is true.

## 0.9.2

- Add `gap` to `ShadInput` and `ShadInputFormField` (thanks to @moshOntong-IT).

## 0.9.1

- Fix native context menu by disabling it on Web.
- Add `controller` to `ShadContextMenu`.
- Add `onLongPress` to `ShadContextMenuRegion`, defaults to `true` on mobile.

## 0.9.0

- New `ShadContextMenu` component.
- Add `groupId` to `ShadPopover`, to determine if the tap is inside the popover or not.
- Add `onFocusChange` to `ShadFocusable` and `ShadButton`.
- Add `onSecondaryTap` to `ShadButton`.

## 0.8.1

- Fix `ShadTabs` not updating the controller when the value changes.

## 0.8.0

- **BREAKING CHANGE**: Refactor `ShadResizablePanelGroup` in order to react to window resize correctly. The sizes have been normalized. You don't need to provide anymore a pixel size, but a value between 0 and 1 which indicates the percentage of the available space.
- Add `onChanged` to `ShadTabs`.
- Add `onSecondaryTap` to `ShadGestureDetector` and `ShadButton`.
- Fix `maxWidth` missing in `ShadSelectForlField`.

## 0.7.3

- Add `header` and `footer` to `ShadSelect` and `ShadSelectFormField`.
- Add `mainAxisAlignment` and `crossAxisAlignment` to `ShadAlert`.
- Fix unintentional disposal of `controller` in `ShadSelect`.
- Remove assert about `icon` and `iconSrc` in `ShadAlert`, you can avoid using an icon now.
- Fix height of Sheet.

## 0.7.2

- Add `controller` parameter to `ShadSelect` and `ShadSelectFormField`.

## 0.7.1

- Fix performance of `ShadSelect` with the new `optionsBuilder` parameter for a large number of options.
- Fix keyboard appearance of `ShadInput` (thanks to @hieupm2096).
- Add `onPressed` to `ShadBadge`.
- Rename button `text` parameter into `child`.
- Rename dialog `content` parameter into `child`.
- Rename sheet `content` parameter into `child`.
- Rename tab `text` parameter into `child`.

## 0.7.0

- Rename Tabs `defaultValue` parameter into `value`.
- Rename Card `content` parameter into `child`.
- Rename Badge `text` parameter into `child`.
- Rename Input `onTap` parameter into `onPressed`.
- Rename AccordionItem `content` parameter into `child`.
- Add `filter` to Select and Popover in order to blur the background when the popover is open.
- Pass `errorText` to `error` build of Form Fields.
- Add `gap` to Buttons, default to `8`.
- Update type of `src` parameter of Avatar
- Add `Alert.raw` constructor
- Add `Dialog.raw` constructor
- Add `Select.raw` and `SelectFormField.raw` constructors
- Add `TableCell.raw` constructor
- Add `draggable` to Sheet to make it draggable, it works on every side.
- Add `ThemeVariant` to handle the default theme variant, and the one without the secondary border.

## 0.6.5

- Add `textDirection` to `ShadButton`

## 0.6.4

- Make `content` of `ShadTab` optional
- Add `TextSelectionTheme` using shadcn colors
- Add `crossAxisAlignment` to `ShadCheckbox`
- Fix `ShadSelect` popover padding

## 0.6.3

- Fix `FormField`s label not getting the correct style.
- Update the `Popover` animation duration to be faster, the same applies to the `Select` component.
- Remove unused `waitDuration` and `showDuration` from `Popover`.
- Add `effects` and `shadows` to `Select` and `SelectTheme`.

## 0.6.2

- Fix form field error border decoration not working
- Add `ShadAutovalidateMode` to `ShadForm`, with the new `alwaysAfterFirstValidation` mode (the new default)
- Fix: apply Google Font to Material text theme

## 0.6.1

- Remove `ShadButtonSize.icon`. Now by default, when the `icon` is provided and the `text` is not, the button will use the `icon` size.

## 0.6.0

- Add `ShadTabs` component
- Add `ShadColorScheme.fromName` to easily create a color scheme from a name (String)
- Add `package` to `ShadImage` (thanks to @farhanfadila1717)
- Fix `decoration` of form fields
- Fix selection controls of `ShadInput`

## 0.5.7

- Renamed the breakpoints
- Add `context.breakpoint` extension

## 0.5.6

- Fix mismatch of `childAlignment` and `overlayAlignment` in `ShadPortal`
- Remove top padding of `ShadPopover`
- Set default values to `ShadAnchor` and `ShadAnchorAuto`

## 0.5.5

- Remove `inputDecoration` from form fields.
- Fix `ShadApp` default dark theme.

## 0.5.4

- Fix double padding on form fields.

## 0.5.3

- Update dependencies
- Removed deprecated parameters `checkerboard...` from `ShadApp`

## 0.5.2

- Fix `onTap` not working in `ShadInput` and `ShadInputFormField`

## 0.5.1

- Fix `ShadInputFormField` which disposed the controller being passed to it.
- Add `scrollable` and `scrollPadding` to `ShadDialog` and `ShadSheet`. By default, the dialogs and sheets are scrollable and the viewInsets are the default scroll padding.

## 0.5.0

- Add the `ShadSelect.withSearch` constructor to easily add a search input to the select component.

## 0.4.7

- Add `maintainState` to `ShadAccordion` to keep the child in the tree even if the item is closed, defaults to `false`.
- Update `ShadAccordion` to use `effects` instead of `transitionBuilder`.
- Remove `rive` dependency and Rive support in `ShadImage` due to many issues with the package.
- Remove `colorScheme` from `ShadTextTheme`. Now the colors will be automatically derived, unless specified.
- Fix popover position in `ShadSelect` component.
- Refactor `ShadDecoration` to easily change the default borders and add new decoration properties to it. Some properties have been moved from the components to the `decoration` of the component.
- Fix `ShadTable` row indexes when using an `headerBuilder` (thanks to @Kyziq).

## 0.4.6

- Update depencencies versions
- Remove `ShadSameWidthColumn` component
- Remove boxy dependency
- Make components keyboard accessible

## 0.4.5

- Remove `placeholderStyle` and `placeholderAlignment` from `ShadDecoration` and move to `ShadInput` and `ShadInputFormField`
- Add `suffix` and `prefix` to `ShadInput` and `ShadInputFormField`

## 0.4.4

- Add `horizontalScrollPhysics` and `verticalScrollPhysics` to `ShadTable`
- Add `mainAxisAlignment` and `crossAxisAlignment` to `ShadButton`
- Fix `ShadDialog` content adding default text style
- Remove popover asserts and ignore operation if already opened/closed.
- Add `longPressDuration` to `ShadGestureDetector`
- Add `hoverStrategies` to ShadButtonTheme's
- Fix use `strutStyle` in `ShadInput`
- Add `backgroundColor` to `ShadInput` and `ShadInputFormField` (thanks to @Dredayduncan)
- Remove `inputDecoration` from `ShadInput`
- Put `placeholder` on top of `ShadInput`
- Fix text style alignment

## 0.4.3

- Fix `ShadResizable` divider position

## 0.4.2

- Add `ShadGestureDetector` with hover strategies for touchscreens.
- Add `ShadTooltipController` to `ShadTooltip`.
- Increase the divider size in the `ShadResizable` component.

## 0.4.1

- Expose `ShadResizableTheme`.

## 0.4.0

- Add `ShadResizable` component

## 0.3.3

- Improve pub dev score

## 0.3.2

- Fix `preferBelow` default value for `ShadSelect` and `ShadPopover`

## 0.3.1

- Add `ShadAnchorAuto` to `ShadPortal`, to automatically adjust the position of the overlay. This applies to all components that use `ShadPortal`, like `ShadSelect`, `ShadTooltip`, `ShadPopover`.

## 0.3.0

- Add `ShadTable` component
- Improved `ShadInput` placeholder alignment

## 0.2.6

- Fix buttons state not updated correctly
- Remove `ShadAssets` in favor of `LucideIcons`

## 0.2.5

- Add `width` and `height` to `ShadCard`
- Add `leading` and `trailing` to `ShadCard`

## 0.2.4

- Add workaround for google_fonts issue about font weights. see <https://github.com/material-foundation/flutter-packages/issues/35>
- Make `from` of `ShadTextTheme.fromGoogleFont` unnamed.

## 0.2.3

- Expose `ShadTextTheme`
- Fix `ShadTextTheme` to add ability to change font family
- Add `materialThemeBuilder` to default `ShadApp`
- Add `ShadTextTheme.fromGoogleFont` to use a Google Font

## 0.2.2

- Fix lerp of `ShadDecoration` and `ShadBorder`
- Add `ShadDecoration.none` and `ShadBorder.none`

## 0.2.1

- Fix export of color schemes (thanks to @Pietervdw)

## 0.2.0

- Add `materialThemeBuilder` and `cupertinoThemeBuilder` to `ShadApp`
- Fix `readOnly` for `ShadInput`
- Fix `initialValue` for `ShadInputFormField`
- Rename `AnimatedShadTheme` into `ShadAnimatedTheme`

## 0.1.0

- new `ShadProgress` component
- new `ShadAccordion` component
- new `ShadSheet` component
- add `onLongPress` to buttons
- add `ShadStatesController` to buttons
- update `showShadDialog`
- set toast default animations based on alignment
- change toast default offset
- add Material and Cupertino constructors in `ShadApp`

## 0.0.1-dev1

- First development release

## 0.0.0

- Initial commit
