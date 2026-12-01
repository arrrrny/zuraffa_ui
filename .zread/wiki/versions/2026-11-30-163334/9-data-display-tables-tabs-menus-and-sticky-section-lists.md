This page covers the **data-display family** of the Zuraffa UI component library: widgets whose primary job is to organize, navigate, and reveal collections of information rather than to collect input or trigger a single action. Five components anchor this family — `ShadTable` for two-dimensional grids, `ShadTabs` for parallel content panes, `ShadContextMenuRegion`/`ShadContextMenu` for contextual action menus, `ShadMenubar` for application-style menu bars, and `ShadStickySectionList` for sectioned scroll feeds with a single pinned header. Each is a thin, theme-aware wrapper over a Flutter primitive (or the `two_dimensional_scrollables` package), and each exposes a matching `ShadTheme` extension so its defaults can be tuned centrally. All five are re-exported from the `zfa` brand barrel, making them available through a single import.

Sources: [zfa.dart](lib/zfa.dart#L57-L90)

## The Data-Display Family at a Glance

Before diving into each widget, it helps to see how they relate. Every component in this family follows the same three-layer shape: a **public widget** that resolves per-instance properties against a **theme extension** (`ShadTableTheme`, `ShadTabsTheme`, etc.), which in turn is merged into the ambient `ShadTheme` data object. The widgets themselves delegate the heavy lifting — two-dimensional scrolling, popover anchoring, scroll-position measurement — to Flutter primitives or first-party raw components.

```mermaid
graph TD
    subgraph Public["Public Widgets (zfa barrel)"]
        T["ShadTable / ShadTableCell"]
        TB["ShadTabs / ShadTab"]
        CM["ShadContextMenuRegion / ShadContextMenu / ShadContextMenuItem"]
        MB["ShadMenubar / ShadMenubarItem"]
        SL["ShadStickySectionList / ShadListSection"]
    end
    subgraph Theme["Theme Extensions (merged into ShadTheme)"]
        TT["ShadTableTheme"]
        TBT["ShadTabsTheme"]
        CMT["ShadContextMenuTheme"]
        MBT["ShadMenubarTheme"]
        SLT["ShadStickySectionListTheme"]
    end
    subgraph Primitive["Underlying Engine"]
        TV["two_dimensional_scrollables TableView"]
        BTN["ShadButton (tab label / menu item)"]
        POP["ShadPopover + Portal (menu anchoring)"]
        LV["ListView.builder + RenderBox measurement"]
    end
    T --> TT
    TB --> TBT
    CM --> CMT
    MB --> MBT
    SL --> SLT
    T --> TV
    TB --> BTN
    CM --> POP
    MB --> POP
    SL --> LV
```

The following table summarizes the role, engine, and theme hook for each component so you can pick the right tool before reading the detailed sections.

| Component | Purpose | Engine / Primitive | Theme Extension |
|-----------|---------|--------------------|-----------------|
| `ShadTable` | 2D grid with header/footer, pinned rows/columns | `TableView` / `TableView.list` | `ShadTableTheme` |
| `ShadTabs` | Horizontal tab bar + content panes | `ShadButton.secondary` + `Column` | `ShadTabsTheme` |
| `ShadContextMenu` | Right-click / long-press action menu | `ShadPopover` + `TapRegion` | `ShadContextMenuTheme` |
| `ShadMenubar` | App-style horizontal menu bar | `ShadMenubarItem` → context menu | `ShadMenubarTheme` |
| `ShadStickySectionList` | Sectioned feed, one pinned header | `ListView.builder` + `RenderBox` | `ShadStickySectionListTheme` |

Sources: [table.dart](lib/src/components/table.dart#L153-L212), [tabs.dart](lib/src/components/tabs.dart#L67-L96), [context_menu.dart](lib/src/components/context_menu.dart#L242-L263), [menubar.dart](lib/src/components/menubar.dart#L36-L49), [sticky_section_list.dart](lib/src/components/sticky_section_list.dart#L79-L95)

## Tables: Two-Dimensional Data with `ShadTable`

`ShadTable` presents tabular data on a true two-dimensional scroll plane, built on the `two_dimensional_scrollables` package's `TableView`. Its defining design decision is the pair of constructors: `ShadTable(...)` builds cells **on demand** through a `builder` that receives a `TableVicinity` (row, column), while `ShadTable.list(...)` takes an explicit `Iterable<Iterable<ShadTableCell>>`. The on-demand form is intended for large datasets because the builder is invoked only for visible cells; the list form does eager work for every cell and asserts that `children` is non-empty. Both forms accept optional `header`/`footer` (list form) or `headerBuilder`/`footerBuilder` (builder form), and the effective row count is computed by adding one row each for a present header and footer.

Sources: [table.dart](lib/src/components/table.dart#L159-L267), [table.dart](lib/src/components/table.dart#L505-L508)

Cells are modeled by `ShadTableCell`, a `TableViewCell` subclass with three named constructors — `.header`, `.footer`, and the default `.cell` — plus a `.raw` constructor that takes an explicit `ShadTableCellVariant`. In `build`, each cell resolves its alignment, height (default `48`), padding (default horizontal `16`), and text style from the ambient `theme.tableTheme`, falling back to `theme.textTheme.muted` variants for header/footer weight. The table's own `build` method wires row and column spans: `_buildColumnSpan` defaults each column to a `FixedTableSpanExtent(100)` and attaches tap recognizers, while `_buildRowSpan` defaults each row to `FixedTableSpanExtent(48)`, draws the trailing border, and applies a hover highlight via a `ValueNotifier<int?>` guarded against the pointer-rebuild loop.

Sources: [table.dart](lib/src/components/table.dart#L32-L151), [table.dart](lib/src/components/table.dart#L524-L608), [table.dart](lib/src/components/table.dart#L496-L516)

```mermaid
flowchart LR
    A["ShadTable.list(children)"] --> E["effectiveRowCount = rows + header? + footer?"]
    B["ShadTable(builder)"] --> C["TableView.builder cellBuilder"]
    A --> D["TableView.list cells"]
    C -->|"index.row == 0"| H["headerBuilder"]
    C -->|"index.row == last"| F["footerBuilder"]
    C -->|"otherwise"| G["builder(vicinity row-1)"]
    D --> E
    C --> E
    E --> R["rowBuilder / columnBuilder from theme"]
```

The example app demonstrates the list form with a fixed header, a footer totaling amounts, and a `columnSpanExtent` callback that returns `FixedTableSpanExtent` or a `MaxTableSpanExtent` combining a fixed and remaining extent; the commented block below it shows the equivalent builder form. Row and column tap/secondary-tap callbacks, hover index reporting, pinned counts, and independent horizontal/vertical scroll controllers are all first-class parameters.

Sources: [table.dart](lib/src/components/table.dart#L669-L772), [table.dart](example/lib/pages/table.dart#L63-L113)

## Tabs: Parallel Content Panes with `ShadTabs`

`ShadTabs<T>` is generic over the tab value type and enforces an XOR invariant at construction: exactly one of `value` or `controller` must be supplied. Selection state lives in a `ShadTabsController<T>` (a `ChangeNotifier` whose `select` returns whether the value actually changed), with a `RestorableShadTabsController` enabling state restoration across rebuilds. When no controller is passed, the state creates and registers a restorable local controller; when a controller is later supplied externally, the local one is unregistered and disposed. The widget implements `PreferredSizeWidget`, computing its preferred height from the tallest tab so it can be dropped into an `AppBar.bottom`.

Sources: [tabs.dart](lib/src/components/tabs.dart#L19-L65), [tabs.dart](lib/src/components/tabs.dart#L73-L96), [tabs.dart](lib/src/components/tabs.dart#L182-L191), [tabs.dart](lib/src/components/tabs.dart#L207-L265)

The `build` method resolves decoration by merging three layers — a muted base `ShadDecoration`, the `tabsTheme.decoration`, and the widget's own — then assembles a `Row` of tabs (optionally wrapped in a horizontal `SingleChildScrollView` when `scrollable` is true). Content panes are rendered in a `Column`: the selected tab's content is shown, unselected panes are wrapped in `Offstage` (or removed entirely when `maintainState` is false), and each pane is a `FocusTraversalGroup` whose descendants are focusable only when selected. Each `ShadTab` label is itself a `ShadButton.secondary`, and `onMayChanged` calls `controller.select` and fires `onChanged` only when the value truly changed.

Sources: [tabs.dart](lib/src/components/tabs.dart#L276-L392), [tabs.dart](lib/src/components/tabs.dart#L780-L789), [tabs.dart](lib/src/components/tabs.dart#L914-L978)

| Parameter | Applies To | Default | Effect |
|-----------|-----------|---------|--------|
| `scrollable` | `ShadTabs` | `false` | Wraps tab bar in horizontal scroll view |
| `maintainState` | `ShadTabs` / `ShadTab` | `true` | Keeps unselected panes in the tree (offstage) |
| `expandContent` | `ShadTab` / theme | `false` | Selected pane becomes `Expanded` |
| `gap` / `tabsGap` | `ShadTabs` | `8` / `0` | Space below bar / between tabs |
| `value` XOR `controller` | `ShadTabs` | — | Exactly one required (asserted) |

Sources: [tabs.dart](lib/src/components/tabs.dart#L93-L96), [tabs.dart](lib/src/components/tabs.dart#L293-L330), [tabs.dart](lib/src/components/tabs.dart#L355-L383)

## Context Menus: Contextual Actions with `ShadContextMenu`

Context menus appear at a pointer location in response to a right-click (desktop) or long-press / tap (Android and iOS). `ShadContextMenuRegion` wraps a `child` and shows a `ShadContextMenu` anchored to a `ShadGlobalAnchor(offset)` captured from the triggering gesture. Platform behavior is resolved at build time: `longPressEnabled` and `tapEnabled` both default to true only on Android and iOS. The region owns a `ShadContextMenuController` (created locally if none is provided) and exposes `show`, `showAtOffset`, and `hide` for programmatic control.

Sources: [context_menu.dart](lib/src/components/context_menu.dart#L33-L126), [context_menu.dart](lib/src/components/context_menu.dart#L128-L200)

`ShadContextMenu` itself is the anchored surface. Its `build` short-circuits to the bare child when `items` is empty, resolves constraints (default `minWidth: 128`) and padding from `theme.contextMenuTheme`, and renders a `ShadPopover` whose popover is a `TapRegion` + `FocusTraversalGroup` (ordered traversal) containing the items in a `Column`. A key architectural detail is the **shared tap-region group**: a submenu reads the root menu's state via `context.maybeRead<ShadContextMenuState>()` and reuses it as its `groupId`, so a tap inside a submenu does not dismiss the whole menu. Only the root menu installs the `ShadProvider`.

Sources: [context_menu.dart](lib/src/components/context_menu.dart#L416-L501)

Menu entries are `ShadContextMenuItem` widgets with `.primary`, `.inset`, and `.raw` constructors (the `.inset` variant indents its content and adjusts padding). An item may nest further `items` to form a submenu (rendered with a trailing chevron in the examples), and its hover/focus state is tracked by a `ShadContextMenuItemController` that aggregates sub-item selection so a parent highlights while any descendant is active.

Sources: [context_menu.dart](lib/src/components/context_menu.dart#L504-L632), [context_menu.dart](example/lib/pages/context_menu.dart#L17-L89)

## Menus: Application Menu Bars with `ShadMenubar`

`ShadMenubar` is the horizontal, application-menu counterpart to the context menu — think the File/Edit/View bar of a desktop app. It lays out its `items` in a `Row` (each wrapped in a `ShadIndexProvider` so items know their index), inside a decorated, bordered, rounded container. A `ShadMenubarController` tracks the selected index, and `selectOnHover` (default true) lets hovering an item open its menu, mimicking native menu-bar behavior. Each `ShadMenubarItem` is a button that opens a context menu of `ShadContextMenuItem`s, reusing the same submenu and divider primitives as `ShadContextMenu`.

Sources: [menubar.dart](lib/src/components/menubar.dart#L22-L147), [menubar.dart](example/lib/pages/menubar.dart#L49-L138)

```mermaid
graph TD
    MB["ShadMenubar(items, selectOnHover)"] --> IDX["ShadIndexProvider(index) per item"]
    IDX --> MI["ShadMenubarItem(child, items)"]
    MI --> BTN["ghost ShadButton (opens on tap/hover)"]
    MI --> CM["ShadContextMenu of ShadContextMenuItem"]
    CM --> SUB["nested items → submenu"]
```

Because `ShadMenubarItem` exposes the full button surface (variant, size, colors, gradients, hover strategies), the menubar and its items are themed almost entirely through `ShadMenubarTheme`, whose `button*` fields cascade down to each item's button. This makes the menubar one of the most theme-driven widgets in the family.

Sources: [menubar.dart](lib/src/components/menubar.dart#L540-L606), [menubar.dart](lib/src/theme/components/menubar.dart#L14-L56)

## Sticky Section Lists: Sectioned Feeds with One Pinned Header

`ShadStickySectionList` renders a scrollable feed divided into `ShadListSection`s, each with a `header` and `items`, and pins **exactly one** header at the top — the one belonging to the section currently in view. Unlike a per-section sticky approach, the pinned bar updates instantly (no animation) to reflect the active section, and each section's inline header is rendered within the scroll content. A section created with `sticky: false` (for example a headerless ad placeholder) never becomes the pinned one and is never reported by `onSectionChanged`.

Sources: [sticky_section_list.dart](lib/src/components/sticky_section_list.dart#L5-L34), [sticky_section_list.dart](lib/src/components/sticky_section_list.dart#L36-L78)

The active-section detection is the algorithmic core of this widget and is deliberately robust against layout timing. On every scroll notification the state schedules a **post-frame** check (`_schedulePostFrameCheck`) rather than measuring during the notification, because layout can mount or unmount inline headers within a frame. `_updateCurrentSection` then reads the live `RenderBox` position of each mounted inline header relative to a dedicated list-viewport `GlobalKey` (anchoring measurements to the viewport, not the whole `Column`, so a change in the sticky bar's height cannot shift offsets and re-trigger the calculation). The active section is the last *sticky* header whose top has crossed the viewport top (`dy <= 0`), scanned in ascending index order for determinism.

Sources: [sticky_section_list.dart](lib/src/components/sticky_section_list.dart#L165-L308)

```mermaid
flowchart TD
    S["onScroll / header mount"] --> PF["schedule post-frame check"]
    PF --> UP["_updateCurrentSection"]
    UP --> M{"mounted headers?"}
    M -->|"yes"| SCAN["scan ascending: last sticky header with dy <= 0"]
    SCAN --> CH{"active changed?"}
    M -->|"no / recycled"| FB["nearest sticky before first mounted, else first sticky"]
    FB --> CH
    CH -->|"yes"| SET["setState + onSectionChanged + re-check"]
    CH -->|"no"| DONE["no-op"]
```

The `build` method resolves all sizing and color defaults from `theme.stickySectionListTheme`, renders the pinned `_StickyHeader` (whose top padding absorbs the ambient safe-area inset so the title clears the status bar in a full-height sheet), and an `Expanded` `ListView.builder` over a flattened item count. Inline headers register themselves with the parent on mount/build and unregister on dispose; the active section's inline header renders transparent (via `Opacity(opacity: 0)`) while keeping its exact size so content never jumps, and the first section's inline header is rendered zero-height because the pinned bar already shows it.

Sources: [sticky_section_list.dart](lib/src/components/sticky_section_list.dart#L310-L433), [sticky_section_list.dart](lib/src/components/sticky_section_list.dart#L508-L546)

The example app shows the intended usage — a `ShadStickySectionList` as the non-scrollable child of a `ShadSheet` — and includes a regression demo that inserts a headerless ad section (`sticky: false`) between listing sections to reproduce and guard against the historical sticky-header flicker.

Sources: [sticky_section_list.dart](example/lib/pages/sticky_section_list.dart#L196-L221)

## Theming the Family

Every component in this family resolves its properties through a `widget property ?? theme.<x>Theme property ?? built-in default` chain, so a single `ShadThemeData` can standardize appearance across an app. Each theme is an immutable `@themeGen` class with a `canMerge` flag and a generated `lerp`, and all five are registered on `ShadThemeData` and merged from the active variant. The table below lists the most useful per-component theme knobs.

| Theme | Key Properties |
|-------|----------------|
| `ShadTableTheme` | `cellAlignment`, `cellHeight`, `cellPadding`, `cellStyle`, `cellHeaderStyle`, `cellFooterStyle`, `rowBuilder`, `columnBuilder` |
| `ShadTabsTheme` | `gap`, `tabsGap`, `decoration`, `tabSelectedBackgroundColor`, `tabPadding`, `expandContent`, `tabSize` |
| `ShadContextMenuTheme` | `constraints`, `padding`, `itemPadding`, `insetPadding`, `effects`, `shadows`, `filter`, `selectedBackgroundColor` |
| `ShadMenubarTheme` | `radius`, `padding`, `border`, `selectOnHover`, plus a full `button*` cascade |
| `ShadStickySectionListTheme` | `headerPadding`, `headerBackgroundColor`, `headerBorder`, `inlineHeaderBackgroundColor`, `clipBehavior` |

Sources: [table.dart](lib/src/theme/components/table.dart#L10-L69), [tabs.dart](lib/src/theme/components/tabs.dart#L12-L168), [context_menu.dart](lib/src/theme/components/context_menu.dart#L14-L122), [menubar.dart](lib/src/theme/components/menubar.dart#L16-L180), [sticky_section_list.dart](lib/src/theme/components/sticky_section_list.dart#L9-L57), [data.dart](lib/src/theme/data.dart#L232-L252)

## Generative UI: Tabs in the UINode Substrate

`ShadTabs` is the one member of this family wired into the generative-UI pipeline. The `ShadTabsMapper` translates a `widgetType: tabs` node — carrying an `initial` value, a `tabs` label map, and per-key `paneContents` — into a `ShadTabs<String>` whose panes are `Column`s of the mapped child widgets. This lets a wire-format JSON document declare tabbed layouts that render through the same certified widget, and it is the reason `tabs` appears in the canonical-JSON field registry and node parser.

Sources: [node_mappers.dart](lib/src/uinode/render/node_mappers.dart#L491-L524), [canonical_json.dart](lib/src/uinode/tree/canonical_json.dart#L40-L40)

## Where to Go Next

Having mastered the data-display family, continue with the pages that complete the component-library arc: [Component Catalog: Buttons, Cards, Inputs and Overlays](6-component-catalog-buttons-cards-inputs-and-overlays) for the action and input primitives these widgets compose with, [Overlay and Portal Primitives: Dialogs, Sheets, Popovers and Toasts](8-overlay-and-portal-primitives-dialogs-sheets-popovers-and-toasts) for the popover/portal engine that context menus and menubars build upon, and [Theme Data, Color Schemes and Component Themes](15-theme-data-color-schemes-and-component-themes) for the full theming model behind every `ShadTheme` extension referenced here. To see how tabs flow through the generative pipeline end to end, read [UINode Pipeline: From Wire JSON to Widget Tree](19-uinode-pipeline-from-wire-json-to-widget-tree).