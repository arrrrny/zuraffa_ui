---
schema_version: 1
repo: arrrrny/zuraffa_ui
layout: multi-package
primary_package: zuraffa_ui@8.0.0-dev.66
generated_from_commit: c758f3f0
existing_example_status: partial
packages:
  - name: zuraffa_ui
    path: .
    kind: flutter
    example_dir: example
    entrypoint: example/lib/main.dart
  - name: zuraffa_ast
    path: packages/zuraffa_ast
    kind: dart
    example_dir: packages/zuraffa_ast/example
    entrypoint: packages/zuraffa_ast/example/bin/zuraffa_ast_example.dart
  - name: zuraffa_ui_testing
    path: packages/zuraffa_ui_testing
    kind: flutter
    example_dir: packages/zuraffa_ui_testing/example
    entrypoint: packages/zuraffa_ui_testing/example/test/example_verification_test.dart
total_requirements: 20
---

# Example Plan — zuraffa_ui

## 1. Package Mission, Ecosystem Role & Repo Rules

- **Mission**: `zuraffa_ui` is the Zuraffa v8 skin lane's certified UI vocabulary (`ZuraffaApp`, identified `Zfa*` components, `ZfaTheme`/`ZfaThemeData`, `SkinContractKit`), the `shadcn_ui`-derived engine (`Shad*` with generated `Zfa*` aliases), and the dynamic-UI runtime (`UiScreenDocument` AST, boundary parser, expression evaluator, widget registry, action dispatcher, live patch renderer, X-Ray devtools seam, v7→v8 codemod, and slice-preview protocol).
- **Ecosystem role**: UI runtime stack for Zuraffa v8, consuming `zuraffa_core` (`>=8.0.0-dev.58 <9.0.0`), `zuraffa_flutter` (`^8.0.0-dev.66`), `zorphy_annotation` (`^3.11.6`), `material_ui` (`^1.11.1`), `cupertino_ui` (`^1.1.7`), and sibling pure-Dart `zuraffa_ast` (`^8.0.0-dev.66`). Downstream consumers include `zuraffa_markdown`, `zuraffa_code_editor`, `zuraffa_commerce`, and generated v8 Flutter apps.
- **Package & barrel inventory**:
  - Publishable packages (3 in `workspace:`, alongside non-publishable `example` and `playground`):
    1. `zuraffa_ui` (`.`, Flutter, `8.0.0-dev.66`) — 5 barrels: `lib/zuraffa_ui.dart`, `lib/zfa.dart`, `lib/dynamic_ui.dart`, `lib/slice_preview.dart`, `lib/ast.dart`; 1 CLI script: `bin/migrate_ui_v8.dart` (`executables:` is currently empty in `pubspec.yaml`).
    2. `zuraffa_ast` (`packages/zuraffa_ast`, pure Dart, `8.0.0-dev.66`) — 1 barrel: `lib/zuraffa_ast.dart`.
    3. `zuraffa_ui_testing` (`packages/zuraffa_ui_testing`, Flutter test harness, `8.0.0-dev.66`) — 1 barrel: `lib/zuraffa_ui_testing.dart`.
  - Total: **3 publishable packages**, **7 public barrels**, **1 CLI entrypoint**.
- **Mandatory repo rules** (from `AGENTS.md` and `~/.agents/AGENTS.md`):
  - **Zorphy CLI generation**: committed generated files under `lib/src/ast` and `packages/zuraffa_ast/lib/src/ast` are generated with `zorphy` + `build_runner` — never hand-write `$Entity` specs or hand-edit `*.zorphy.dart` parts.
  - **Engine spelling & alias policy**: upstream `Shad*` names remain untouched in the engine layer (`lib/zfa.dart`); `dart run scripts/generate_zfa_aliases.dart` maintains the generated `Zfa*` alias map (`lib/src/identified/mapping/zfa_engine_aliases.dart`).
  - **Pure-Dart AST boundary**: `package:zuraffa_ui/ast.dart` and `package:zuraffa_ast/zuraffa_ast.dart` must remain free of Flutter SDK imports.
  - **Screen contracts & reactive state**: `UiScreenDocument` uses unique `contractId` values and the four binding schemes (`store:`, `store-query:`, `ui:`, `domain:`); `@ZorphyState` fields are `AsyncSlice<T>` (ZFA007); app-scoped state uses `ZfaSignal`/`ZfaSignalBuilder`.
  - **Test concurrency cap**: always run `flutter test --concurrency=2` and `dart test -j 2`.
  - **Forklift / misfire rule**: stop on any real misfire, file an issue via `/oracle-create-issue` (linking to `arrrrny/zuraffa` or `arrrrny/zuraffa_ui`), and document minimal isolated workarounds.
  - Spelling rule: GitHub owner is `arrrrny` (exactly four `r`s).

## 2. Current Example Audit & Pub.dev Compliance Gap

| Check | Current State | Required Target | Gap? |
| ----- | ------------- | --------------- | ---- |
| Example directory location | Root `example/` present (`resolution: workspace`); sibling `packages/zuraffa_ast/example/` and `packages/zuraffa_ui_testing/example/` are README-only stubs | Pub.dev-discoverable runnable `example/` inside each of the 3 publishable packages | **Yes** |
| `example/pubspec.yaml` | Root `example/pubspec.yaml` has `publish_to: "none"`, `path: ..`, `zuraffa_ui_testing: path: ../packages/zuraffa_ui_testing` (plus duplicated `# dependency_overrides` comments); both siblings lack `example/pubspec.yaml` | Clean `publish_to: none` + local `path:` dependency in all 3 sibling `example/pubspec.yaml` files | **Yes** |
| `example/README.md` | Root `example/README.md` is the unmodified default Flutter starter template (`"A new Flutter project."`); siblings have minimal 11-line stubs | Full feature × surface × assertion table + offline run commands in all 3 `example/README.md` files | **Yes** |
| Entrypoint | Root `example/lib/main.dart` exists (67 Dart files / 7,637 lines total including catalog pages, `test/xray_smoke_test.dart`, `test/xray_live_smoke_test.dart`, and 3 integration tests); sibling examples have 0 Dart files | Self-verifying runnable entrypoint / verification suite for every publishable package and `bin/migrate_ui_v8.dart` | **Yes** |
| Headless verification test | Root has `test/xray_smoke_test.dart` and `test/xray_live_smoke_test.dart` (no `test/example_verification_test.dart`); siblings have no tests | `example/test/example_verification_test.dart` passing offline under `flutter test --concurrency=2` (and `dart test -j 2` for `zuraffa_ast`) | **Yes** |
| Primary API coverage | `zuraffa_ui`: `zuraffa_ui.dart` 1/34, `zfa.dart` 106/779, `dynamic_ui.dart` 9/115, `slice_preview.dart` 0/19, `ast.dart` 0 local (15 re-exports); `zuraffa_ast`: 5/97; `zuraffa_ui_testing`: 4/4 | 100% of primary runtime/component/AST/dispatch/devtools/slice-preview/CLI symbols across all 7 barrels | **Yes** |

### Sibling Package Audit

| Package | Path | Kind | `example_dir` | Current Example Files | Covered / Primary Symbols | Gap Summary |
| ------- | ---- | ---- | ------------- | --------------------- | ------------------------- | ----------- |
| `zuraffa_ui` | `.` | flutter | `example` | 67 Dart files (7,637 lines), `pubspec.yaml`, default README | `zuraffa_ui.dart`: 1/34, `zfa.dart`: 106/779, `dynamic_ui.dart`: 9/115, `slice_preview.dart`: 0/19, `ast.dart`: 0/0 (15 re-exports) | Existing catalog covers many `Shad*` pages (`accordion`..`typography` + `ui_screen_migration.dart`), but leaves `zuraffa_ui.dart` certified `Zfa*` widgets, `Zfa*` aliases, `slice_preview.dart`, most `dynamic_ui.dart` builders/devtools/dispatch, and `bin/migrate_ui_v8.dart` uncovered. |
| `zuraffa_ast` | `packages/zuraffa_ast` | dart | `packages/zuraffa_ast/example` | 0 Dart files, README stub only, no `pubspec.yaml` | `zuraffa_ast.dart`: 5/97 (32 Zorphy companion parents, 121 companion symbols) | Missing `pubspec.yaml`, runnable Dart entrypoint, and offline AST/wire/patch/binding/schema verification. |
| `zuraffa_ui_testing` | `packages/zuraffa_ui_testing` | flutter | `packages/zuraffa_ui_testing/example` | 0 Dart files, README stub only, no `pubspec.yaml` | `zuraffa_ui_testing.dart`: 4/4 (exercised by root `example/test/`) | Missing standalone `example/pubspec.yaml`, README documentation, and self-contained example test exercising all 4 exports + `contract_receipt_roles.dart`. |

