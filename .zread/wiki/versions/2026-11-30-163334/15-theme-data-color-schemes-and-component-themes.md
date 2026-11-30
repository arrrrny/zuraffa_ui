Everything visual in `zuraffa_ui` resolves through a single immutable value object, `ShadThemeData`, published into the widget tree by one `InheritedTheme`. This page documents how that object is *composed* — a palette of semantic colors, a variant that turns those colors into per-component defaults, and a family of generated component themes that individual widgets consult before falling back to the palette. It is the foundation for the typography and extension material in [Typography, Text Themes and Theme Extension Generation](16-typography-text-themes-and-theme-extension-generation), and for the layout tokens in [Responsive Layout and Breakpoints](17-responsive-layout-and-breakpoints).

## The Three-Layer Composition Model

A theme is never assembled by hand field by field. `ShadThemeData`'s public factory takes almost every parameter as nullable, computes a small set of *effective* values, selects a **variant** object that knows how to build all component defaults from those values, and then merges whatever the caller supplied on top of the variant's output. The result is a fully-populated, non-null object: there are no `null` component themes at rest, which is why widgets can read `theme.cardTheme.padding` without a null check.

```mermaid
graph TD
    Caller["ShadThemeData(...) call site<br/>all params nullable"]
    Radius["effectiveRadius<br/>default 6"]
    Text["effectiveTextTheme<br/>default variant text theme"]
    Bright["effectiveBrightness<br/>default light"]
    Scheme["effectiveColorScheme<br/>Slate light/dark by brightness"]
    Variant{"effectiveVariant"}
    V1["ShadDefaultThemeVariant"]
    V2["ShadDefaultThemeNoSecondaryBorderVariant"]
    Merged["ShadThemeData._internal<br/>variant theme .merge(caller theme)"]
    Caller --> Radius
    Caller --> Text
    Caller --> Bright
    Bright --> Scheme
    Caller --> Variant
    Bright --> Variant
    Variant --> V1
    Variant --> V2
    Radius --> V1
    Radius --> V2
    Scheme --> V1
    Scheme --> V2
    Text --> V1
    Text --> V2
    V1 --> Merged
    V2 --> Merged
    Caller --> Merged
```

The variant choice is driven by exactly one flag: `disableSecondaryBorder` (default `false`) selects `ShadDefaultThemeVariant`, `true` selects `ShadDefaultThemeNoSecondaryBorderVariant`. Both are constructed with the same three resolved inputs — color scheme, radius, effective text theme — so the two variants are interchangeable at the `ShadThemeVariant` interface and a skin can supply its own third implementation without touching the data class.

