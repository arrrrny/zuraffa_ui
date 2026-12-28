# zuraffa_ui Example

Interactive Flutter catalog and headless offline verification suite for
`package:zuraffa_ui` covering all 5 public barrels (`zuraffa_ui.dart`,
`zfa.dart`, `dynamic_ui.dart`, `slice_preview.dart`, `ast.dart`) and the
`bin/migrate_ui_v8.dart` CLI (`REQ-01..REQ-17` in `../EXAMPLE_PLAN.md`).

Sibling package examples live alongside their respective publishable packages:

- [`packages/zuraffa_ast/example`](../packages/zuraffa_ast/example/README.md) (`REQ-18`, `REQ-19`)
- [`packages/zuraffa_ui_testing/example`](../packages/zuraffa_ui_testing/example/README.md) (`REQ-20`)

## Setup & Verification

```bash
# Resolve the workspace from repo root
flutter pub get

# Run formatting, analysis, and the headless verification suite
cd example
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --concurrency=2 test/example_verification_test.dart

# Launch the interactive catalog app (optional)
flutter run

# Run the v8 migration CLI directly from repo root
cd ..
dart run bin/migrate_ui_v8.dart --help
dart run bin/migrate_ui_v8.dart test/migration/fixtures/
```

No simulator, live backend, or external network credentials are required for
`test/example_verification_test.dart`.

## Requirements Coverage (`REQ-01..REQ-17`)

| Req ID | Barrel / Entrypoint | Feature Area | Key Surface | Status |
| ------ | ------------------- | ------------ | ----------- | ------ |
| REQ-01 | `zuraffa_ui.dart` | Certified Shell, Theme & Contract Audit | `ZuraffaApp`, `ZfaTheme`, `ZfaThemeData`, `ShadTheme`, `ZfaContract`, `ZfaContractViolation`, `ZfaAuditBus`, `ZfaViolationChrome`, `ZuraffaRouteObserver`, `SkinContractKit` | `PASS` |
| REQ-02 | `zuraffa_ui.dart` | Certified Action, Input & Overlay Components | `ZfaButton`, `ZfaButtonVariant`, `ZfaButtonSize`, `ZfaCard`, `ZfaInput`, `ZfaDialog`, `ZfaSheet`, `ZfaToaster`, `ZfaToasterState` | `WORKAROUND(arrrrny/zuraffa_ui#448)` |
| REQ-03 | `zuraffa_ui.dart` | Certified Workspace & Navigation Chrome | `ZfaCommand`, `ZfaCommandPalette`, `ZfaContextMenuSurface`, `ZfaContextMenuEntry`, `ZfaSplitPane`, `ZfaSplitPanePanel`, `ZfaTabStrip`, `ZfaTabStripTab`, `ZfaTabStripShortcuts`, `ZfaTitleBar`, `ZfaToolbar`, `ZfaToolbarItem`, `ZfaTreeView`, `ZfaTreeNode`, `ZfaSidebar` | `WORKAROUND(arrrrny/zuraffa_ui#449)` |
| REQ-04 | `zfa.dart` | Generated `Zfa*` Alias Layer & App Shell | `ZfaTextEditingController`, `ZfaBreakpoints`, `ZfaBreakpointTN..XXL`, `GlobalZfaLocalizations`, `RestorableZfaTabsController`, `ShadApp`, `ShadAppType`, `ShadScrollBehavior`, `ShadAppBuilder`, `applyGoogleFontToTextTheme`, `AnimateEffect`, `IntlTextDirection` | `PASS` |
| REQ-05 | `zfa.dart` | Engine Layout, Disclosure & Display Widgets | Catalog pages (`accordion`..`tooltip`), `ShadAccordionController`, empty `ShadTable` | `PASS` |
| REQ-06 | `zfa.dart` | Engine Forms, Inputs, Overlays & Feedback | Catalog form/overlay pages, `ZfaForm`/`ShadForm`, `showShadDialog`, `showShadSheet`, `ShadSonner`, `ShadToast`, `ShadStatesController` | `PASS` |
| REQ-07 | `zfa.dart` | Engine Themes, i18n, Raw Components & Utils | Named `ShadColorScheme`s, `GoogleFontTextStyle`, `omitFamilyAndPackage`, `GlobalShadLocalizations`, `AppLocaleUtils`, `ShadBorder*`, `ShadRoundedSuperellipseBorder`, paste-files listeners, `DoubleToPrecision`, `SizeEffect`, `PaddingEffect`, `ShadAnchor*`, `ShadPortal`, `ShadFocusable`, `ShadKeyboardToolbar`, `ShadAnimate`, `ShadAnimationBuilder` | `PASS` |
| REQ-08 | `zfa.dart` | Binding Expressions & Fault Diagnostics | `UiExpression`, `UiExpressionEvaluator`, `UiExpressionLimits`, `UiExpressionFault`, `ZfaBindingResolver`, `ZfaBindingFault` | `PASS` |
| REQ-09 | `dynamic_ui.dart` | Theme Tokens, Style Resolution & Boundary Error Card | `ZfaContrast`, `ZfaThemeTokens`, `ZfaResolvedStyle`, `UiColorToken`, `UiTypographyToken`, `UiSpacing`, `UiSpacingSteps`, `UiBreakpointStylesSelection`, `UiStyleResolution`, `UiBoundaryErrorCard`, `redactBoundaryActual` | `PASS` |
| REQ-10 | `dynamic_ui.dart` | Widget Registry, Theme Scope & Action Dispatch | `UiRenderContext`, `ZfaRowScopeData`, `ZfaContractMarker`, `ZfaThemeScope`, `ZfaWidgetRegistry`, `ZfaSlotDiagnostic`, `ZfaUnknownSlot`, `ZfaUnknownNode`, `ZfaIntentCodecRegistry`, `UiActionDispatcher`, all 7 `UiActionOutcome` variants, `uiNavigationIntentKind`, `intentDigestOf` | `PASS` |
| REQ-11 | `dynamic_ui.dart` | Display, Interactive & Layout Node Builders | All `Zfa*Display` widgets, `ZfaTemplateText`, `formatZfaMoney`, all interactive node builders, layout builders, `isNodeVisible`, `visibleChildren`, `layoutChildren`, `zfaNavigationRailWidth`, `buildResponsiveScaffoldNode` | `PASS` |
| REQ-12 | `dynamic_ui.dart` | Async Boundary, Slot, Collections & Live Renderer | `ZfaAsyncBoundaryNode`, `ZfaSlotNode`, `ZfaSlotParams`, `ZfaCollectionRow`, `ZfaRowData`, `ZfaCollectionRows`, `ZfaRowScope`, `plainCollectionItems`, `collectionEntityType`, `ZfaDataTableNode`, `ZfaListViewNode`, `UiScreenRenderer.fromDocument`/`.fromWire`/`.live`, `UiScreenLiveIssue`, `UiScreenLiveIssueKind` | `PASS` |
| REQ-13 | `dynamic_ui.dart` | X-Ray DevTools Seam & Diff Engine | `ZfaXrayActionHandler`, `ZfaXrayElementActionHandler`, `ZfaXrayElementCapture`, `ZfaXraySurface`, `ZfaXrayActionHook`, `ZfaXrayProbe`, `ZfaXraySeam`, `ZfaXrayBuildMode`, `ZfaXrayCaptureContext`, `ZfaXrayBounds`, `ZfaXrayNodeSnapshot`, `ZfaXrayTreeSnapshot`, `ZfaXrayNodeChange`, `ZfaXrayNodeMove`, `ZfaXrayDiff` | `PASS` |
| REQ-14 | `dynamic_ui.dart` | v7→v8 Migration Codemod API | `UiV8Codemod`, `UiMigrationResult`, `UiMigrationDiagnostic`, `UiMigrationDiagnosticKind` | `PASS` |
| REQ-15 | `slice_preview.dart` | Slice Preview Protocol & Canonical Receipt Digest | `SlicePreviewSeverity`, `SlicePreviewDiagnosticCode`, `SlicePreviewDiagnostic`, `SlicePreviewHost`, `SlicePreviewVerdict`, `SlicePreviewReceipt`, `SlicePreviewInteractionRecord`, `slicePreviewRendererVersion`, `slicePreviewReceiptSchema`, `SlicePreviewResolvedRoute`, `SlicePreviewResolution`, `SlicePreviewResolver`, `SliceScenario`, `SlicePreviewScenarioState`, `SlicePreviewRoute`, `SlicePreviewAssets`, `SlicePreviewSpec`, `canonicalJson`, `stableDigest` | `PASS` |
| REQ-16 | `ast.dart` | Pure-Dart AST Facade Closure | 15 exported pure-Dart AST libraries with zero Flutter dependency | `PASS` |
| REQ-17 | `bin/migrate_ui_v8.dart` | Subprocess v8 Migration CLI | `--help`, dry-run, `--apply --out-dir` (nested dirs), `--apply --in-place` (`.v7.bak`), `--screen-id`, `--title`, `--json`, `--strict` (exit 2), idempotence, exit codes 64/66 | `PASS` |

