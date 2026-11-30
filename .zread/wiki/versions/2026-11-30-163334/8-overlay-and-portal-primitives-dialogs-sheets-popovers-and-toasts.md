Overlay primitives are the components that escape the normal document flow of your widget tree and paint themselves above sibling content — modals that block interaction, edge-anchored sheets that slide in, anchored popovers that track a target, and transient toasts that surface notifications. In this package they are not four unrelated widgets but a layered family: a single **portal substrate** (`ShadPortal`) that lifts content into the `Overlay`, a **route-based** layer for modal dialogs and sheets, an **anchored** layer for popovers and tooltips, and an **in-tree stacking** layer for toasts. Understanding that layering is the key to reasoning about focus, dismissal, positioning, and animation across all of them.

Sources: [portal.dart](lib/src/raw_components/portal.dart#L132-L148), [dialog.dart](lib/src/components/dialog.dart#L22-L35), [toast.dart](lib/src/components/toast.dart#L23-L35)

## The Layered Architecture

The primitives divide cleanly along one question: **how does the overlay content get above the rest of the tree?** The answer determines everything else — whether the overlay participates in routing, whether it is anchored to a target widget, and how it is dismissed.

```mermaid
graph TD
    subgraph Routes["Navigator / PopupRoute layer"]
        Dlg["showShadDialog<br/>ShadDialogRoute"]
        Sht["showShadSheet<br/>(delegates to showShadDialog)"]
    end
    subgraph Portal["Portal substrate (Overlay layer)"]
        Portal["ShadPortal<br/>OverlayPortal + LayerLink"]
    end
    subgraph Anchored["Anchored widgets (use ShadPortal)"]
        Pop["ShadPopover"]
        Tip["ShadTooltip"]
    end
    subgraph Stack["In-tree Stack layer"]
        Tst["ShadToaster / ShadSonner"]
    end

    Sht --> Dlg
    Dlg --> Navigator[Navigator.push]
    Pop --> Portal
    Tip --> Portal
    Portal --> Overlay[Flutter Overlay]
    Tst --> Stack[Stack + ValueListenableBuilder]
```

The two modal primitives — dialogs and sheets — are **route-based**. `showShadDialog` pushes a custom `ShadDialogRoute` (a `PopupRoute`) onto the Navigator, and `showShadSheet` is a thin specialization that computes slide animations per edge and then delegates straight back to `showShadDialog`. Popovers and tooltips are **anchored**: both wrap their content in `ShadPortal`, which uses an `OverlayPortal` plus a `LayerLink` to position content relative to an anchor widget without disturbing layout. Toasts are the outlier — they do not use the Overlay at all, instead stacking the toast over `child` inside a `Stack` and driving visibility with `ValueNotifier`s.

Sources: [sheet.dart](lib/src/components/sheet.dart#L100-L138), [popover.dart](lib/src/components/popover.dart#L343-L357), [tooltip.dart](lib/src/components/tooltip.dart#L270-L295), [toast.dart](lib/src/components/toast.dart#L102-L112)

## Dialogs: The Modal Route Primitive

A dialog is presented imperatively through `showShadDialog<T>`, which returns a `Future<T?>` that resolves when the route is dismissed. The function reads the current `ShadTheme`, selects either the primary or alert dialog theme based on a `ShadDialogVariant`, and derives its enter/exit animations from the theme unless you override them. The default animation is a combined fade and scale-in from `0.95` to `1.0`, and — notably — the transition duration is computed dynamically as the maximum completion time across all effects, so the route's timing always matches the animation you supply.

| Parameter | Default | Role |
|---|---|---|
| `barrierDismissible` | `true` | Tap-outside closes the dialog |
| `barrierColor` | `0xcc000000` | Scrim color behind the modal |
| `useRootNavigator` | `true` | Route pushed on the root navigator |
| `variant` | `ShadDialogVariant.primary` | Selects primary vs alert theme |
| `opaque` | `false` | When `false`, host `viewInsets` stay reachable for keyboard-aware content |
| `animateIn` / `animateOut` | fade + scale | Override theme transitions |

The `ShadDialogRoute` itself extends `PopupRoute` and adds a `reverseTransitionDuration` (Flutter's stock `PopupRoute` lacks a symmetric reverse timing), defaulting both directions to 200 ms and rendering a `FadeTransition` when no custom `transitionBuilder` is given. The `ShadDialog` widget is the visual body, offering `.primary`, `.alert`, and `.raw` named constructors over a shared parameter set covering title, description, actions, close icon, and pinning flags.

Sources: [dialog.dart](lib/src/components/dialog.dart#L91-L199), [dialog.dart](lib/src/components/dialog.dart#L202-L333)

## Sheets: Edge-Anchored Modals Built on the Dialog Route

A sheet is a modal that slides in from one of four edges. Rather than reimplement routing, `showShadSheet` builds a per-side `SlideEffect` pair — entering from `Offset(0, 1)` for the bottom, `Offset(1, 0)` for the right, and so on — then calls `showShadDialog` with those animations. This means a sheet inherits the dialog's barrier, dismissal, and transition machinery wholesale; the only genuinely new concerns are the edge, keyboard insets, and drag-to-dismiss.

The sheet's keyboard handling is a distinctive detail: it reads `MediaQuery.viewInsetsOf`, wraps the content in an `AnimatedPadding` for the relevant edge, and removes those insets from the child `MediaQuery` so the sheet body itself does not double-apply the padding. The side is propagated downward through `ShadSheetInheritedWidget`, and the `ShadSheetSide` enum exposes helpers (`isVertical`, `toAlignment`, `toEdgeAlignment`) that the layout and gesture layers consume.

Beyond the imperative `showShadSheet`, sheets support an inline expandable mode driven by `ShadSheetController` — a `ChangeNotifier` exposing a `size` ratio in `[0.0, 1.0]` with `animateTo` and `jumpTo` methods that mirror `DraggableScrollableController` semantics. Drag dismissal is wired through `ShadSheetGestureDetector`, which selects a `VerticalDragGestureRecognizer` for top/bottom sheets and a horizontal recognizer for left/right based on `side.isVertical`. The default timing constants match Material's `BottomSheet` — 250 ms enter, 200 ms exit, on an M3 `emphasizedDecelerate` curve.

| Side | Enter offset | Exit offset | Gesture axis |
|---|---|---|---|
| `top` | `Offset(0, -1)` | → `Offset(0, -1)` | Vertical |
| `bottom` | `Offset(0, 1)` | → `Offset(0, 1)` | Vertical |
| `left` | `Offset(-1, 0)` | → `Offset(-1, 0)` | Horizontal |
| `right` | `Offset(1, 0)` | → `Offset(1, 0)` | Horizontal |

Sources: [sheet.dart](lib/src/components/sheet.dart#L17-L138), [sheet.dart](lib/src/components/sheet.dart#L171-L223), [sheet.dart](lib/src/components/sheet.dart#L251-L297), [sheet.dart](lib/src/components/sheet.dart#L1745-L1760)

## Popovers and the Portal Substrate

The `ShadPortal` is the shared engine beneath every anchored overlay. It combines a `CompositedTransformTarget` (owning a `LayerLink`) with an `OverlayPortal` (controlled by an `OverlayPortalController`): the child stays in the normal tree as the anchor target, while the `portalBuilder` content is lifted into the nearest `Overlay`. Positioning is delegated to one of three sealed anchor types.

```mermaid
graph LR
    A["ShadAnchorBase (sealed)"]
    A --> Auto["ShadAnchorAuto<br/>inferred + fallback"]
    A --> Manual["ShadAnchor<br/>child/overlay alignment"]
    A --> Global["ShadGlobalAnchor<br/>absolute offset"]
    Auto --> Calc["_computeTargetForAnchor<br/>math on RenderBox"]
    Manual --> Follower["CompositedTransformFollower"]
    Global --> Delegate["ShadPositionDelegate<br/>CustomSingleChildLayout"]
```

`ShadAnchorAuto` is the smart default: it computes the overlay's global position from the target `RenderBox`, the overlay size, and resolved follower/target alignments, and — crucially — subscribes to `ScrollNotification`s so the popover repositions as the anchor scrolls, with an optional `fallback` anchor used when the primary position would overflow the screen vertically. `ShadAnchor` uses a plain `CompositedTransformFollower` with manual child/overlay alignments, and `ShadGlobalAnchor` positions at an absolute global offset via `ShadPositionDelegate`.

`ShadPopover` builds directly on this substrate. It manages visibility through a `ShadPopoverController` (a `ChangeNotifier` with `show`/`hide`/`toggle`), drives an `AnimationController` for its effects, traps focus inside the popover with a `FocusScope`, closes on Escape via `CallbackShortcuts`, and — when `closeOnTapOutside` is set — wraps the content in a `TapRegion` whose `groupId` distinguishes inside-taps from outside-taps. The default anchor is an `ShadAnchorAuto(offset: (0, 4))` with a flipped fallback for when there is no room below. `ShadTooltip` reuses the exact same `ShadPortal` pattern, differing mainly in its hover/long-press triggers and muted text styling.

Sources: [portal.dart](lib/src/raw_components/portal.dart#L4-L130), [portal.dart](lib/src/raw_components/portal.dart#L283-L313), [portal.dart](lib/src/raw_components/portal.dart#L471-L494), [popover.dart](lib/src/components/popover.dart#L15-L45), [popover.dart](lib/src/components/popover.dart#L270-L367)

## Toasts: In-Tree Stacking Notifications

Toasts break from the Overlay model entirely. `ShadToaster` is a `StatefulWidget` that wraps its `child` in a `Stack`, placing the child at the bottom and a `ValueListenableBuilder`-driven toast on top. Visibility is tracked with two `ValueNotifier`s — one for whether a toast is shown, one for which toast — and an `AnimationController` plus a `Timer` handle the enter animation and auto-dismiss (default 5 seconds via `kDefaultToastDuration`). Descendants reach the controller through `ShadToaster.of(context)`, which reads a `ShadToasterScope` inherited widget and throws a descriptive `FlutterError` if no toaster is mounted.

There are two distinct toast systems in the codebase. The single-toast `ShadToaster` shows one notification at a time, while `ShadSonner` is a **stacking** toaster that keeps a list of `ToastInfo` records, caps the visible count (`visibleToastsAmount`, default 3), temporarily hides the oldest when the cap is exceeded, and returns an identifier from `show` so individual toasts can be dismissed by id. Both share the `ShadToast` widget and its `ShadToastVariant` (primary/destructive) enum, and both derive their slide-in direction from the toast's `alignment` — sliding up from the bottom, down from the top, or in from the sides.

| Aspect | `ShadToaster` | `ShadSonner` |
|---|---|---|
| Concurrency | One toast at a time | Stacked, up to `visibleToastsAmount` |
| Show API | `show(ShadToast)` | `show(ShadToast) → Object? id` |
| Dismissal | `hide({animate})` | `hide(id)` per toast |
| Default duration | 5 s | 5 s |
| Positioning | `Stack` + `alignment` | `Stack` + stack layout |

Sources: [toast.dart](lib/src/components/toast.dart#L14-L96), [toast.dart](lib/src/components/toast.dart#L280-L321), [sonner.dart](lib/src/components/sonner.dart#L165-L255)

## Choosing the Right Primitive

The decision tree follows directly from the interaction you need. If the user must acknowledge or complete something before continuing, reach for a **dialog** — it is modal, blocks the tree, and returns a result. If the content is edge-anchored and benefits from drag-to-dismiss or a size ratio (a mobile-style bottom panel), use a **sheet**, remembering it is a dialog underneath. If the overlay must track a specific on-screen widget and reposition on scroll or resize, use a **popover** (or tooltip for hover hints), which is the only family that stays anchored via the portal substrate. If the message is transient and non-blocking, use a **toast** — `ShadToaster` for a single status line, `ShadSonner` when multiple notifications must stack.

| Need | Primitive | Mechanism | Blocks interaction? |
|---|---|---|---|
| Confirm / form modal | `showShadDialog` | `PopupRoute` | Yes |
| Edge panel / mobile sheet | `showShadSheet` | Dialog route + slide | Yes |
| Anchored, scroll-following | `ShadPopover` | `ShadPortal` + Overlay | No |
| Hover/focus hint | `ShadTooltip` | `ShadPortal` + Overlay | No |
| Transient status | `ShadToaster` | `Stack` | No |
| Stacked notifications | `ShadSonner` | `Stack` + list | No |

Sources: [dialog.dart](lib/src/components/dialog.dart#L91-L137), [sheet.dart](lib/src/components/sheet.dart#L100-L138), [popover.dart](lib/src/components/popover.dart#L47-L69), [toast.dart](lib/src/components/toast.dart#L23-L59)

## The Certified Skin-Lane Wrappers

Skins that import only the certified barrel `package:zuraffa_ui/zuraffa_ui.dart` do not touch the raw `Shad*` names directly — the barrel exports identified `Zfa*` wrappers instead. For overlays, three certified components exist: `ZfaDialog`, `ZfaSheet`, and `ZfaToaster`, each mixing in `ZfaContract` with a stable `contractId` (`zfa.dialog`, `zfa.sheet`, `zfa.toaster`). `ZfaDialog.show` wraps `showShadDialog` and additionally places a chrome-neutral Flutter `Dialog` around the content so canonical `byType(Dialog)` test scopes resolve. `ZfaToaster.of` deliberately reuses `ShadToaster.of` as the same seam, so toasts still flow through certified names. Note that `ZuraffaApp` already mounts a toaster through the engine shell, so most skins never construct `ZfaToaster` themselves.

Sources: [zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L19), [zfa_dialog.dart](lib/src/identified/components/zfa_dialog.dart#L23-L70), [zfa_toaster.dart](lib/src/identified/components/zfa_toaster.dart#L22-L50)

## Where to Go Next

Having mapped the overlay family, continue with [Data Display: Tables, Tabs, Menus and Sticky Section Lists](9-data-display-tables-tabs-menus-and-sticky-section-lists) for the remaining in-tree display components, or return to [Component Catalog: Buttons, Cards, Inputs and Overlays](6-component-catalog-buttons-cards-inputs-and-overlays) for the broader catalog. To understand how the `Zfa*` wrappers and their `ZfaContract` protocol certify these primitives, read [The Identified Layer: Certified Components and the Contract Protocol](12-the-identified-layer-certified-components-and-the-contract-protocol). For the theming hooks that drive each overlay's default animations and decorations, see [Theme Data, Color Schemes and Component Themes](15-theme-data-color-schemes-and-component-themes).