### Existing Root `example/` Coverage Summary

- **Already covered (keep and build upon)**: 47+ component catalog pages under `example/lib/pages/` (covering `ShadAccordion`, `ShadAlert`, `ShadAvatar`, `ShadBadge`, `ShadBreadcrumb`, `ShadButton`, `ShadCalendar`, `ShadCard`, `ShadCheckbox`, `ShadContextMenu`, `ShadDatePicker`, `ShadDialog`, `ShadIconButton`, `ShadInput`, `ShadInputOtp`, `ShadItem`, `ShadKeyboardToolbar`, `ShadListSheet`, `ShadMenubar`, `ShadPopover`, `ShadPortal`, `ShadProgress`, `ShadRadioGroup`, `ShadResizable`, `ShadSelect`, `ShadSeparator`, `ShadSheet`, `ShadSlider`, `ShadSonner`, `ShadStickySectionList`, `ShadSwitch`, `ShadTable`, `ShadTabs`, `ShadTextarea`, `ShadTimePicker`, `ShadToast`, `ShadToggle`, `ShadToggleGroup`, `ShadTooltip`, typography, and `ui_screen_migration.dart`), `ShadTheme`, `UiV8Codemod`/`UiMigrationResult`, `ZfaIntentDecoder`/`ZfaIntentCodecRegistry`/`UiActionDispatcher`, `UiScreenRenderer`, and all 4 `zuraffa_ui_testing` symbols via `example/test/xray_smoke_test.dart`.
- **Missing or outdated**: default Flutter template `example/README.md`, 33/34 `zuraffa_ui.dart` certified `Zfa*` exports, 298/298 `zfa.dart` identified `Zfa*` alias layer checks, 19/19 `slice_preview.dart` symbols, 15/16 `dynamic_ui.dart` X-Ray devtools symbols, 59/61 `dynamic_ui.dart` widget builder symbols, `ast.dart` pure-Dart closure verification, `bin/migrate_ui_v8.dart` CLI subprocess verification, 92/97 `zuraffa_ast` symbols, and standalone `example/` packages for `zuraffa_ast` and `zuraffa_ui_testing`.

## 3. Execution & Verification Harness

```bash
# 1. Root package & workspace resolution
flutter pub get

# 2. Root example verification (headless, concurrency capped at 2)
cd example
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --concurrency=2 test/example_verification_test.dart

# 3. CLI subprocess check from repo root
cd ..
dart run bin/migrate_ui_v8.dart --help
dart run bin/migrate_ui_v8.dart --json test/migration/fixtures/

# 4. Sibling pure-Dart package example
cd packages/zuraffa_ast/example
dart pub get
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart run bin/zuraffa_ast_example.dart

# 5. Sibling Flutter testing package example
cd ../../zuraffa_ui_testing/example
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --concurrency=2 test/example_verification_test.dart
```

- **Exit-code & output contract**: Prints `[PASS] REQ-XX: <title>` for each requirement, `[WORKAROUND arrrrny/<repo>#N]` or `[BLOCKED arrrrny/<repo>#N]` if an issue was filed, and ends with `ALL CHECKS PASSED` (exit 0). Any unexpected assertion failure exits non-zero.
- **Offline determinism strategy**: All Flutter widget/renderer/contract checks execute headlessly via `flutter test --concurrency=2` using in-memory `UiScreenDocument` JSON fixtures, `TestPatchLink` (in-memory `ZfaLink` fake from `zuraffa_ui_testing`), `NoopZfaController`, fake `ZfaStore` maps, and local temp directories (`Directory.systemTemp.createTempSync`) for `bin/migrate_ui_v8.dart`. Zero network requests, zero live simulators, and zero external credentials are required.

## 4. Exhaustive Requirements Matrix

