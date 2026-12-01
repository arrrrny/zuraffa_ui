Responsive behavior in *zuraffa_ui* is not a collection of ad-hoc `MediaQuery` checks scattered across widgets. It is a **single, theme-owned breakpoint model** — a sealed value type, a resolution function, and two ergonomic access points — that components opt into deliberately. This page documents that model end to end: the numeric scale, how a raw pixel width becomes a named breakpoint, how to read the current breakpoint from a build context, how to override the scale per theme, and which certified components actually change their layout in response. The scope stops at the breakpoint substrate; color and typography customization live in [Theme Data, Color Schemes and Component Themes](15-theme-data-color-schemes-and-component-themes) and [Typography, Text Themes and Theme Extension Generation](16-typography-text-themes-and-theme-extension-generation).

## The Breakpoint Model

The entire responsive substrate is defined in one small file. `ShadBreakpoints` is a plain value class holding six `ShadBreakpoint` instances, each of which is a **sealed** wrapper around a `double`. The defaults mirror the Tailwind CSS scale that the upstream project follows: `tn` at 0, `sm` at 640, `md` at 768, `lg` at 1024, `xl` at 1280 and `xxl` at 1536. Because the constructor takes named `double` parameters with those defaults, a theme can override a single tier without restating the rest.

| Tier | Class | Default (logical px) | Meaning |
| --- | --- | --- | --- |
| `tn` | `ShadBreakpointTN` | 0 | tiny — the floor, always matches |
| `sm` | `ShadBreakpointSM` | 640 | small |
| `md` | `ShadBreakpointMD` | 768 | medium |
| `lg` | `ShadBreakpointLG` | 1024 | large |
| `xl` | `ShadBreakpointXL` | 1280 | extra large |
| `xxl` | `ShadBreakpointXXL` | 1536 | extra extra large |

Resolution is a single ordered cascade in `fromWidth`: the first tier whose value exceeds the incoming width wins, and anything at or above `xxl` resolves to `xxl`. The comparison is strict (`width < sm.value`), so a width of exactly 640 resolves to `sm`, not `tn` — boundaries belong to the upper tier. The sealed hierarchy is what makes exhaustive `switch` expressions possible over the six tiers, and the class deliberately implements only the four ordering operators (`<`, `>`, `<=`, `>=`) plus a static `lerp` for animation; there is **no `operator ==` override**, a detail with real consequences covered below.

