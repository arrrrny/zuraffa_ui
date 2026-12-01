This page is your field guide to the four building-block families you will reach for in almost every screen: **buttons** that trigger actions, **cards** that group related content, **inputs** that capture user data, and **overlays** that float above the page to focus attention. Each family is presented with its constructor options, the visual variants it ships with, and a copy-paste starting example drawn from the bundled `example` app. By the end you will know which widget to pick, how to spell its name on either import surface, and how theming fills in the defaults so you only specify what you want to change.

Sources: [button.dart](lib/src/components/button.dart#L32-L40), [card.dart](lib/src/components/card.dart#L6-L12), [input.dart](lib/src/components/input.dart#L40-L46)

## Two Names, One Widget: Choosing Your Import Surface

Before the catalog itself, one concept prevents most beginner confusion. Every component exists twice under two names because the package exposes two import surfaces. The **engine surface** (`package:zuraffa_ui/zfa.dart`) exports the original `Shad*` widgets that come from the upstream shadcn lineage. The **skin surface** (`package:zuraffa_ui/zuraffa_ui.dart`) exports only certified `Zfa*` wrappers, which are thin, contract-tagged subclasses of the same engine widgets. A `ZfaButton` simply builds a `ShadButton` internally, and a `ZfaCard` builds a `ShadCard`, so the pixels are identical — the `Zfa` name just adds a typed contract for tooling. As a beginner you can pick either surface, but you must be consistent: skins import only the skin barrel, while example and playground apps import the engine barrel. The diagram below shows how the two surfaces relate to the same underlying widgets.

```mermaid
graph TD
    A["Your app code"] --> B["Skin surface<br/>package:zuraffa_ui/zuraffa_ui.dart"]
    A --> C["Engine surface<br/>package:zuraffa_ui/zfa.dart"]
    B --> B1["ZfaButton / ZfaCard / ZfaInput<br/>ZfaDialog / ZfaSheet / ZfaToaster"]
    C --> C1["ShadButton / ShadCard / ShadInput<br/>ShadDialog / ShadSheet / ShadToaster"]
    B1 -->|"wraps + tags contractId"| C1
    C1 --> D["Shared theme + engine internals"]
```

The skin barrel today certifies only six components — button, card, dialog, input, sheet, and toaster — so for anything else (badges, switches, selects, popovers) you will use the engine `Shad*` name even from a skin, or reach the full engine surface directly. This catalog names both spellings side by side so you are never blocked by the choice.

Sources: [zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L19), [zfa_button.dart](lib/src/identified/components/zfa_button.dart#L13-L33), [zfa_engine_aliases.dart](lib/src/identified/mapping/zfa_engine_aliases.dart#L1-L21)

## Buttons: Triggering Actions

The button family covers three widgets. `ShadButton` (certified as `ZfaButton`) is the general-purpose action button, `ShadIconButton` is its icon-only sibling, and `ShadToggle` is a two-state button that stays pressed. Every `ShadButton` shares one visual language expressed through a **variant** (the color intent) and a **size** (the padding and text scale). You select a variant either with a named constructor — `ShadButton.destructive(...)`, `ShadButton.outline(...)` — or with `ShadButton.raw(variant: ...)` when the variant is decided at runtime.

| Variant | Named constructor | Visual intent |
| --- | --- | --- |
| `primary` | `ShadButton(...)` | Solid filled call-to-action |
| `secondary` | `ShadButton.secondary(...)` | Softer, lower-emphasis action |
| `destructive` | `ShadButton.destructive(...)` | Warning or error action |
| `outline` | `ShadButton.outline(...)` | Bordered, neutral action |
| `ghost` | `ShadButton.ghost(...)` | No chrome, hover-only background |
| `link` | `ShadButton.link(...)` | Inline text-style action (requires `child`) |

Sizes are `regular`, `sm`, and `lg`, carried by the `ShadButtonSize` enum (certified as `ZfaButtonSize`). The most common beginner pattern places a `child` label plus optional `leading` and `trailing` widgets around it, and wires `onPressed` to your handler; passing `null` to `onPressed` or setting `enabled: false` disables interaction. The example below is the exact set the bundled demo renders, cycling every variant at a chosen size.

```dart
ShadButton(
  size: ShadButtonSize.regular,
  enabled: true,
  leading: const Icon(LucideIcons.mail),
  child: const Text('Login with Email'),
  onPressed: () => print('Primary'),
),
ShadButton.outline(child: const Text('Outline'), onPressed: () {}),
ShadButton.link(child: const Text('Link')),
```

For icon-only actions, `ShadIconButton` takes a required `icon` instead of a `child` and mirrors the same variant constructors, so `ShadIconButton.destructive(icon: ...)` gives you a red icon button with no extra layout. When you need a button that latches on and off rather than firing once, reach for `ShadToggle`, whose `value` and `onChanged` make it a controlled two-state control in the `primary` or `outline` variant.

Sources: [button.dart](lib/src/components/button.dart#L15-L94), [icon_button.dart](lib/src/components/icon_button.dart#L12-L63), [toggle.dart](lib/src/components/toggle.dart#L11-L53), [button.dart example](example/lib/pages/button.dart#L43-L74)

## Cards: Grouping Related Content

`ShadCard` (certified as `ZfaCard`) is a layout container, not just a colored box. It arranges up to four content slots — `title`, `description`, `child`, and `footer` — inside a themed surface with a background, border, radius, and optional shadows. The `title` is automatically styled with the theme's `h3` text style and the `description` with the muted style, so you get correct typography for free by passing plain `Text` widgets. A `leading` and `trailing` widget flank the content row for icons or status indicators.

The card's power for beginners is that it composes the other families: a typical card nests inputs, selects, and buttons inside its `child` and `footer`. The example below shows the canonical "Create project" card, where the `footer` holds a Cancel/Deploy button pair and the `child` stacks a `ShadInput` and a `ShadSelect`.

```dart
ShadCard(
  width: 350,
  title: const Text('Create project'),
  description: const Text('Deploy your new project in one-click.'),
  footer: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      ShadButton.outline(child: const Text('Cancel'), onPressed: () {}),
      ShadButton(child: const Text('Deploy'), onPressed: () {}),
    ],
  ),
  child: const ShadInput(placeholder: Text('Name of your project')),
)
```

Every visual property on the card — `padding`, `backgroundColor`, `radius`, `border`, `shadows` — is nullable and falls back to the theme when omitted, defaulting to `EdgeInsets.all(24)` padding and the theme's card color. This "specify only what differs" behavior is the recurring contract across the whole catalog.

Sources: [card.dart](lib/src/components/card.dart#L12-L90), [card.dart build](lib/src/components/card.dart#L158-L251), [zfa_card.dart](lib/src/identified/components/zfa_card.dart#L6-L30), [card.dart example](example/lib/pages/card.dart#L50-L94)

## Inputs: Capturing User Data

The input family is where users type and choose. `ShadInput` (certified as `ZfaInput`) is the single-line text field, `ShadTextarea` is its multiline sibling that grows with content and offers a drag resize handle, and the choice controls round out the set: `ShadSelect` for dropdowns, `ShadCheckbox` for on/off ticks, and `ShadSwitch` for a sliding toggle. All of them share two beginner-friendly traits: a `placeholder` widget shown while empty, and a controlled `value`/`controller` pair you own.

| Widget | Certified name | Purpose | Key inputs |
| --- | --- | --- | --- |
| `ShadInput` | `ZfaInput` | Single/multi-line text | `controller`, `placeholder`, `onChanged` |
| `ShadTextarea` | — | Auto-growing multiline text | `controller`, `placeholder`, `resizable` |
| `ShadSelect<T>` | — | Dropdown / searchable picker | `options`, `onChanged`, `selectedOptionBuilder` |
| `ShadCheckbox` | — | Binary tick with label | `value`, `onChanged`, `label` |
| `ShadSwitch` | — | Sliding on/off with label | `value`, `onChanged`, `label` |

A `ShadInput` is created either with an `initialValue` string or a `controller` — never both, an assertion enforces this — and its `placeholder` is a widget (usually `Text`), not a bare string. The widget ships a full editing feature set (context menus, autofill, undo) that you rarely touch as a beginner; the everyday surface is `controller`, `placeholder`, `onChanged`, and `obscureText` for passwords. `ShadTextarea` builds on the same foundation but defaults to multiline growth. `ShadSelect<T>` is generic over the option value type and requires a `selectedOptionBuilder` that maps the chosen value back to a display widget, plus a list of `ShadOption` entries.

```dart
const ShadInput(placeholder: Text('you@skin.lane')),
ShadSelect<String>(
  placeholder: const Text('Select'),
  options: frameworks.entries
      .map((e) => ShadOption(value: e.key, child: Text(e.value)))
      .toList(),
  selectedOptionBuilder: (context, value) => Text(frameworks[value]!),
  onChanged: (value) {},
),
```

Beneath the surface, each input resolves its style through the theme at build time — `ShadInput` merges its `decoration` over `theme.inputTheme.decoration` and reads cursor and padding defaults from the same theme object, so a themed app styles every field consistently without per-widget configuration. Form-aware variants (validation, error text) live in the `form/fields` subtree and are covered on the dedicated forms page.

Sources: [input.dart](lib/src/components/input.dart#L46-L149), [input.dart theme](lib/src/components/input.dart#L1011-L1045), [textarea.dart](lib/src/components/textarea.dart#L10-L26), [select.dart](lib/src/components/select.dart#L45-L57), [checkbox.dart](lib/src/components/checkbox.dart#L18-L32), [switch.dart](lib/src/components/switch.dart#L18-L38)

## Overlays: Dialogs, Sheets, Popovers and Toasts

Overlays float above the current screen to demand attention or show transient feedback. Four primitives cover the range, and they split into two interaction models: **imperative** overlays you push with a function call, and **anchored** overlays you attach to a widget.

Imperative overlays are shown with a `show*` function that returns a `Future` resolving to whatever value the overlay is dismissed with. `showShadDialog` presents a centered modal `ShadDialog` (certified as `ZfaDialog.show`), and `showShadSheet` slides a `ShadSheet` (certified as `ZfaSheet.show`) in from a chosen edge — `top`, `bottom`, `left`, or `right`. Both accept `title`, `description`, `child`, and an `actions` list, and both animate in and out automatically. The sheet reuses the dialog route internally and adds keyboard-aware padding so fields stay visible above the on-screen keyboard.

```mermaid
graph LR
    A["showShadDialog(...)"] --> B["ShadDialogRoute<br/>fade + scale"]
    C["showShadSheet(...)"] --> B
    B --> D["ShadSheet slides from<br/>top / bottom / left / right"]
    E["ShadPopover(controller: ...)"] --> F["Anchored to child<br/>via ShadAnchor"]
    G["ShadSonner.of(context).show(...)"] --> H["Stacked toast overlay"]
```

Anchored overlays stay bound to a trigger widget. `ShadPopover` wraps a `child` and a `popover` builder, controlled either by a `ShadPopoverController` (call `show`, `hide`, or `toggle`) or a plain `visible` bool — the assertion requires exactly one of the two. Its `anchor` positions the floating panel relative to the child, defaulting to a small downward offset. For transient notifications, `ShadSonner` (certified as `ZfaToaster`) is a scope you mount once near the app root; descendants then call `ShadSonner.of(context).show(...)` to stack auto-dismissing toasts in a corner. The certified app shell already mounts a toaster, so most skins never build one by hand.

Sources: [dialog.dart](lib/src/components/dialog.dart#L87-L137), [dialog.dart variants](lib/src/components/dialog.dart#L202-L221), [sheet.dart](lib/src/components/sheet.dart#L13-L120), [popover.dart](lib/src/components/popover.dart#L14-L107), [sonner.dart](lib/src/components/sonner.dart#L35-L71), [zfa_toaster.dart](lib/src/identified/components/zfa_toaster.dart#L6-L21)

## How Theming Fills the Gaps

A single principle unifies all four families and is worth internalizing early: **every visual property is optional and theme-resolved**. When you omit a color, radius, padding, or shadow, the widget reads the corresponding component theme from `ShadTheme.of(context)` at build time. The card resolves its background to `theme.colorScheme.card` and its radius to `theme.radius`; the input resolves its decoration and cursor from `theme.inputTheme`; the dialog picks `primaryDialogTheme` or `alertDialogTheme` by variant. This means a beginner can build a complete screen by specifying only structure and text, and a designer can restyle the entire app by editing the theme rather than individual widgets. The theming system itself is documented in [Theme Data, Color Schemes and Component Themes](15-theme-data-color-schemes-and-component-themes).

Sources: [card.dart resolution](lib/src/components/card.dart#L162-L204), [input.dart resolution](lib/src/components/input.dart#L1019-L1045), [dialog.dart resolution](lib/src/components/dialog.dart#L138-L158)

## Where to Go Next

Now that you can assemble screens from buttons, cards, inputs, and basic overlays, continue with the pages that deepen each area. For capturing and validating user data end to end, read [Forms and Field Validation](7-forms-and-field-validation). For the full overlay and portal toolkit — including positioning, dismissal, and animation control — read [Overlay and Portal Primitives: Dialogs, Sheets, Popovers and Toasts](8-overlay-and-portal-primitives-dialogs-sheets-popovers-and-toasts). For read-heavy widgets such as tables, tabs, menus, and sticky lists, read [Data Display: Tables, Tabs, Menus and Sticky Section Lists](9-data-display-tables-tabs-menus-and-sticky-section-lists). To understand why every component has a `Shad` and a `Zfa` name, read [The Identified Layer: Certified Components and the Contract Protocol](12-the-identified-layer-certified-components-and-the-contract-protocol).