## Known Gaps & Workarounds

- **`arrrrny/zuraffa_ui#448`** (https://github.com/arrrrny/zuraffa_ui/issues/448) —
  `REQ-02`: `ZfaToast` is not exported from `lib/zuraffa_ui.dart`
  (`lib/src/identified/components/zfa_toaster.dart`), even though
  `ZfaToaster.of(context).show(...)` documents and requires `ZfaToast`.
  Workaround: `import 'package:zuraffa_ui/zfa.dart' show ZfaToast;` in
  `example/lib/certified_shell_demo.dart`; tracked in
  `.workarounds/zfa-toast-barrel-export/workaround.md`.
- **`arrrrny/zuraffa_ui#449`** (https://github.com/arrrrny/zuraffa_ui/issues/449) —
  `REQ-03`: `ZfaContextMenuSurface` delegates to controlled-only
  `ShadContextMenu` instead of `ShadContextMenuRegion`, so right-click and
  long-press never open the menu. Workaround: secondary-tap `GestureDetector`
  driving `ZfaContextMenuSurface(visible: ...)` in
  `example/lib/certified_workspace_demo.dart`; tracked in
  `.workarounds/zfa-context-menu-region/workaround.md`.
- **`arrrrny/zorphy#1387`** (https://github.com/arrrrny/zorphy/issues/1387) —
  `REQ-18` (in `packages/zuraffa_ast/example`): generated `*CopyWith` abstract
  interfaces omit the `_sentinel` default, triggering
  `avoid_redundant_argument_values` on valid null-clearing `copyWith(field: null)`
  calls under `very_good_analysis`. Tracked in
  `.workarounds/zorphy-copywith-null-lint/workaround.md`.