Sources: [responsive.dart](lib/src/utils/responsive.dart#L6-L51), [responsive.dart](lib/src/utils/responsive.dart#L53-L101)

```mermaid
flowchart LR
    A["MediaQuery.sizeOf(context).width"] --> B{"width < 640?"}
    B -- yes --> TN["ShadBreakpointTN"]
    B -- no --> C{"width < 768?"}
    C -- yes --> SM["ShadBreakpointSM"]
    C -- no --> D{"width < 1024?"}
    D -- yes --> MD["ShadBreakpointMD"]
    D -- no --> E{"width < 1280?"}
    E -- yes --> LG["ShadBreakpointLG"]
    E -- no --> F{"width < 1536?"}
    F -- yes --> XL["ShadBreakpointXL"]
    F -- no --> XXL["ShadBreakpointXXL"]
```

## Reading the Current Breakpoint

There are exactly two supported ways to obtain the current breakpoint, and they are semantically identical. `ShadResponsiveBuilder` is a `StatelessWidget` that reads `MediaQuery.sizeOf(context).width`, fetches the theme's `ShadBreakpoints` via `ShadTheme.of(context)`, resolves the tier and hands it to a `ResponsiveWidgetBuilder`. The `BuildContext` extension `ShadBreakpointsExt.breakpoint` performs the same three steps inline, which makes it the right choice when the surrounding widget already rebuilds on size changes and a wrapper widget would only add noise.

| Access pattern | Shape | Best used when |
| --- | --- | --- |
| `ShadResponsiveBuilder` | `builder: (context, breakpoint) => ...` | the subtree needs a distinct layout branch, or the builder is passed as a parameter |
| `context.breakpoint` | `final bp = context.breakpoint;` | you need the tier as a value inside an existing `build` method |

The comparison idiom matters more than the lookup. Because the tiers are ordered values, `breakpoint >= theme.breakpoints.sm` is the canonical "small **and up**" test — the same inclusive convention Tailwind uses, where `sm` targets small screens *and everything larger* unless a bigger tier is specified. Use `==` only when you genuinely mean "exactly this tier", and be aware that `==` here is **identity equality**: `fromWidth` returns the very instance stored on the theme's `ShadBreakpoints`, so the comparison succeeds, but a hand-constructed `ShadBreakpointSM(640)` would not compare equal to the theme's instance. For exhaustive branching, the sealed type lets you `switch` over all six tiers without a default arm, and the compiler will flag a missing case when a new tier is introduced.

Sources: [responsive.dart](lib/src/utils/responsive.dart#L103-L124), [breakpoints.dart](lib/src/utils/extensions/breakpoints.dart#L5-L11), [responsive.md](skills/zuraffa-ui-flutter/guides/responsive.md#L20-L65)

## Configuring Breakpoints in the Theme

Breakpoints are a first-class field of `ShadThemeData`, not a side channel. The constructor accepts `ShadBreakpoints? breakpoints` and falls back to `ShadBreakpoints()` — the defaults above — when omitted, so a bare `ShadThemeData` is already responsive with the standard scale. The field is declared on the shared theme base alongside `colorScheme` and `textTheme`, which means it participates in the generated `copyWith`, `merge` and `lerp` surfaces: `copyWith` replaces the whole `ShadBreakpoints` object rather than merging tier-by-tier, and `lerp` interpolates every tier numerically so an animated theme transition can morph the scale itself.

```dart
ShadThemeData(
  breakpoints: ShadBreakpoints(
    sm: 600,
    md: 800,
    lg: 1100,
  ),
)
```

Because `ShadTheme.of` resolves through an `InheritedTheme`, a nested `ShadTheme` or `ShadTheme.merge` deeper in the tree can re-scope the scale for a subtree — the same mechanism that scopes color schemes. Note that `ShadBreakpoints.lerp` dereferences its first argument unconditionally, so it is only safe inside the generated theme lerp where both sides are non-null.

Sources: [data.dart](lib/src/theme/data.dart#L91-L215), [base.dart](lib/src/theme/themes/base.dart#L79-L143), [data.g.theme.dart](lib/src/theme/data.g.theme.dart#L119-L119), [data.g.theme.dart](lib/src/theme/data.g.theme.dart#L348-L348), [theme.dart](lib/src/theme/theme.dart#L14-L62)

## How Components Consume Breakpoints

Only a handful of components branch on the tier, and each does so for a concrete layout reason. This is the complete set of breakpoint consumers in the engine — everything else that reacts to screen size does so through `MediaQuery` directly (view insets, padding, text scaling) rather than through the tier model.

| Component | Tier test | Responsive effect |
| --- | --- | --- |
| `ShadDialog` | `breakpoint >= theme.breakpoints.sm` | actions stack vertically and center below `sm`; title/description center below `sm`; action buttons stretch to full width; border radius is dropped |
| `ShadToast` | `breakpoint >= theme.breakpoints.md` | below `md` the toast takes full width (`minWidth: infinity`, `maxWidth: infinity`); at `md` and up it is capped at 420 px |
| `ShadSonner` | `breakpoint >= theme.breakpoints.md` | identical full-width-versus-420 px constraint switch for the toaster surface |
| `ShadSheet` | none (uses `MediaQuery.sizeOf`) | cross-axis expansion and drag/snap sizing derive from the live screen dimension, not from a tier |

The dialog is the clearest illustration of the pattern because it combines three independent tier-driven decisions in one builder: `sm` selects the actions axis (`Axis.horizontal` versus `Axis.vertical`), the vertical direction, and the text alignment; `expandActionsWhenTiny` (default `true`) wraps the action row in a nested `ShadTheme` that overrides every button theme's `width` to `double.infinity`; and `removeBorderRadiusWhenTiny` (default `true`) nulls the `borderRadius` so the dialog reads as a full-bleed sheet on a phone. All three are overridable per widget and per `ShadDialogTheme`, with the tier only supplying the default.

Sources: [dialog.dart](lib/src/components/dialog.dart#L683-L717), [dialog.dart](lib/src/components/dialog.dart#L733-L756), [dialog.dart](lib/src/components/dialog.dart#L840-L850), [toast.dart](lib/src/components/toast.dart#L663-L675), [sonner.dart](lib/src/components/sonner.dart#L369-L379), [sheet.dart](lib/src/components/sheet.dart#L1160-L1186)

```mermaid
flowchart TD
    subgraph Dialog["ShadDialog"]
        D1["ShadResponsiveBuilder"] --> D2{"bp >= sm ?"}
        D2 -- yes --> D3["horizontal actions<br/>start-aligned text<br/>rounded corners"]
        D2 -- no --> D4["vertical actions<br/>centered text<br/>radius removed<br/>buttons full width"]
    end
    subgraph Toast["ShadToast / ShadSonner"]
        T1["ShadResponsiveBuilder"] --> T2{"bp >= md ?"}
        T2 -- yes --> T3["maxWidth 420"]
        T2 -- no --> T4["full width"]
    end
```

## Safe Area, ViewInsets and the Non-Breakpoint Path

Not every size reaction belongs to the breakpoint model, and conflating the two is the most common source of confusion when extending the library. `ShadSheet` reads `MediaQuery.sizeOf` to convert a fractional `sizeController.size` into pixels and to stretch the cross axis when `expandCrossSide` is true; its safe-area handling merges `MediaQuery.paddingOf` into the dialog padding and shifts the close icon accordingly, with cross-axis insets applied only when `expandCrossSide` actually stretches the sheet to those edges. `ShadDialog` separately clamps `MediaQuery.viewInsetsOf` to non-negative values before applying it as padding, because the iOS keyboard-dismiss animation transiently reports negative insets, and then re-masks `viewInsets` for the whole subtree. These are **constraint and inset** concerns; the breakpoint tier is the wrong tool for them and is not used.

Sources: [sheet.dart](lib/src/components/sheet.dart#L1645-L1673), [sheet.dart](lib/src/components/sheet.dart#L1678-L1700), [dialog.dart](lib/src/components/dialog.dart#L855-L882)

## Import Surfaces and Naming

The responsive API is reachable under both public libraries, but under different names. The engine barrel `package:zuraffa_ui/zfa.dart` exports the raw `Shad*` declarations — `ShadBreakpoints`, `ShadBreakpoint`, the six tier classes, `ShadResponsiveBuilder` and the `ShadBreakpointsExt` extension. The same barrel also re-exports the generated brand map, which provides `ZfaBreakpoints`, `ZfaBreakpoint`, `ZfaBreakpointTN` … `ZfaBreakpointXXL` and `ZfaResponsiveBuilder` as `typedef` aliases. The extension itself cannot be aliased, because Dart extensions are reached by dot notation and never named in type position — so `context.breakpoint` keeps its spelling regardless of which barrel you import. The certified skin barrel `package:zuraffa_ui/zuraffa_ui.dart` intentionally exposes none of this: it carries only identified `Zfa*` vocabulary, so a skin that needs breakpoints must import the engine surface.

Sources: [zfa.dart](lib/zfa.dart#L168-L195), [zfa_engine_aliases.dart](lib/src/identified/mapping/zfa_engine_aliases.dart#L23-L34), [zfa_engine_aliases.dart](lib/src/identified/mapping/zfa_engine_aliases.dart#L190-L198), [zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L20)

## Practical Checklist

Three rules cover almost every real defect in responsive code. First, **always compare against the theme's tier, never a literal**: `breakpoint >= ShadTheme.of(context).breakpoints.sm` survives a custom scale, while `breakpoint.value >= 640` silently breaks the moment a consumer overrides `sm`. Second, **prefer `>=` for ranges and reserve `==` for exact-tier branching**, remembering that `==` is identity-based and only reliable against the instance returned by `fromWidth`. Third, **do not wrap a subtree in `ShadResponsiveBuilder` when the tier is only needed to compute a value** — read `context.breakpoint` instead, since the builder's only job is to inject a `MediaQuery` dependency that the surrounding widget may already have.

| Pitfall | Symptom | Correction |
| --- | --- | --- |
| Hard-coded pixel thresholds | layout ignores a custom `ShadBreakpoints` | compare to `theme.breakpoints.<tier>` |
| `==` against a fresh instance | branch never taken | compare against `context.breakpoint` / `fromWidth` result |
| Using `>` instead of `>=` | exact-boundary width falls to the lower tier | use `>=` for inclusive ranges |
| Reaching for breakpoints for insets | sheet/dialog overlap the notch or keyboard | use `MediaQuery.paddingOf` / `viewInsetsOf` |

Sources: [responsive.dart](lib/src/utils/responsive.dart#L28-L35), [breakpoints.dart](lib/src/utils/extensions/breakpoints.dart#L5-L11), [responsive.md](skills/zuraffa-ui-flutter/guides/responsive.md#L41-L45)

## Where to Go Next

With the breakpoint substrate in hand, the natural next step is the theming layer that hosts it — [Theme Data, Color Schemes and Component Themes](15-theme-data-color-schemes-and-component-themes) covers how `ShadThemeData` is assembled and inherited — followed by [Internationalization and Localization Delegates](18-internationalization-and-localization-delegates) for the other half of adaptive layout: directionality and locale. For the components that consume tiers most visibly, see [Overlay and Portal Primitives: Dialogs, Sheets, Popovers and Toasts](8-overlay-and-portal-primitives-dialogs-sheets-popovers-and-toasts); for the full-screen side of the same coin, [Data Display: Tables, Tabs, Menus and Sticky Section Lists](9-data-display-tables-tabs-menus-and-sticky-section-lists).