Sources: [data.dart](lib/src/theme/data.dart#L125-L154), [base.dart](lib/src/theme/themes/base.dart#L177-L235)

## Anatomy of `ShadThemeData`

The class is a `with _$ShadThemeData` mixin application over the abstract `ShadBaseTheme`, which declares **54 non-null fields**. The generated part supplies `lerp`, `copyWith`, `merge`, `==` and `hashCode`; the hand-written factory supplies the defaults. That split is the reason adding a component theme is a two-file change (a theme class plus a field) and never a modification of generated code.

| Field family | Members | Source of defaults |
| --- | --- | --- |
| Palette | `colorScheme`, `brightness` | Caller, else Slate light/dark by brightness |
| Geometry | `radius`, `disabledOpacity`, `breakpoints` | `BorderRadius.all(6)`, `0.5`, `ShadBreakpoints()` |
| Global decoration | `decoration`, `textTheme`, `hoverStrategies` | Variant, with text theme pre-merged with caller input |
| Variant-keyed families | `primary*`/`secondary*`/`destructive*`/`outline*` for buttons, badges, alerts, dialogs, toasts, items, toggles | Variant method per slot |
| Single-slot components | `cardTheme`, `inputTheme`, `switchTheme`, `tableTheme`, `tabsTheme`, `calendarTheme`, … | Variant method per component |
| Border policy | `disableSecondaryBorder` | Caller, default `false` |

The variant-keyed families exist because one widget class serves several visual roles. `ShadButton` alone resolves six slots — `primaryButtonTheme`, `destructiveButtonTheme`, `secondaryButtonTheme`, `ghostButtonTheme`, `outlineButtonTheme`, `linkButtonTheme` — selected by a `switch` over the widget's `variant` field, and a seventh concern (sizing) is split into `buttonSizesTheme` plus an optional per-variant `sizesTheme`.

Sources: [base.dart](lib/src/theme/themes/base.dart#L46-L175), [data.dart](lib/src/theme/data.dart#L53-L124), [button.dart](lib/src/components/button.dart#L804-L812), [button.dart](lib/src/components/button.dart#L816-L829)

## Color Schemes: Twelve Palettes, One Contract

`ShadColorScheme` is an immutable value class with **20 semantic color slots** (background, foreground, card, popover, primary, secondary, muted, accent, destructive — each with a foreground partner where applicable — plus border, input, ring, selection) and one open-ended `custom` map for brand colors. Twelve concrete palettes extend it — blue, gray, green, neutral, orange, red, rose, slate, stone, violet, yellow, zinc — each supplying a `.light()` and a `.dark()` const constructor with literal ARGB values. Slate is the default in both the data factory and the app shell.

Because the palettes are subclasses with const constructors, `ShadColorScheme.fromName(name, brightness: …)` can map a wire string to a palette with a `switch`, throwing `Exception('Invalid color scheme name')` for anything outside the twelve. That is the seam generative UI uses when a theme name arrives as data.

| Operation | Semantics | Notes |
| --- | --- | --- |
| `copyWith` | Per-field replacement | `custom` replaces wholesale when passed |
| `merge(other)` | `other`'s 19 standard fields win; `custom` maps are **unioned** with `other` winning duplicate keys | Returns `other` unchanged (identity) when `other.canMerge == false` |
| `lerp(a, b, t)` | `Color.lerp` per field; `custom` keys unioned, missing side falls back to that side's `foreground` | Used by theme animation |
| `canMerge: false` | Opt out of merging entirely | The escape hatch for a fully-specified replacement palette |

The `custom` map is the only structurally extensible part of the palette, and it is the one part that survives a merge by union rather than replacement — a behavior pinned by tests that merge `{'brand': …}` into `{'accent': …}` and assert both keys survive, then assert that a `canMerge: false` scheme replaces rather than merges.

Sources: [base.dart](lib/src/theme/color_scheme/base.dart#L16-L98), [base.dart](lib/src/theme/color_scheme/base.dart#L126-L177), [base.dart](lib/src/theme/color_scheme/base.dart#L230-L261), [slate.dart](lib/src/theme/color_scheme/slate.dart#L30-L76), [color_scheme_merge_test.dart](test/src/theme/color_scheme/color_scheme_merge_test.dart#L40-L98)

## Component Themes and the Generated Merge Contract

Every component theme is a small immutable class annotated `@themeGen` that mixes in a generated `_$…Theme` part. The generator (`theme_extensions_builder`, scoped in `build.yaml` to `lib/src/theme/**.dart`) emits four members per class: `lerp`, `copyWith`, `merge`, and value equality. Thirty-nine component theme files follow this shape, alongside the top-level `data.g.theme.dart`.

`merge` is where the design lives, and it is deliberately **not** uniform. Scalar and object fields are taken from `other` when non-null; fields that are themselves theme objects with their own `merge` are merged recursively. `ShadButtonTheme.merge` therefore replaces `backgroundColor` but deep-merges `sizesTheme`, `decoration` and `textStyle`. A `canMerge: false` instance short-circuits the whole method and is returned as-is — the same escape hatch the color scheme exposes, and the mechanism behind constants like `ShadDecoration.none`.

| Field kind | Merge behavior | Example |
| --- | --- | --- |
| Scalar / enum / `Color` / `EdgeInsets` | `other` wins if non-null | `backgroundColor`, `gap`, `size` |
| Nested theme object | Recursive `merge` | `sizesTheme`, `toggleGroupTheme` items |
| Nested decoration | Recursive `merge` | `ShadButtonTheme.decoration` |
| `TextStyle` | `TextStyle.merge` | `ShadButtonTheme.textStyle` |
| Whole instance flagged `canMerge: false` | Replaces the receiver | `ShadDecoration.none` |

Sources: [button.dart](lib/src/theme/components/button.dart#L10-L48), [button.g.theme.dart](lib/src/theme/components/button.g.theme.dart#L140-L177), [decorator.dart](lib/src/theme/components/decorator.dart#L8-L52), [card.dart](lib/src/theme/components/card.dart#L6-L27), [build.yaml](build.yaml#L8-L13)

## How a Widget Resolves Its Style

Resolution is a four-step fallback chain, visible in its purest form in `ShadCard`: an explicit widget property wins, then the component theme's field, then a hard-coded constant, then the color scheme. `ShadButton` extends the chain with one extra rung for geometry — `widget.height`, then the variant theme's `height`, then the size theme's height, then the global `buttonSizesTheme`. `ShadInput` inverts the relationship for decoration: it *merges* the widget's decoration onto the theme's rather than choosing between them.

```mermaid
graph LR
    W["Widget property<br/>(explicit)"]
    CT["Component theme field<br/>theme.cardTheme.*"]
    K["Hard-coded constant<br/>(e.g. EdgeInsets.all(24))"]
    CS["Color scheme<br/>theme.colorScheme.*"]
    W -->|null| CT
    CT -->|null| K
    K -->|color slot| CS
```

This chain is why a theme override never needs to be exhaustive: setting `cardTheme.backgroundColor` leaves padding, radius, border and shadows exactly as the variant defined them, because each field falls through independently.

Sources: [card.dart](lib/src/components/card.dart#L160-L176), [button.dart](lib/src/components/button.dart#L816-L840), [input.dart](lib/src/components/input.dart#L1014-L1030)

## Variants, `ShadDecoration` and the Secondary Border

The variant layer is the only place where palette colors are turned into component defaults, and it does so with no stored state beyond the three constructor inputs. `primaryButtonTheme()` returns `backgroundColor: colorScheme.primary` with a hover color derived by `withValues(alpha: .9)`; `outlineButtonTheme()` uses `colorScheme.input` for a 1px border and `colorScheme.accent` for hover; `inputTheme()` uses `colorScheme.border` for its border and the effective text theme's `muted` style for both text and placeholder. Because these are computed per call, a new palette propagates to every component default with no second table to update.

The `disableSecondaryBorder` flag exists because `ShadDecoration` can paint a *second*, outward border used as a focus ring. `ShadDecorator` resolves it in a fixed order — the decoration's own flag, then the theme-level flag — and skips painting the secondary layer entirely when it is `true`. The no-secondary-border variant additionally rewrites the affected component defaults (tabs, toggle groups, inputs) to draw focus rings *inside* the component instead of outside, where an outward ring would be overlapped by the adjacent element. Three engine widgets (`menubar`, `resizable`, `input_otp`) construct nested themes with `disableSecondaryBorder: true` for the same reason.

Sources: [default_theme_variant.dart](lib/src/theme/themes/default_theme_variant.dart#L67-L128), [default_theme_variant.dart](lib/src/theme/themes/default_theme_variant.dart#L449-L463), [default_theme_variant.dart](lib/src/theme/themes/default_theme_variant.dart#L509-L524), [decorator.dart](lib/src/theme/components/decorator.dart#L115-L160), [decorator.dart](lib/src/theme/components/decorator.dart#L191-L200), [toggle_group.dart](lib/src/components/toggle_group.dart#L586-L600)

## Mounting, Animation and Subtree Overrides

`ShadApp` does not put a `ShadTheme` in the tree directly; it puts a `ShadAnimatedTheme` there, which cross-fades one `ShadThemeData` into another over 200 ms by default using `ShadThemeDataTween` and the app's `themeCurve`. Theme selection happens in one method: `ThemeMode.dark`, or `ThemeMode.system` with a dark platform brightness, selects `darkTheme`, falling back to the light theme when `darkTheme` is null. Because every field participates in `lerp` — colors via `Color.lerp`, enums and collections by a `t < 0.5` switch — a light/dark toggle animates rather than snapping.

```mermaid
graph TD
    App["ShadApp / ZuraffaApp"] --> Sel["theme(context)<br/>themeMode + platformBrightness"]
    Sel --> Light["effectiveLightTheme<br/>theme ?? Slate.light"]
    Sel --> Dark["effectiveDarkTheme<br/>darkTheme (nullable)"]
    Light --> Anim
    Dark --> Anim
    Anim["ShadAnimatedTheme<br/>ShadThemeDataTween · 200ms"] --> Inh["ShadInheritedTheme"]
    Inh --> Of["ShadTheme.of(context)"]
    Inh --> Merge["ShadTheme.merge(data: …)<br/>subtree override"]
    Merge --> Inh
```

Two override paths sit on top of this. `ShadTheme.merge` is the public subtree mechanism: it reads the ambient data and re-publishes `parent.merge(data)`, so a partial override deep-merges. `copyWith` is the internal mechanism the engine itself uses for scoped tweaks — `ShadTooltip` overrides `hoverStrategies`, `ShadDialog` widens action buttons when space is tight, and `ShadSonner` tightens toast typography — each wrapping its child in a fresh `ShadTheme`. Both paths end at the same `InheritedTheme`, whose `updateShouldNotify` compares data identity, so an unchanged theme rebuilds nothing.

Sources: [app.dart](lib/src/app.dart#L469-L517), [theme.dart](lib/src/theme/theme.dart#L29-L62), [theme.dart](lib/src/theme/theme.dart#L73-L108), [theme.dart](lib/src/theme/theme.dart#L110-L159), [tooltip.dart](lib/src/components/tooltip.dart#L296-L302), [dialog.dart](lib/src/components/dialog.dart#L734-L752), [sonner.dart](lib/src/components/sonner.dart#L335-L350)

## Bridging to Material and Cupertino

The shell derives a `ThemeData` and a `CupertinoThemeData` from the same resolved `ShadThemeData`, so a Material widget embedded in a shadcn surface stays in palette. The mapping is field-by-field and lossy by design: `primary`/`primaryForeground` become `primary`/`onPrimary`, `destructive` becomes `error`, `background` becomes both `surface` and `scaffoldBackgroundColor`, `selection` becomes the text-selection color, and `border` becomes the scrollbar thumb. `materialThemeBuilder` and `cupertinoThemeBuilder` are the consumer hooks that run after this derivation. Note that `ThemeMode` here is `material_ui`'s enum, not the SDK's — the type the shell accepts is re-exported from both barrels precisely so a consumer never holds two distinct symbols.

Sources: [app.dart](lib/src/app.dart#L519-L578), [app.dart](lib/src/app.dart#L579-L592), [app.dart](lib/src/app.dart#L1-L18), [zfa_theme.dart](lib/src/identified/theme/zfa_theme.dart#L1-L10)

## The Certified Skin Surface

A skin that imports only `package:zuraffa_ui/zuraffa_ui.dart` never names a `Shad*` type. `ZfaTheme` and `ZfaThemeData` are `typedef`s — the alias *is* the engine type, so `ZfaTheme.of(context)` and `ShadTheme.of(context)` return identical instances, a property asserted directly by the theme alias test. `ZuraffaApp` types its `theme`/`darkTheme` fields as `ZfaThemeData` and forwards them untouched to `ShadApp`. The engine barrel additionally exposes the full palette and component-theme vocabulary plus 281 generated `Zfa*` aliases (among them `ZfaColorScheme`, `ZfaSlateColorScheme`, `ZfaButtonTheme`, `ZfaThemeVariant`, `ZfaAnimatedTheme`, `ZfaDecoration`), so an engine-barrel consumer can write Zfa names for everything except the two names the certified layer already owns.

Sources: [zfa_theme.dart](lib/src/identified/theme/zfa_theme.dart#L12-L26), [zfa_theme_test.dart](test/identified/zfa_theme_test.dart#L12-L55), [zuraffa_app.dart](lib/src/identified/app/zuraffa_app.dart#L151-L158), [zfa.dart](lib/zfa.dart#L107-L119), [zfa_engine_aliases.dart](lib/src/identified/mapping/zfa_engine_aliases.dart#L241-L251), [zfa_engine_aliases.dart](lib/src/identified/mapping/zfa_engine_aliases.dart#L366-L420)

## Practical Recipes

| Goal | Write this | Why it works |
| --- | --- | --- |
| Switch palette | `ZfaThemeData(colorScheme: ZfaZincColorScheme.dark(), brightness: Brightness.dark)` | Palette and brightness are independent inputs |
| Palette by wire name | `ShadColorScheme.fromName(name, brightness: b)` | Twelve-name `switch`, throws on unknown |
| Add one brand color | `ShadColorScheme.copyWith(custom: {'brand': c})` | `custom` survives merges by union |
| Restyle one component globally | `ZfaThemeData(cardTheme: ZfaCardTheme(padding: …))` | Variant default is merged under your value |
| Restyle a subtree only | `ShadTheme.merge(data: …, child: …)` | Deep-merges against ambient data |
| Fully replace a component's look | construct its theme with `canMerge: false` | Short-circuits `merge` |
| Kill focus rings app-wide | `ZfaThemeData(disableSecondaryBorder: true)` | Selects the no-secondary-border variant |
| Animate light/dark | toggle `themeMode` on the shell | `ShadAnimatedTheme` lerps every field |

Sources: [data.dart](lib/src/theme/data.dart#L56-L62), [base.dart](lib/src/theme/color_scheme/base.dart#L43-L98), [theme.dart](lib/src/theme/theme.dart#L34-L45), [button.g.theme.dart](lib/src/theme/components/button.g.theme.dart#L143-L149)

## Verifying a Theme Change

Theme behavior is covered at three levels: the palette contract (`color_scheme_merge_test.dart` pins merge, custom-map union and the `canMerge: false` replacement, for both the scheme and the enclosing data class), the alias seam (`zfa_theme_test.dart` proves `ZfaTheme.of` and `ShadTheme.of` resolve the same instance and that the alias is the engine type), and component resolution (per-component tests read the expected value back out of `ShadTheme.of(context).colorScheme` rather than hard-coding a color, so a palette change updates the expectation with the code). Because `data.g.theme.dart` and every `*.g.theme.dart` are generated, a change to a theme class's fields requires re-running the generator — the committed generated files carry `// GENERATED CODE - DO NOT MODIFY BY HAND`.

Sources: [color_scheme_merge_test.dart](test/src/theme/color_scheme/color_scheme_merge_test.dart#L101-L165), [zfa_theme_test.dart](test/identified/zfa_theme_test.dart#L12-L41), [toggle_test.dart](test/src/components/toggle_test.dart#L104-L110), [button.g.theme.dart](lib/src/theme/components/button.g.theme.dart#L1-L6)

## Where to Go Next

Continue with [Typography, Text Themes and Theme Extension Generation](16-typography-text-themes-and-theme-extension-generation) for how `ShadTextTheme` is built, merged and extended, and how the `@themeGen` pipeline turns an annotated class into the generated part file. For the numeric layout tokens that live beside the palette in `ShadThemeData`, read [Responsive Layout and Breakpoints](17-responsive-layout-and-breakpoints). To see the alias seam in the context of the whole certified layer, return to [The Identified Layer: Certified Components and the Contract Protocol](12-the-identified-layer-certified-components-and-the-contract-protocol).