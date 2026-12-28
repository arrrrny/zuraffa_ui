# Workaround: `zfa-context-menu-region`

## Issue

- **GitHub issue**: https://github.com/arrrrny/zuraffa_ui/issues/449
- **Owning repo**: `arrrrny/zuraffa_ui`
- **Source**: `EXAMPLE_PLAN.md` (`REQ-03: Certified Workspace & Navigation Chrome`)

## Why (Misfire + Root Cause)

`ZfaContextMenuSurface` documents `"right-click/long-press [child] to open
[items]"`, but `lib/src/identified/components/zfa_context_menu.dart` delegates
to `ShadContextMenu` (controlled-only popover menu) instead of
`ShadContextMenuRegion` (which attaches secondary-click / long-press gesture
handling). Right-clicking `ZfaContextMenuSurface` never opens the menu.

## What Changed

- `example/lib/certified_workspace_demo.dart`: tracks `_contextMenuVisible` and
  opens/closes `ZfaContextMenuSurface(visible: _contextMenuVisible, ...)` from a
  secondary-tap `GestureDetector` wrapper around the editor surface.

## Proper Implementation Plan

Update `ZfaContextMenuSurface.build` in
`lib/src/identified/components/zfa_context_menu.dart` to delegate to
`ShadContextMenuRegion`, and add widget tests confirming both right-click
opening and explicit `visible:` control.

## Exit Criteria

- [ ] `arrrrny/zuraffa_ui#449` lands and `ZfaContextMenuSurface` opens on
      right-click / long-press natively.
- [ ] The `_contextMenuVisible` state and secondary-tap `GestureDetector`
      workaround are removed from `example/lib/certified_workspace_demo.dart`.
- [ ] `flutter test --concurrency=2 test/example_verification_test.dart` passes
      in `example/`.
