# Chore Assessment: Split context_menu.dart into cohesive ≤600-LOC part files

- **Slug**: context-menu-split
- **Created**: 2026-12-25T16:05:00Z
- **Source**: https://github.com/arrrrny/zuraffa_ui/issues/298
- **Verdict**: in scope
- **Size**: small

## Report (verbatim or summarized)

Chore #298 (parent epic #286): bring `lib/src/components/context_menu.dart` (1095 LOC) under the ecosystem's strict 600-LOC ceiling on hand-written `.dart` files by extracting cohesive sibling `part`/`part of` files under `lib/src/components/context_menu/` (target 200–500 LOC per file, hard cap 600), keeping `context_menu.dart` the single library root so zero public import paths, exported symbols, or API signatures change.

## Summary

A pure mechanical split: the four top-level symbols (`ShadContextMenuRegion` + `_ShadContextMenuRegionState`, `ShadContextMenu` + `ShadContextMenuState` + the `ShadContextMenuController` typedef, and `ShadContextMenuItemVariant` + `ShadContextMenuItem` + `_ShadContextMenuItemState` + `_shortcutLabel`) move verbatim into three part files grouped by widget responsibility. No logic is moved, renamed, or reformatted; the root keeps the full import block and becomes the library root with `part` directives only. It is a chore (refactor), not a bug (nothing broken) or a feature (no new capability).

## Constitution Check

No `.specify/constitution.md` exists in the repo, so no repo-specific constitution principles bind this chore. The fleet rules apply and are honored: no public API/import-path change, scope limited to this single file split, no gate widening, no generated-file edits.

## Affected Paths

- `lib/src/components/context_menu.dart` — library root; becomes imports + `part` directives (was 1095 LOC, will be ~22).
- `lib/src/components/context_menu/region.dart` (new) — `kContextMenuGroupId`, `ShadContextMenuRegion`, `_ShadContextMenuRegionState` (source lines 20–239).
- `lib/src/components/context_menu/menu.dart` (new) — `ShadContextMenuController` typedef, `ShadContextMenu`, `ShadContextMenuState` (source lines 241–633).
- `lib/src/components/context_menu/item.dart` (new) — `ShadContextMenuItemVariant`, `ShadContextMenuItem`, `_ShadContextMenuItemState`, `_shortcutLabel` (source lines 635–1095).
- `mutation-scope.xml` — register the 3 new part files (mirrors the #301 select.dart split entries; `mutation-weights.txt` is not committed in this repo).

## Proposed Approach

**Preferred**: follow the repo's established `part` split pattern (see `lib/src/components/form/fields/select.dart` + `select/single.dart` from #301). The root keeps its exact import block (lines 1–17) plus its existing external `part '../presentation/controllers/context_menu_controller.dart';` and gains three `part 'context_menu/<name>.dart';` lines. Each part file opens with `part of '../context_menu.dart';` and contains the verbatim source line ranges, sharing the root's imports and private namespace (parts need no own imports). Cross-part references (e.g. `ShadContextMenuState` → `ShadContextMenuItem`) resolve within the single library.

**Alternatives**: one file per symbol (7 files) — more files than needed and several would fall under the 200-LOC target; rejected. A single non-part extraction — would break the library-root requirement; rejected.

**Paths likely to change**: `lib/src/components/context_menu.dart`, the 3 new part files, `mutation-scope.xml`.

**Verification to run**:
- `wc -l` on root + parts — all ≤600 (target 200–500).
- lossless move check: each part's body equals its source line range, root header equals source lines 1–18.
- `flutter format --output=none --set-exit-if-changed .`
- `flutter analyze --fatal-infos`
- `dart run api_summary --check` (public API unchanged)
- line coverage ≥ 62 (`coverage-floor.txt`)
- `flutter test --concurrency=2` (full suite once, before final push)

## Risks & Considerations

- Dart parts share the root's imports/namespace — a missed import would be a compile error (caught by analyze), not a silent behavior change.
- The root's `dart:async` import is currently unused by any symbol but is kept byte-identical to preserve the base analyzer state.
- Mutation coverage: the 3 new part files must be in `mutation-scope.xml` or the mutation gate skips them (per the #301 precedent).

## Open Questions

- None. The issue carries a rigid implementation plan and explicit acceptance criteria; no `[NEEDS CLARIFICATION]` items.