| ID | Package / Barrel | Feature Area | Public Surface | Core Assertions | Status |
| -- | ---------------- | ------------ | -------------- | --------------- | ------ |
| REQ-01 | `zuraffa_ui` / `zuraffa_ui.dart` | Certified Shell, Theme & Contract Audit | `ZuraffaApp`, `ZfaTheme`, `ZfaThemeData`, `ShadTheme`, `ZfaContract`, `ZfaContractViolation`, `ZfaAuditBus`, `ZfaViolationChrome`, `ZuraffaRouteObserver`, `SkinContractKit` | App boots with `ZfaThemeData`; contract violation publishes to `ZfaAuditBus` and displays in `ZfaViolationChrome` | PASS |
| REQ-02 | `zuraffa_ui` / `zuraffa_ui.dart` | Certified Action, Input & Overlay Components | `ZfaButton`, `ZfaButtonVariant`, `ZfaButtonSize`, `ZfaCard`, `ZfaInput`, `ZfaDialog`, `ZfaSheet`, `ZfaToaster`, `ZfaToasterState` | Every component renders with `contractId`, reacts to input/tap, opens/dismisses overlays and toasts | WORKAROUND(#448) |
| REQ-03 | `zuraffa_ui` / `zuraffa_ui.dart` | Certified Workspace & Navigation Chrome | `ZfaCommand`, `ZfaCommandPalette`, `ZfaContextMenuSurface`, `ZfaContextMenuEntry`, `ZfaSplitPane`, `ZfaSplitPanePanel`, `ZfaTabStrip`, `ZfaTabStripTab`, `ZfaTabStripShortcuts`, `ZfaTitleBar`, `ZfaToolbar`, `ZfaToolbarItem`, `ZfaTreeView`, `ZfaTreeNode`, `ZfaSidebar` | Workspace chrome renders, handles tab/tree/command interactions, preserves contract IDs | WORKAROUND(#449) |
| REQ-04 | `zuraffa_ui` / `zfa.dart` | Generated `Zfa*` Engine Alias Layer & App Shell | `ZfaTextEditingController`, `ZfaBreakpoints`, `ZfaBreakpointTN..XXL`, `GlobalZfaLocalizations`, `RestorableZfaTabsController`, 298 identified symbols, `ShadApp`, `ShadAppType`, `ShadScrollBehavior`, `ShadAppBuilder`, `applyGoogleFontToTextTheme`, `AnimateEffect`, `IntlTextDirection` | `Zfa*` aliases resolve identically to engine widgets without importing `Shad*` names; `ShadApp` boots in dark/light themes | PASS |
| REQ-05 | `zuraffa_ui` / `zfa.dart` | Engine Layout, Disclosure & Display Widgets | `ShadAccordion*`, `ShadAlert*`, `ShadAvatar`, `ShadBadge*`, `ShadBreadcrumb*`, `ShadCard`, `ShadItem*`, `ShadProgress`, `ShadResizable*`, `ShadSeparator`, `ShadTable*`, `ShadTabs*`, `ShadTooltip*` | All catalog display/layout widgets mount, toggle disclosure/tabs, and preserve semantics | PASS |
| REQ-06 | `zuraffa_ui` / `zfa.dart` | Engine Forms, Inputs, Overlays & Feedback | `ShadButton*`, `ShadIconButton`, `ShadCheckbox*`, `ShadDatePicker*`, `ShadCalendar*`, `ShadTimePicker*`, `ShadDialog*`, `showShadDialog`, `ShadSheet*`, `showShadSheet`, `ShadInput*`, `ShadSelect*`, `ShadRadio*`, `ShadSlider*`, `ShadSwitch*`, `ShadToggle*`, `ShadContextMenu*`, `ShadMenubar*`, `ShadPopover*`, `ShadSonner*`, `SonnerBoxy`, `ShadToast*`, `ToastInfo`, `ShadForm` (+ companions), `ZfaForm` (+ companions), `ShadState`, `ShadStatesController` | Form validation, dialog/sheet imperative helpers, toast queueing, and `ShadForm`/`ZfaForm` companion contracts pass | PASS |
| REQ-07 | `zuraffa_ui` / `zfa.dart` | Engine Themes, i18n, Raw Components & Utils | `ShadColorScheme` + named schemes, `GoogleFontBuilder`, `GoogleFontTextStyle`, `OmitFamilyAndPackageExtension`, `GlobalShadLocalizations`, `ShadLocalizations`, `ShadLocale`, `AppLocaleUtils`, `ShadLocalizationsDataEn`, `ShadLocalizationsData`, `ShadFocusable`, `FocusWidgetBuilder`, `ShadKeyboardToolbar`, `ShadAnchor*`, `ShadPortal`, `ShadAnimate`, `ShadAnimationBuilder`, `ShadBorder*`, `ShadRoundedSuperellipseBorder*`, paste-files listeners & anim effects | All named color schemes apply; i18n resolves English strings; portal/anchor positioning & borders compute cleanly | PASS |
| REQ-08 | `zuraffa_ui` / `zfa.dart` | Binding Expressions & Fault Diagnostics | `UiExpression`, `UiExpressionEvaluator`, `UiExpressionResolver`, `UiExpressionEvaluation`, `UiExpressionLimits`, `UiExpressionFault`, `UiExpressionDiagnostic`, `ZfaBindingFault` (38 binding symbols) | `visibleWhen`/`enabledWhen` expressions evaluate deterministically and report structured faults on limits/invalid syntax | PASS |
| REQ-09 | `zuraffa_ui` / `dynamic_ui.dart` | Theme Tokens, Style Resolution & Error Card | `ZfaContrast`, `ZfaThemeTokens`, `ZfaResolvedStyle`, `UiColorToken` (+ companions), `UiTypographyToken` (+ companions), `UiSpacing` (+ companions), `UiSpacingSteps`, `UiBreakpointStylesSelection`, `UiStyleResolution`, `UiBoundaryErrorCard`, `redactBoundaryActual` | Token contrast/resolution computes per breakpoint; `UiBoundaryErrorCard` renders redacted boundary violations without leaking secrets | PASS |
| REQ-10 | `zuraffa_ui` / `dynamic_ui.dart` | Registry, Theme Scope & Action Dispatch | `UiRenderContext`, `ZfaRowScopeData`, `ZfaContractMarker`, `ZfaThemeScope`, `ZfaNodeBuilder`, `ZfaSlotBuilder`, `ZfaWidgetRegistry`, `ZfaSlotDiagnostic`, `ZfaUnknownSlot`, `ZfaUnknownNode`, `ZfaIntentDecoder`, `ZfaIntentCodecRegistry`, `UiActionDispatcher`, `UiActionOutcome` + all 7 subclasses, `uiNavigationIntentKind`, `intentDigestOf` | Registry resolves built-ins & falls back to `ZfaUnknownNode`/`ZfaUnknownSlot`; dispatcher returns every typed `UiActionOutcome` variant | PASS |
| REQ-11 | `zuraffa_ui` / `dynamic_ui.dart` | Display, Interactive & Layout Node Builders | `ZfaTextDisplay`..`ZfaTemplateText`, `formatZfaMoney`, `registerDisplayNodeBuilders`, `buildDisplayNode`, `ZfaButtonNode`..`ZfaPlaceholderNode`, `registerInteractiveNodeBuilders`, `buildInteractiveNode`, `isNodeVisible`, `buildLayoutNode`, `buildColumnNode`..`buildAccordionNode`, `visibleChildren`, `layoutChildren`, `zfaNavigationRailWidth`, `buildResponsiveScaffoldNode` | Every node builder renders with `contractId`, formats money, honors `visibleWhen`/`enabledWhen`, and switches responsive rail width | PASS |
| REQ-12 | `zuraffa_ui` / `dynamic_ui.dart` | Async Boundary, Slot, Collections & Live Renderer | `ZfaAsyncBoundaryNode`, `registerAsyncBoundaryNodeBuilders`, `buildAsyncBoundaryNode`, `ZfaSlotNode`, `ZfaSlotParams`, `registerSlotNodeBuilders`, `buildSlotNode`, `ZfaCollectionRow`, `ZfaRowData`, `ZfaCollectionRows`, `ZfaRowScope`, `registerCollectionNodeBuilders`, `buildCollectionNode`, `plainCollectionItems`, `collectionEntityType`, `ZfaDataTableNode`, `buildDataTableNode`, `ZfaListViewNode`, `buildListViewNode`, `UiScreenRenderer`, `UiScreenLiveIssue`, `UiScreenLiveIssueKind` | `UiScreenRenderer.fromDocument`, `.fromWire`, and `.live` render collections, slots, async states, and apply live patch deltas | PASS |
| REQ-13 | `zuraffa_ui` / `dynamic_ui.dart` | X-Ray DevTools Seam & Diff Engine | `ZfaXrayActionHandler`, `ZfaXrayElementActionHandler`, `ZfaXrayElementCapture`, `ZfaXraySurface`, `ZfaXrayHook`, `ZfaXrayActionHook`, `ZfaXrayProbe`, `ZfaXraySeam`, `ZfaXrayBuildMode`, `ZfaXrayCaptureContext`, `ZfaXrayBounds`, `ZfaXrayNodeSnapshot`, `ZfaXrayTreeSnapshot`, `ZfaXrayNodeChange`, `ZfaXrayNodeMove`, `ZfaXrayDiff` | Captures tree snapshots before/after state change, computes deterministic node diffs/moves, dispatches registered X-Ray actions | PASS |
| REQ-14 | `zuraffa_ui` / `dynamic_ui.dart` | v7→v8 Migration Codemod API | `UiV8Codemod`, `UiMigrationResult`, `UiMigrationDiagnostic` (+ companions), `UiMigrationDiagnosticKind` | Migrates v7 `ShadNodeTree` fixture idempotently, preserves contract IDs, emits structured diagnostics | PASS |
| REQ-15 | `zuraffa_ui` / `slice_preview.dart` | Slice Preview Protocol & Canonical Receipt Digest | `SlicePreviewSeverity`, `SlicePreviewDiagnosticCode`, `SlicePreviewDiagnostic` (+ companions), `SlicePreviewHost`, `SlicePreviewVerdict`, `SlicePreviewReceipt`, `SlicePreviewInteractionRecord` (+ companions), `slicePreviewRendererVersion`, `slicePreviewReceiptSchema`, `SlicePreviewResolvedRoute`, `SlicePreviewResolution`, `SlicePreviewResolver`, `SliceScenario`, `SlicePreviewScenarioState`, `SlicePreviewRoute`, `SlicePreviewAssets`, `SlicePreviewSpec`, `canonicalJson`, `stableDigest` | Resolves spec routes/assets, detects missing docs/invalid scenarios, produces deterministic `canonicalJson` and `stableDigest` | PASS |
| REQ-16 | `zuraffa_ui` / `ast.dart` | Pure-Dart AST Facade Closure | 15 re-exported `package:zuraffa_ast` libraries via `package:zuraffa_ui/ast.dart` | `package:zuraffa_ui/ast.dart` compiles & runs under pure `dart` with zero Flutter dependency | PASS |
| REQ-17 | `zuraffa_ui` / `bin/migrate_ui_v8.dart` | Subprocess v8 Migration CLI | `bin/migrate_ui_v8.dart` (`--help`, `--apply`, `--in-place`, `--out-dir`, `--screen-id`, `--title`, `--json`, `--strict`) | Runs dry-run, `--apply`, `--in-place` (creates `.v7.bak`), `--out-dir`, `--json`, `--strict` (exit 2), idempotence, and error exit codes 64/66 | PASS |
| REQ-18 | `zuraffa_ast` / `zuraffa_ast.dart` | AST Document, Nodes, Patches, Morphing & Companions | `ContractId`, `UiPatchOp`, `UiPatchTargetMissing`, `UiPatchFieldNotSettable`, `UiScreenPatchFrame`, `IntentTemplate`, `LocalizationKey`, `LocalizationCatalog`, `UiNode`, `LayoutUiNode`, `ZfaColumnNode`, `ZfaRowNode`, `ZfaStackNode`, `ZfaGridNode`, `ZfaCardNode`, `ZfaWrapNode`, `ZfaTabsNode`, `ZfaAccordionNode`, `ZfaScrollNode`, `ZfaResponsiveScaffoldNode`, `DisplayUiNode`, `ZfaTextNode`, `ZfaBadgeNode`, `ZfaImageNode`, `ZfaPriceTagNode`, `ZfaIconNode`, `ZfaProgressNode`, `ZfaDividerNode`, `ZfaSpacerNode`, `ZfaAvatarNode`, `ZfaAlertNode`, `ZfaMetricNode`, `ZfaRatingNode`, `InteractiveUiNode`, `CollectionUiNode`, `SlotUiNode`, `AsyncBoundaryUiNode`, all 26 `*Morphing` mixins, `ProjectionViolation`, `ProjectionGuard`, `UiScreenDocument`, `UiScreenLivePatchFrame`, `UiStyle`, `UiBreakpointStyles`, `WireViolation`, `WireResult`, `WireOk`, `WireErr`, `isJsonSafe`, `jsonValueEquals`, `jsonValueHash`, `ZfaBreakpoint`, plus all 32 Zorphy companion parents (121 companions) | Wire round-trip, null-clearing `copyWith`, patch apply/rejection, morphing, projection guard, and JSON equality pass in pure Dart | WORKAROUND(arrrrny/zorphy#1387) |
| REQ-19 | `zuraffa_ast` / `zuraffa_ast.dart` | Binding URIs, Boundary Parser, Action Template & Schema | `ZfaBindingUri` + all 6 variants, `normalizeJsonPointer`, `encodeJsonPointer`, `isValidJsonPointer`, `UiScreenBoundaryParser`, `UiActionContext`, `UiActionTemplateResult`/`Ok`/`Violations`, `UiActionTemplate`, `UiScreenSchemaVersion`, `uiDesignTokenNames`, `uiSupportedIcons`, `uiScreenJsonSchema` | Enforces caps (`maxDepth: 32`, `maxNodes: 500`, `maxCollectionSize: 200`), validates all 4 binding schemes, interpolates action templates, checks schema constants | PASS |
| REQ-20 | `zuraffa_ui_testing` / `zuraffa_ui_testing.dart` | Contract-ID & Live-Patch Test Harness | `TestPatchLink`, `NoopZfaController`, `walkUiNodes`, `catalogWithText`, re-exported `contract_receipt_roles.dart` | Walks rendered AST trees, streams fake patch frames via `TestPatchLink`, drives `NoopZfaController`, runs standalone in `packages/zuraffa_ui_testing/example/` | PASS |

### REQ-01: Certified Shell, Theme & Contract Audit

- **Package & Barrel(s)**: `zuraffa_ui` — `package:zuraffa_ui/zuraffa_ui.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart`, `example/lib/certified_shell_demo.dart`
- **Public Surface Covered**: `ZuraffaApp`, `ZfaTheme`, `ZfaThemeData`, `ShadTheme`, `ZfaContract`, `ZfaContractViolation`, `ZfaAuditBus`, `ZfaViolationChrome`, `ZuraffaRouteObserver`, `SkinContractKit`
- **Scenario to Implement**: Mount a `ZuraffaApp` with a light/dark `ZfaThemeData` switch, register `ZuraffaRouteObserver`, wrap content in `ZfaViolationChrome`, intentionally publish a `ZfaContractViolation` onto `ZfaAuditBus`, and assert the violation badge and route tracking react via `ZfaSignalBuilder`.
- **Assertions Required**:
  - `ZuraffaApp` builds without any SDK `MaterialApp`/`Theme` ancestor requirement.
  - `ZfaTheme.of(context)` resolves the active `ZfaThemeData` brightness.
  - Publishing a `ZfaContractViolation` increments `ZfaAuditBus` history and renders inside `ZfaViolationChrome`.
  - `SkinContractKit` validates a certified widget subtree cleanly.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Check whether `ZuraffaApp` leaks `Shad*` symbols into `zuraffa_ui.dart` public surface.
  - Verify `ZfaAuditBus` properly notifies listeners on consecutive violations with identical `contractId`.
  - Verify `ZfaViolationChrome` does not throw overflow errors in narrow 320px test viewports.

### REQ-02: Certified Action, Input & Overlay Components

- **Package & Barrel(s)**: `zuraffa_ui` — `package:zuraffa_ui/zuraffa_ui.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart`, `example/lib/certified_shell_demo.dart`
- **Public Surface Covered**: `ZfaButton`, `ZfaButtonVariant`, `ZfaButtonSize`, `ZfaCard`, `ZfaInput`, `ZfaDialog`, `ZfaSheet`, `ZfaToaster`, `ZfaToasterState`
- **Scenario to Implement**: Render a certified form card containing `ZfaCard`, `ZfaInput`, every `ZfaButtonVariant`/`ZfaButtonSize` combination, trigger `ZfaDialog` and `ZfaSheet`, and dispatch a toast through `ZfaToaster`/`ZfaToasterState`.
- **Assertions Required**:
  - Each certified widget carries its configured `contractId` and respects `contractEnabled`.
  - Typing into `ZfaInput` updates the bound value and tapping `ZfaButton` invokes its callback.
  - `ZfaDialog` and `ZfaSheet` open and dismiss cleanly via `Navigator`.
  - `ZfaToasterState` displays and removes a toast notification deterministically.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify every `ZfaButtonVariant` and `ZfaButtonSize` renders without missing theme tokens.
  - Verify `ZfaToaster` works when mounted inside `ZuraffaApp` without manually wrapping a second `ShadToaster`.

### REQ-03: Certified Workspace & Navigation Chrome

- **Package & Barrel(s)**: `zuraffa_ui` — `package:zuraffa_ui/zuraffa_ui.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart`, `example/lib/certified_workspace_demo.dart`
- **Public Surface Covered**: `ZfaCommand`, `ZfaCommandPalette`, `ZfaContextMenuSurface`, `ZfaContextMenuEntry`, `ZfaSplitPane`, `ZfaSplitPanePanel`, `ZfaTabStrip`, `ZfaTabStripTab`, `ZfaTabStripShortcuts`, `ZfaTitleBar`, `ZfaToolbar`, `ZfaToolbarItem`, `ZfaTreeView`, `ZfaTreeNode`, `ZfaSidebar`
- **Scenario to Implement**: Compose a desktop-style IDE shell using `ZfaTitleBar`, `ZfaToolbar` (`ZfaToolbarItem`), `ZfaSidebar`, `ZfaSplitPane` (`ZfaSplitPanePanel`), `ZfaTreeView` (`ZfaTreeNode`), `ZfaTabStrip` (`ZfaTabStripTab`, `ZfaTabStripShortcuts`), `ZfaContextMenuSurface` (`ZfaContextMenuEntry`), and `ZfaCommandPalette` (`ZfaCommand`).
- **Assertions Required**:
  - Selecting a `ZfaTreeNode` activates a corresponding `ZfaTabStripTab`.
  - Invoking a `ZfaCommand` in `ZfaCommandPalette` triggers its action callback and filters items.
  - `ZfaSplitPane` lays out both panels within bounds; `ZfaContextMenuSurface` displays its `ZfaContextMenuEntry` items.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify `ZfaTabStripShortcuts` registers keyboard shortcuts without colliding with Flutter default text editing keys.
  - Verify `ZfaTreeView` handles deeply nested collapsed/expanded nodes without duplicate keys.

### REQ-04: Generated `Zfa*` Engine Alias Layer & App Shell

- **Package & Barrel(s)**: `zuraffa_ui` — `package:zuraffa_ui/zfa.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart`
- **Public Surface Covered**: `ZfaTextEditingController`, `ZfaBreakpoints`, `ZfaBreakpointTN`, `ZfaBreakpointSM`, `ZfaBreakpointMD`, `ZfaBreakpointLG`, `ZfaBreakpointXL`, `ZfaBreakpointXXL`, `GlobalZfaLocalizations`, `RestorableZfaTabsController`, remaining generated `Zfa*` aliases (298 `identified` symbols total), `ShadAppType`, `ShadApp`, `ShadScrollBehavior`, `ShadAppBuilder`, `applyGoogleFontToTextTheme`, `AnimateEffect`, `IntlTextDirection`
- **Scenario to Implement**: Instantiate representative `Zfa*` engine aliases across categories (layout, forms, overlays, breakpoints, controllers, localizations) and verify `ShadApp` boots across `ShadAppType` values with `ShadScrollBehavior` and `applyGoogleFontToTextTheme`.
- **Assertions Required**:
  - `ZfaBreakpoints` resolves every tier (`TN` through `XXL`) cleanly against sample viewport widths.
  - `ZfaTextEditingController` and `RestorableZfaTabsController` preserve/mutate state without throwing.
  - `GlobalZfaLocalizations` provides delegates that resolve locale strings offline.
  - `Zfa*` typedefs/aliases remain in parity with `scripts/generate_zfa_aliases.dart` (0 drift).
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify `applyGoogleFontToTextTheme` does not attempt a network font fetch in headless tests.
  - Check for any `Shad*` symbol missing its generated `Zfa*` alias in `zfa.dart`.

### REQ-05: Engine Layout, Disclosure & Display Widgets

- **Package & Barrel(s)**: `zuraffa_ui` — `package:zuraffa_ui/zfa.dart`
- **Target Example File(s)**: `example/lib/pages/*.dart`, `example/test/example_verification_test.dart`
- **Public Surface Covered**: `ShadAccordion`/`Variant`/`State`/`Item`/`Controller`, `ShadAlert`/`Variant`, `ShadAvatar`, `ShadBadge`/`Variant`, `ShadBreadcrumb*`, `ShadCard`, `ShadItem*`, `ShadProgress`, `ShadResizable*`, `ShadSeparator`, `ShadTable*`, `ShadTabs*`, `ShadTooltip*` (representative subset of the 175 `components` symbols)
- **Scenario to Implement**: Pump and assert the existing catalog display/layout pages (`accordion`, `alert`, `avatar`, `badge`, `breadcrumb`, `card`, `item`, `progress`, `resizable`, `separator`, `table`, `tabs`, `tooltip`).
- **Assertions Required**:
  - Every widget renders in both light and dark themes with zero layout exceptions.
  - `ShadAccordionController` expands/collapses items programmatically.
  - `ShadTabs` switches tab bodies and `ShadTable` renders multi-column rows.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify `ShadTable` (backed by `two_dimensional_scrollables`) handles empty row sets and bounded constraints cleanly.
  - Verify `ShadAccordion` does not assert when initialized with all items collapsed.

### REQ-06: Engine Forms, Inputs, Overlays & Feedback

- **Package & Barrel(s)**: `zuraffa_ui` — `package:zuraffa_ui/zfa.dart`
- **Target Example File(s)**: `example/lib/pages/*.dart`, `example/test/example_verification_test.dart`
- **Public Surface Covered**: `ShadButton*`, `ShadIconButton`, `ShadCheckbox*`, `ShadDatePicker*`, `ShadCalendar*`, `ShadTimePicker*`, `ShadDialog*`, `showShadDialog`, `ShadSheet*`, `showShadSheet`, `ShadInput*`, `ShadSelect*`, `ShadRadio*`, `ShadSlider*`, `ShadSwitch*`, `ShadToggle*`, `ShadContextMenu*`, `ShadMenubar*`, `ShadPopover*`, `ShadSonner*`, `SonnerBoxy`, `ShadToast*`, `ToastInfo`, `ShadForm` (+ companions), `ZfaForm` (+ companions), `FromValueTransformer`, `ToValueTransformer`, `SheetDragStartHandler`, `SheetDragEndHandler`, `SizeChangeCallback`, `RenderSheetLayoutWithSizeListener`, `ShadState`, `ShadStatesController`
- **Scenario to Implement**: Exercise the existing form and overlay catalog pages plus an automated form submission validating `ShadForm`/`ZfaForm` field transformers, `showShadDialog`, `showShadSheet`, and `ShadSonner`/`ShadToast` queue updates.
- **Assertions Required**:
  - Form validation rejects invalid input and passes transformed values on valid submit.
  - `showShadDialog` and `showShadSheet` return typed pop results.
  - `ShadStatesController` updates `ShadState` sets cleanly on hover/press transitions.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Check `ShadForm` / `ZfaForm` generated companion wrappers for null-clearing behavior.
  - Check `ShadInputOtp` and `ShadDatePickerFormField` initial-value reset semantics.

### REQ-07: Engine Themes, i18n, Raw Components & Utilities

- **Package & Barrel(s)**: `zuraffa_ui` — `package:zuraffa_ui/zfa.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart`
- **Public Surface Covered**: `ShadColorScheme` + named schemes (`ShadBlueColorScheme`, `ShadGrayColorScheme`, `ShadGreenColorScheme`, `ShadNeutralColorScheme`, `ShadOrangeColorScheme`, `ShadRedColorScheme`, `ShadRoseColorScheme`, etc., 70 `theme` symbols), `GoogleFontBuilder`, `GoogleFontTextStyle`, `OmitFamilyAndPackageExtension`, `GlobalShadLocalizations`, `ShadLocalizations`, `ShadLocale`, `AppLocaleUtils`, `ShadLocalizationsDataEn`, `ShadLocalizationsData`, `FocusWidgetBuilder`, `ShadFocusable`, `ShadKeyboardToolbar`, `ShadAnchorBase`, `ShadAnchorAuto`, `ShadAnchor`, `ShadGlobalAnchor`, `ShadPortal`, `ShadAnimate`, `ShadAnimationBuilder`, `ShadBorder`, `ShadBorderSide`, `ShadRoundedSuperellipseBorder`, `ShadBorderSideToBorderSide`, `ShadBorderToBorder`, `ShadRoundedSuperellipseBorderExt`, `PasteFilesCallback`, `PasteFilesErrorCallback`, `addPasteFilesListener`, `removePasteFilesListener`, `addPasteFilesErrorListener`, `removePasteFilesErrorListener`, `AnimEffect`, `SizeEffect`, `PaddingEffect`, `DoubleToPrecision` (59 `utils` symbols)
- **Scenario to Implement**: Instantiate every named `ShadColorScheme` in light/dark brightness, resolve `ShadLocalizations` via `AppLocaleUtils`/`GlobalShadLocalizations`, render a `ShadPortal` positioned with `ShadAnchor`/`ShadAnchorAuto`, construct `ShadBorder`/`ShadRoundedSuperellipseBorder`, and register/unregister paste-files listeners cleanly.
- **Assertions Required**:
  - Every named color scheme produces valid non-null foreground/background pairs.
  - `ShadBorderSideToBorderSide` and `ShadBorderToBorder` produce equivalent Flutter `Border` objects.
  - `addPasteFilesListener` / `removePasteFilesListener` and error listener counterparts add/remove idempotently without leaks.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Check `ShadKeyboardToolbar` layout on non-mobile test platforms.
  - Verify `ShadLocalizationsData` lookup handles fallback locales without throwing.

### REQ-08: Binding Expressions & Fault Diagnostics

- **Package & Barrel(s)**: `zuraffa_ui` — `package:zuraffa_ui/zfa.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart`
- **Public Surface Covered**: `UiExpression`, `UiExpressionEvaluator`, `UiExpressionResolver`, `UiExpressionEvaluation`, `UiExpressionLimits`, `UiExpressionFault`, `UiExpressionDiagnostic`, `ZfaBindingFault` (all 38 `binding` symbols in `zfa.dart`)
- **Scenario to Implement**: Evaluate boolean, comparison, negation, and path-lookup `visibleWhen`/`enabledWhen` expressions against mock store/ui/domain contexts, then exceed `UiExpressionLimits` and pass malformed expressions.
- **Assertions Required**:
  - Valid expressions return expected truth values via `UiExpressionEvaluator`.
  - Over-deep or invalid expressions return typed `UiExpressionFault`/`UiExpressionDiagnostic` without throwing raw exceptions.
  - Unresolvable bindings emit `ZfaBindingFault`.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify missing optional JSON pointer resolves cleanly to null/false rather than crashing evaluation.
  - Verify `UiExpressionLimits` actually enforces node/depth caps on adversarial expressions.

### REQ-09: Theme Tokens, Style Resolution & Boundary Error Card

- **Package & Barrel(s)**: `zuraffa_ui` — `package:zuraffa_ui/dynamic_ui.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart`
- **Public Surface Covered**: `ZfaContrast`, `ZfaThemeTokens`, `ZfaResolvedStyle`, `UiColorToken` (+ Zorphy companions), `UiTypographyToken` (+ Zorphy companions), `UiSpacing` (+ Zorphy companions), `UiSpacingSteps`, `UiBreakpointStylesSelection`, `UiStyleResolution`, `UiBoundaryErrorCard`, `redactBoundaryActual`
- **Scenario to Implement**: Resolve `UiStyle` across breakpoints into `ZfaResolvedStyle` using `ZfaThemeTokens`, verify `ZfaContrast` ratio calculations, exercise wire round-trip and `copyWith` on `UiColorToken`, `UiTypographyToken`, and `UiSpacing`, and render `UiBoundaryErrorCard` with sensitive fields passed through `redactBoundaryActual`.
- **Assertions Required**:
  - `UiSpacingSteps` resolves consistent spacing tokens.
  - `ZfaContrast` verifies foreground/background contrast ratios accurately.
  - `redactBoundaryActual` masks sensitive payload strings before display in `UiBoundaryErrorCard`.
  - Companion `copyWith`/equality/wire round-trips pass for `UiColorToken`, `UiTypographyToken`, and `UiSpacing`.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify `UiBoundaryErrorCard` handles very long JSON pointer paths without overflow.
  - Check whether `UiBreakpointStylesSelection` falls back cleanly from `xl` to `md` to base style.

### REQ-10: Widget Registry, Theme Scope & Action Dispatch

- **Package & Barrel(s)**: `zuraffa_ui` — `package:zuraffa_ui/dynamic_ui.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart`
- **Public Surface Covered**: `UiRenderContext`, `ZfaRowScopeData`, `ZfaContractMarker`, `ZfaThemeScope`, `ZfaNodeBuilder`, `ZfaSlotBuilder`, `ZfaWidgetRegistry`, `ZfaSlotDiagnostic`, `ZfaUnknownSlot`, `ZfaUnknownNode`, `ZfaIntentDecoder`, `ZfaIntentCodecRegistry`, `UiActionDispatcher`, `UiActionOutcome`, `UiActionDispatched`, `UiActionFailed`, `UiActionBlockedInFlight`, `UiActionRejected`, `UiActionNavigated`, `UiActionNavigationFailed`, `UiActionNavigationBlockedInFlight`, `uiNavigationIntentKind`, `intentDigestOf`
- **Scenario to Implement**: Build a `ZfaWidgetRegistry.defaultRegistry()`, register a custom `ZfaSlotBuilder` and `ZfaNodeBuilder`, render an unknown node and unknown slot (verifying `ZfaUnknownNode`, `ZfaUnknownSlot`, and `ZfaSlotDiagnostic`), and drive `UiActionDispatcher` through every `UiActionOutcome` variant (success, failure, blocked in-flight, rejected, navigation success/failure/blocked).
- **Assertions Required**:
  - `ZfaThemeScope` exposes tokens to descendant builders via `UiRenderContext`.
  - `ZfaContractMarker` wraps rendered nodes with their `contractId`.
  - `intentDigestOf` produces deterministic digests for identical intent maps.
  - Exhaustive `switch` over `UiActionOutcome` covers all 7 concrete subclasses.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify duplicate in-flight dispatch returns `UiActionBlockedInFlight` instead of double-invoking the handler.
  - Verify `uiNavigationIntentKind` maps malformed navigation payloads to `UiActionRejected`.

### REQ-11: Display, Interactive & Layout Node Builders

- **Package & Barrel(s)**: `zuraffa_ui` — `package:zuraffa_ui/dynamic_ui.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart`
- **Public Surface Covered**: `ZfaTextDisplay`, `ZfaBadgeDisplay`, `ZfaImageDisplay`, `ZfaPriceTagDisplay`, `ZfaIconDisplay`, `ZfaProgressDisplay`, `ZfaDividerDisplay`, `ZfaSpacerDisplay`, `ZfaAvatarDisplay`, `ZfaAlertDisplay`, `ZfaMetricDisplay`, `ZfaRatingDisplay`, `ZfaTemplateText`, `registerDisplayNodeBuilders`, `buildDisplayNode`, `formatZfaMoney`, `ZfaButtonNode`, `ZfaInputNode`, `ZfaToggleNode`, `ZfaSelectNode`, `ZfaSliderNode`, `ZfaPlaceholderNode`, `registerInteractiveNodeBuilders`, `buildInteractiveNode`, `isNodeVisible`, `buildLayoutNode`, `buildColumnNode`, `buildRowNode`, `buildStackNode`, `buildGridNode`, `buildCardNode`, `buildScrollNode`, `buildWrapNode`, `buildTabsNode`, `buildAccordionNode`, `visibleChildren`, `layoutChildren`, `zfaNavigationRailWidth`, `buildResponsiveScaffoldNode`
- **Scenario to Implement**: Render a comprehensive `UiScreenDocument` containing every display, interactive, and layout node type, exercising `formatZfaMoney` across currencies, `isNodeVisible` / `visibleChildren` toggling, and `buildResponsiveScaffoldNode` across narrow (mobile) and wide (desktop rail) constraints.
- **Assertions Required**:
  - Every display and interactive builder renders a widget carrying its `contractId`.
  - `formatZfaMoney` formats minor-unit amounts deterministically.
  - `visibleChildren` / `layoutChildren` drop hidden nodes without leaving blank gaps.
  - `zfaNavigationRailWidth` switches appropriately at responsive breakpoints.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify `ZfaImageDisplay` degrades gracefully when given an unresolvable URL offline.
  - Verify `ZfaRatingDisplay` clamps out-of-range ratings without throwing.

### REQ-12: Async Boundary, Slot, Collection Nodes & Live Renderer

- **Package & Barrel(s)**: `zuraffa_ui` — `package:zuraffa_ui/dynamic_ui.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart`
- **Public Surface Covered**: `ZfaAsyncBoundaryNode`, `registerAsyncBoundaryNodeBuilders`, `buildAsyncBoundaryNode`, `ZfaSlotNode`, `ZfaSlotParams`, `registerSlotNodeBuilders`, `buildSlotNode`, `ZfaCollectionRow`, `ZfaRowData`, `ZfaCollectionRows`, `ZfaRowScope`, `registerCollectionNodeBuilders`, `buildCollectionNode`, `plainCollectionItems`, `collectionEntityType`, `ZfaDataTableNode`, `buildDataTableNode`, `ZfaListViewNode`, `buildListViewNode`, `UiScreenRenderer`, `UiScreenLiveIssue`, `UiScreenLiveIssueKind`
- **Scenario to Implement**: Render `UiScreenRenderer.fromDocument`, `UiScreenRenderer.fromWire` (both valid and invalid JSON triggering `UiBoundaryErrorCard`), and `UiScreenRenderer.live` connected to `TestPatchLink`, streaming valid `UiScreenLivePatchFrame` deltas plus a malformed delta triggering `UiScreenLiveIssue`. Include an async boundary (loading/error/data), a slot with `ZfaSlotParams`, a `ZfaListViewNode`, and a `ZfaDataTableNode`.
- **Assertions Required**:
  - `ZfaRowScope` exposes per-row `ZfaRowData` to descendant display nodes.
  - `plainCollectionItems` and `collectionEntityType` extract collection metadata accurately.
  - Live patch frame updates visible text in place without remounting the entire screen.
  - Malformed live patch surfaces a typed `UiScreenLiveIssue` / `UiScreenLiveIssueKind`.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify `UiScreenRenderer.live` handles out-of-order patch revisions safely.
  - Verify `ZfaDataTableNode` handles empty rows without crashing column layout.

### REQ-13: X-Ray DevTools Seam & Diff Engine

- **Package & Barrel(s)**: `zuraffa_ui` — `package:zuraffa_ui/dynamic_ui.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart`
- **Public Surface Covered**: `ZfaXrayActionHandler`, `ZfaXrayElementActionHandler`, `ZfaXrayElementCapture`, `ZfaXraySurface`, `ZfaXrayHook`, `ZfaXrayActionHook`, `ZfaXrayProbe`, `ZfaXraySeam`, `ZfaXrayBuildMode`, `ZfaXrayCaptureContext`, `ZfaXrayBounds`, `ZfaXrayNodeSnapshot`, `ZfaXrayTreeSnapshot`, `ZfaXrayNodeChange`, `ZfaXrayNodeMove`, `ZfaXrayDiff`
- **Scenario to Implement**: Mount a screen with `ZfaXrayProbe`/`ZfaXraySeam`, register a `ZfaXrayActionHandler`, capture a `ZfaXrayTreeSnapshot` before and after updating state/reordering items, compute `ZfaXrayDiff` (`ZfaXrayNodeChange`, `ZfaXrayNodeMove`), and invoke the registered action hook.
- **Assertions Required**:
  - Captured `ZfaXrayNodeSnapshot` carries accurate `ZfaXrayBounds` and contract IDs.
  - `ZfaXrayDiff` detects added, removed, changed, and moved nodes deterministically.
  - `ZfaXrayBuildMode` and `ZfaXraySurface` classify the capture context cleanly.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify `ZfaXraySeam` stays inert/no-op in release-equivalent mode without allocating snapshots.
  - Verify diffing two identical `ZfaXrayTreeSnapshot` instances reports zero changes and zero moves.

### REQ-14: v7→v8 Migration Codemod API

- **Package & Barrel(s)**: `zuraffa_ui` — `package:zuraffa_ui/dynamic_ui.dart`
- **Target Example File(s)**: `example/lib/pages/ui_screen_migration.dart`, `example/test/example_verification_test.dart`
- **Public Surface Covered**: `UiV8Codemod`, `UiMigrationResult`, `UiMigrationDiagnostic` (+ Zorphy companions), `UiMigrationDiagnosticKind`
- **Scenario to Implement**: Pass a representative v7 `ShadNodeTree` JSON payload (and an already-migrated v8 payload plus malformed JSON) through `UiV8Codemod.migrate`, verifying idempotence, preserved `contractId`s, and structured `UiMigrationDiagnostic` records.
- **Assertions Required**:
  - Migrating a v7 document produces a valid `schemaVersion: 8` document passing `UiScreenBoundaryParser`.
  - Migrating the output a second time yields an identical document with zero new mutations.
  - Unsupported legacy nodes emit `UiMigrationDiagnostic` entries with accurate `UiMigrationDiagnosticKind` values.
  - Companion `copyWith`/equality/wire round-trips pass on `UiMigrationDiagnostic`.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify invalid JSON input returns a structured failure result rather than throwing `FormatException`.
  - Check whether unknown legacy props preserve or drop contract IDs.

### REQ-15: Slice Preview Protocol & Canonical Receipt Digest

- **Package & Barrel(s)**: `zuraffa_ui` — `package:zuraffa_ui/slice_preview.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart`
- **Public Surface Covered**: `SlicePreviewSeverity`, `SlicePreviewDiagnosticCode`, `SlicePreviewDiagnostic` (+ Zorphy companions), `SlicePreviewHost`, `SlicePreviewVerdict`, `SlicePreviewReceipt`, `SlicePreviewInteractionRecord` (+ Zorphy companions), `slicePreviewRendererVersion`, `slicePreviewReceiptSchema`, `SlicePreviewResolvedRoute`, `SlicePreviewResolution`, `SlicePreviewResolver`, `SliceScenario`, `SlicePreviewScenarioState`, `SlicePreviewRoute`, `SlicePreviewAssets`, `SlicePreviewSpec`, `canonicalJson`, `stableDigest`
- **Scenario to Implement**: Construct a `SlicePreviewSpec` with routes and `SliceScenario` states, resolve it against in-memory `SlicePreviewAssets` using `SlicePreviewResolver` (both valid and missing-document error case), build a `SlicePreviewReceipt` with `SlicePreviewInteractionRecord` entries and `SlicePreviewVerdict`, and verify `canonicalJson` and `stableDigest` determinism regardless of map key insertion order.
- **Assertions Required**:
  - `SlicePreviewResolver` produces `SlicePreviewResolvedRoute` on valid assets and `SlicePreviewDiagnostic` (`SlicePreviewDiagnosticCode`, `SlicePreviewSeverity`) on missing assets.
  - `canonicalJson` outputs identical strings for maps with reversed key order.
  - `stableDigest` produces identical hashes across repeated calls.
  - `slicePreviewRendererVersion` and `slicePreviewReceiptSchema` are non-empty constants.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify `canonicalJson` handles nested lists/maps and null values consistently.
  - Verify `SlicePreviewDiagnostic` and `SlicePreviewInteractionRecord` Zorphy companion wire round-trips pass.

### REQ-16: Pure-Dart AST Facade Closure

- **Package & Barrel(s)**: `zuraffa_ui` — `package:zuraffa_ui/ast.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart` (plus static import check)
- **Public Surface Covered**: All 15 re-exported `package:zuraffa_ast` libraries (`ui_contract_id`, `ui_contract_patch_frame`, `ui_intent_template`, `ui_localization`, `ui_node`, `ui_projection_guard`, `ui_screen_document`, `ui_screen_live_patch_frame`, `ui_style`, `ui_wire_result`, `zfa_breakpoint`, `zfa_binding_uri`, `ui_screen_boundary_parser`, `ui_action_template`, `ui_schema_version`)
- **Scenario to Implement**: Import `package:zuraffa_ui/ast.dart` without importing `flutter`, decode a `UiScreenDocument`, apply a `UiScreenPatchFrame`, and confirm the transitive import closure contains zero Flutter SDK libraries.
- **Assertions Required**:
  - Parsing `lib/ast.dart` exports confirms all 15 `package:zuraffa_ast/...` targets resolve.
  - Round-tripping `UiScreenDocument.fromWire` + `UiScreenPatchFrame.apply` works without any Flutter binding initialized.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Guard against any accidental Flutter-bound file (e.g., `ui_theme_tokens.dart`) leaking into `lib/ast.dart`.

### REQ-17: Subprocess v8 Migration CLI (`bin/migrate_ui_v8.dart`)

- **Package & Barrel(s)**: `zuraffa_ui` — `bin/migrate_ui_v8.dart`
- **Target Example File(s)**: `example/test/example_verification_test.dart`
- **Public Surface Covered**: `bin/migrate_ui_v8.dart` (`--help`/`-h`, `--apply`, `--in-place`, `--out-dir`, `--screen-id`, `--title`, `--json`, `--strict`)
- **Scenario to Implement**: Spawn `dart run bin/migrate_ui_v8.dart` in a temp directory covering: `--help`, dry-run (must not modify source), `--apply --out-dir <out>`, `--apply --in-place` (must write `<file>.v7.bak` backup), `--screen-id`/`--title` overrides, `--json` machine-readable output, `--strict` (exit 2 on manual work), second-run idempotence, missing path (exit 66), unknown flag and mutually exclusive `--in-place` + `--out-dir` (exit 64).
- **Assertions Required**:
  - Exit codes match documented contract (`0`, `2`, `64`, `66`).
  - Dry-run leaves disk untouched; `--in-place` writes valid `.v7.bak` rollback bytes.
  - `--json` stdout parses cleanly with `jsonDecode`.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Check whether `executables:` in `pubspec.yaml` omits `migrate_ui_v8` (flag if consumers expect `dart pub global run zuraffa_ui:migrate_ui_v8`).
  - Check exit code when `--out-dir` contains nested subdirectories.

### REQ-18: `zuraffa_ast` Document, Nodes, Patches, Morphing & Zorphy Companions

- **Package & Barrel(s)**: `zuraffa_ast` — `package:zuraffa_ast/zuraffa_ast.dart`
- **Target Example File(s)**: `packages/zuraffa_ast/example/bin/zuraffa_ast_example.dart`
- **Public Surface Covered**: `ContractId`, `UiPatchOp`, `UiPatchTargetMissing`, `UiPatchFieldNotSettable`, `UiScreenPatchFrame`, `IntentTemplate`, `LocalizationKey`, `LocalizationCatalog`, `UiNode`, `LayoutUiNode`, `ZfaColumnNode`, `ZfaRowNode`, `ZfaStackNode`, `ZfaGridNode`, `ZfaCardNode`, `ZfaWrapNode`, `ZfaTabsNode`, `ZfaAccordionNode`, `ZfaScrollNode`, `ZfaResponsiveScaffoldNode`, `DisplayUiNode`, `ZfaTextNode`, `ZfaBadgeNode`, `ZfaImageNode`, `ZfaPriceTagNode`, `ZfaIconNode`, `ZfaProgressNode`, `ZfaDividerNode`, `ZfaSpacerNode`, `ZfaAvatarNode`, `ZfaAlertNode`, `ZfaMetricNode`, `ZfaRatingNode`, `InteractiveUiNode`, `CollectionUiNode`, `SlotUiNode`, `AsyncBoundaryUiNode`, all 26 `*Morphing` mixins, `ProjectionViolation`, `ProjectionGuard`, `UiScreenDocument`, `UiScreenLivePatchFrame`, `UiStyle`, `UiBreakpointStyles`, `WireViolation`, `WireResult`, `WireOk`, `WireErr`, `isJsonSafe`, `jsonValueEquals`, `jsonValueHash`, `ZfaBreakpoint`, plus all 32 Zorphy companion parents (121 companions)
- **Scenario to Implement**: Build a standalone pure-Dart example package (`packages/zuraffa_ast/example/`) that constructs a multi-node `UiScreenDocument` covering every `UiNode` variant, runs `fromWire`/`toWire` round-trips, verifies null-clearing `copyWith`, applies `UiScreenPatchFrame` (valid op + `UiPatchTargetMissing` + `UiPatchFieldNotSettable`), wraps a `UiScreenLivePatchFrame`, validates `ContractId`, `IntentTemplate`, `LocalizationCatalog`, `ProjectionGuard`, `WireResult`, `isJsonSafe`/`jsonValueEquals`/`jsonValueHash`, and exercises `*Morphing` helpers.
- **Assertions Required**:
  - Every `UiNode` variant survives `toWire()` → `fromWire()` with equality intact.
  - Nullable field clearing works via generated `copyWith` on representative AST nodes.
  - `ProjectionGuard` rejects disallowed attributes with `ProjectionViolation`.
  - `UiScreenPatchFrame` returns typed errors for missing target and non-settable field.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Check `packages/zuraffa_ast/example/` lacks `pubspec.yaml` and runnable Dart entrypoint.
  - Verify `isJsonSafe` rejects `double.nan` / `double.infinity` and `jsonValueEquals` handles nested maps/lists.

### REQ-19: `zuraffa_ast` Binding URIs, Boundary Parser, Action Template & Schema

- **Package & Barrel(s)**: `zuraffa_ast` — `package:zuraffa_ast/zuraffa_ast.dart`
- **Target Example File(s)**: `packages/zuraffa_ast/example/bin/zuraffa_ast_example.dart`
- **Public Surface Covered**: `ZfaBindingUri`, `ZfaStoreBindingUri`, `ZfaStoreQueryBindingUri`, `ZfaUiBindingUri`, `ZfaDomainBindingUri`, `ZfaLocalBindingUri`, `ZfaInvalidBindingUri`, `normalizeJsonPointer`, `encodeJsonPointer`, `isValidJsonPointer`, `UiScreenBoundaryParser`, `UiActionContext`, `UiActionTemplateResult`, `UiActionTemplateOk`, `UiActionTemplateViolations`, `UiActionTemplate`, `UiScreenSchemaVersion`, `uiDesignTokenNames`, `uiSupportedIcons`, `uiScreenJsonSchema`
- **Scenario to Implement**: Parse all valid binding URI schemes (`store:`, `store-query:`, `ui:`, `domain:`, local) plus invalid strings yielding `ZfaInvalidBindingUri`; test JSON pointer encoding/normalization; validate documents against `UiScreenBoundaryParser` including depth/node/collection cap breaches and schemaVersion 1..8 negotiation; interpolate `UiActionTemplate` with `UiActionContext`; inspect `uiDesignTokenNames`, `uiSupportedIcons`, and `uiScreenJsonSchema`.
- **Assertions Required**:
  - All 6 `ZfaBindingUri` concrete variants are exercised and match exhaustively.
  - `encodeJsonPointer` escapes `/` as `~1` and `~` as `~0`.
  - `UiScreenBoundaryParser` rejects `schemaVersion > 8`, depth > 32, and nodes > 500 without throwing.
  - `uiScreenJsonSchema` contains `$defs` entries matching `UiNode` variants.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify `UiActionTemplate` rejects unresolved `${...}` placeholders with `UiActionTemplateViolations`.
  - Verify `UiScreenBoundaryParser` rejects unknown `nodeType` values even outside strict mode.

### REQ-20: `zuraffa_ui_testing` Contract-ID & Live-Patch Test Harness

- **Package & Barrel(s)**: `zuraffa_ui_testing` — `package:zuraffa_ui_testing/zuraffa_ui_testing.dart`
- **Target Example File(s)**: `packages/zuraffa_ui_testing/example/pubspec.yaml`, `packages/zuraffa_ui_testing/example/test/example_verification_test.dart`
- **Public Surface Covered**: `TestPatchLink`, `NoopZfaController`, `walkUiNodes`, `catalogWithText`, re-exported `package:zuraffa_ui/src/slice_preview/contract_receipt_roles.dart`
- **Scenario to Implement**: Create a standalone pub.dev-compliant `packages/zuraffa_ui_testing/example/` package that builds a sample `UiScreenDocument` using `catalogWithText`, traverses every node with `walkUiNodes`, drives `UiScreenRenderer.live` with `TestPatchLink` and `NoopZfaController`, and asserts contract receipt roles.
- **Assertions Required**:
  - `walkUiNodes` visits nested layout/collection children deterministically.
  - `TestPatchLink` delivers scripted patch frames and closes cleanly on dispose.
  - `NoopZfaController` accepts dispatches without throwing.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Check `packages/zuraffa_ui_testing/example/` lacks `pubspec.yaml` and runnable tests.
  - Check whether `contract_receipt_roles.dart` re-export accidentally exposes internal `src/` symbols not documented in `zuraffa_ui_testing`.

## 5. Public API Coverage Accounting

| Package | Barrel | Total Symbols | Primary Symbols | Zorphy Companions (Parents) | Covered by REQs | Unaccounted |
| ------- | ------ | ------------- | --------------- | --------------------------- | --------------- | ----------- |
| `zuraffa_ui` | `zuraffa_ui.dart` | 34 | 34 | 0 (0) | `REQ-01..REQ-03` | `0` |
| `zuraffa_ui` | `zfa.dart` | 798 | 779 | 19 (6: `ShadForm`, `UiColorToken`, `UiMigrationDiagnostic`, `UiSpacing`, `UiTypographyToken`, `ZfaForm`) | `REQ-04..REQ-14` | `0` |
| `zuraffa_ui` | `dynamic_ui.dart` | 132 | 115 | 17 (4: `UiColorToken`, `UiMigrationDiagnostic`, `UiSpacing`, `UiTypographyToken`) | `REQ-09..REQ-14` | `0` |
| `zuraffa_ui` | `slice_preview.dart` | 29 | 19 | 10 (2: `SlicePreviewDiagnostic`, `SlicePreviewInteractionRecord`) | `REQ-15` | `0` |
| `zuraffa_ui` | `ast.dart` | 0 (15 ext re-exports) | 0 | 0 (0) | `REQ-16` | `0` |
| `zuraffa_ui` | CLI `bin/migrate_ui_v8.dart` | 1 entrypoint | 1 | 0 (0) | `REQ-17` | `0` |
| `zuraffa_ast` | `zuraffa_ast.dart` | 218 | 97 | 121 (32: `UiScreenDocument`, `UiNode`, `UiStyle`, `UiBreakpointStyles`, `LayoutUiNode`, `DisplayUiNode`, `InteractiveUiNode`, `CollectionUiNode`, `SlotUiNode`, `AsyncBoundaryUiNode`, 22 `Zfa*Node` subtypes) | `REQ-18..REQ-19` | `0` |
| `zuraffa_ui_testing` | `zuraffa_ui_testing.dart` | 4 (1 ext re-export) | 4 | 0 (0) | `REQ-20` | `0` |

## 6. Gap & Workaround Log

| Req ID | Owning Repo | Misfire Summary | Issue (`/oracle-create-issue`) | Workaround / Status |
| ------ | ----------- | --------------- | ------------------------------ | ------------------- |
| REQ-02 | `arrrrny/zuraffa_ui` | `ZfaToast` is not exported from `lib/zuraffa_ui.dart` (`lib/src/identified/components/zfa_toaster.dart`), even though `ZfaToaster.of(context).show(...)` documents and requires `ZfaToast` (`ShadToast`). | https://github.com/arrrrny/zuraffa_ui/issues/448 | Import `package:zuraffa_ui/zfa.dart show ZfaToast;` in `example/lib/certified_shell_demo.dart` and `example/test/suites/req_01_08.dart`; tracked in `.workarounds/zfa-toast-barrel-export/workaround.md`. |
| REQ-03 | `arrrrny/zuraffa_ui` | `ZfaContextMenuSurface` (`lib/src/identified/components/zfa_context_menu.dart`) wraps controlled-only `ShadContextMenu` instead of `ShadContextMenuRegion`, so right-click/long-press never opens the menu. | https://github.com/arrrrny/zuraffa_ui/issues/449 | Drive `ZfaContextMenuSurface(visible: ...)` via a secondary-tap `GestureDetector` wrapper in `example/lib/certified_workspace_demo.dart`; tracked in `.workarounds/zfa-context-menu-region/workaround.md`. |
| REQ-18 | `arrrrny/zorphy` | Generated `*CopyWith` abstract interfaces omit the `_sentinel` default, causing `avoid_redundant_argument_values` false positives on valid null-clearing `copyWith(field: null)` calls under `very_good_analysis`. | https://github.com/arrrrny/zorphy/issues/1387 | Added targeted `// ignore: avoid_redundant_argument_values` comments on the 3 null-clearing `copyWith` assertions in `packages/zuraffa_ast/example/bin/zuraffa_ast_example.dart`; tracked in `.workarounds/zorphy-copywith-null-lint/workaround.md`. |
