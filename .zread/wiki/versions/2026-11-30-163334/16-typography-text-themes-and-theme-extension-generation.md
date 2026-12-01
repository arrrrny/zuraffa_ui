This page documents how zuraffa_ui defines, resolves and extends typography: the thirteen-slot `ShadTextTheme` scale, the Geist font-family defaults, the Google Fonts interop layer, and the `@themeGen` code-generation seam that gives every component theme its `copyWith`/`merge`/`lerp` contract. It is the typography counterpart to [Theme Data, Color Schemes and Component Themes](15-theme-data-color-schemes-and-component-themes), which covers the color half of `ShadThemeData`.

## The Three-Layer Typography Stack

Typography in this package is not a single object but a resolution chain with three distinct layers, each with a different owner and a different lifetime. The **scale layer** is a pure function set that turns a font family string into thirteen concrete `TextStyle` values; it holds no state and no color. The **theme layer** (`ShadTextTheme`) is an immutable value object that carries those thirteen styles plus a `family`, an optional Google Font builder and a `custom` map; it is the object stored on `ShadThemeData`. The **bridge layer** lives in `ShadApp` and projects the theme layer onto Flutter's Material `TextTheme` so that raw Material widgets inherit the same family and the same Google Font.

```mermaid
graph TD
    A["ShadTextDefaultTheme<br/>static scale functions"] -->|"family: String"| B["ShadTextTheme<br/>13 slots + family + custom"]
    B -->|"merge(textTheme)"| C["ShadThemeData.textTheme"]
    C -->|"effectiveTextTheme"| D["ShadThemeVariant<br/>component themes"]
    C -->|"family + googleFontBuilder"| E["ShadApp.materialTheme<br/>Material TextTheme"]
    B -->|"custom map"| F["App extension<br/>custom['myCustomStyle']"]
```

Read the diagram top-down: the scale functions are the only place raw numbers live, `ShadTextTheme` is the only object user code constructs, and the two arrows out of `ShadThemeData` are the two consumption paths — component theming inside the package, and Material interop at the app root.

Sources: [text_styles_default.dart](lib/src/theme/text_theme/text_styles_default.dart#L1-L21), [theme.dart](lib/src/theme/text_theme/theme.dart#L181-L247), [data.dart](lib/src/theme/data.dart#L128-L130), [app.dart](lib/src/app.dart#L519-L576)

## The Type Scale: Thirteen Named Slots

`ShadTextDefaultTheme` is an `abstract class` of static methods, each taking a single required `family` parameter and returning a fully specified `TextStyle`. Every slot pins `decoration: TextDecoration.none`, `textBaseline: TextBaseline.alphabetic` and `leadingDistribution: TextLeadingDistribution.even`, so the scale is internally consistent and no slot inherits ambient text properties. The scale is deliberately *not* Material's fifteen-slot `TextTheme`; it is a shadcn-style editorial scale in which headings are heavy (`w800`/`w600`) and tracking is negative.

| Slot | Size | Weight | Height (line box) | Letter spacing | Style |
|---|---|---|---|---|---|
| `h1Large` | 48 | w800 | 48/48 | −0.4 | normal |
| `h1` | 36 | w800 | 40/36 | −0.4 | normal |
| `h2` | 30 | w600 | 36/30 | −0.4 | normal |
| `h3` | 24 | w600 | 32/24 | −0.4 | normal |
| `h4` | 20 | w600 | 28/20 | −0.4 | normal |
| `p` | 16 | w400 | 28/16 | 0 | normal |
| `blockquote` | 16 | w400 | 24/16 | 0 | **italic** |
| `table` | 16 | w700 | 24/16 | 0 | normal |
| `list` | 16 | w400 | 24/16 | 0 | normal |
| `lead` | 20 | w400 | 28/20 | 0 | normal |
| `large` | 18 | w600 | 28/18 | 0 | normal |
| `small` | 14 | w500 | 14/14 | 0 | normal |
| `muted` | 14 | w400 | 20/14 | 0 | normal |

Two slots are easy to misread. `table` is `w700` at the same size as `p` — it is a *header* style, not a body style. `small` has a line box exactly equal to its font size (14/14), which makes it a tight, single-line label style rather than a compact paragraph. `blockquote` is the only italic slot in the scale.

Sources: [text_styles_default.dart](lib/src/theme/text_theme/text_styles_default.dart#L6-L213)

## Font Family Resolution and the Geist Default

The package ships two variable fonts — `Geist` and `GeistMono` — declared in the `flutter: fonts:` block and referenced through two top-level constants whose values are *package-qualified* asset family names. Qualification matters: a family declared as `packages/zuraffa_ui/Geist` resolves inside the package's own asset manifest, so a consuming app cannot accidentally shadow it with a same-named family of its own.

| Constant | Value | Role |
|---|---|---|
| `kDefaultFontFamily` | `packages/zuraffa_ui/Geist` | Default for all thirteen slots |
| `kDefaultFontFamilyMono` | `packages/zuraffa_ui/GeistMono` | Opt-in monospace (OTP inputs, code-ish surfaces) |

Resolution happens in the `ShadTextTheme` factory, which computes an `effectiveFamily` once and threads it into every slot: `family ?? kDefaultFontFamily`, then, if a non-empty `package` was supplied, `'packages/$package/$effectiveFamily'`. `copyWith` performs the same computation but adds an `alreadyPrefixed` guard so an already-qualified family is not double-prefixed — a distinction worth knowing when you call `copyWith(package: ...)` on a theme that already carries a qualified family.

Sources: [text_styles_default.dart](lib/src/theme/text_theme/text_styles_default.dart#L3-L4), [pubspec.yaml](pubspec.yaml#L65-L71), [theme.dart](lib/src/theme/text_theme/theme.dart#L202-L205), [theme.dart](lib/src/theme/text_theme/theme.dart#L370-L380)

## ShadTextTheme Lifecycle: Construct, Merge, Apply, Lerp

`ShadTextTheme` exposes four distinct transformation verbs, and choosing the wrong one is the most common source of surprise. They differ in *what* they overwrite and in *how* they treat unset values.

```mermaid
graph LR
    A["ShadTextTheme(family: ...)"] -->|"fills defaults"| B["ShadTextTheme.custom(...)"]
    B -->|"merge(other)"| C["per-slot TextStyle.merge<br/>family from other"]
    B -->|"copyWith(...)"| D["slot replacement<br/>family recomputed"]
    B -->|"apply(...)"| E["uniform family / size factor<br/>display vs body color"]
    B -->|"lerp(a, b, t)"| F["TextStyle.lerp per slot<br/>family switches at t=0.5"]
```

| Verb | Overwrites | Null handling | Notes |
|---|---|---|---|
| `ShadTextTheme(...)` factory | everything, via scale defaults | `null` → default slot | Prefixes `package` unconditionally |
| `ShadTextTheme.custom(...)` | nothing | all slots required | The const constructor; `canMerge` defaults `true` |
| `merge(other)` | per-slot `TextStyle.merge` | `null` other → `this` | Returns `other` wholesale if `other.canMerge == false`; `custom` maps are spread-merged |
| `copyWith(...)` | only named slots | `null` → keep current | Recomputes `effectiveFamily`, guards double prefix |
| `apply(...)` | family, size factor/delta, colors, decoration | `null` → keep | `displayColor` hits `h1Large`–`h4`; `bodyColor` hits the rest **and** every `custom` entry |
| `lerp(a, b, t)` | all slots | requires both non-null (`!`) | `family` and `googleFontBuilder` switch at `t < 0.5` |

The `canMerge` flag is the escape hatch: a theme built with `canMerge: false` cannot be partially overridden — `merge` short-circuits and returns it unchanged, which is how a caller asserts "this typography is final". Note one asymmetry to keep in mind if you ever compare themes in tests: `operator ==` compares the thirteen slots, `family`, `googleFontBuilder` and `custom`, while `hashCode` additionally folds in `canMerge`.

Sources: [theme.dart](lib/src/theme/text_theme/theme.dart#L181-L247), [theme.dart](lib/src/theme/text_theme/theme.dart#L351-L424), [theme.dart](lib/src/theme/text_theme/theme.dart#L426-L601), [theme.dart](lib/src/theme/text_theme/theme.dart#L603-L682)

## Google Font Interop: `omitFamilyAndPackage` and `GoogleFontTextStyle`

Google Fonts integration is the reason two unusual utilities exist in this file. `OmitFamilyAndPackageExtension` rebuilds a `TextStyle` field-by-field while *dropping* `fontFamily` and `package` — everything else (including `fontVariations`, `fontFeatures`, `shadows`, `overflow`) is copied verbatim. This is the pre-processing step that lets a Google Font builder supply the family without fighting the bundled Geist family.

`GoogleFontTextStyle` then subclasses `TextStyle` and carries the `builder` plus an `overrideFamilyWithBuilder` flag. Its constructor resolves the family lazily: if `overrideFamilyWithBuilder` is `true` the builder always wins; otherwise the existing `fontFamily` wins, and the builder is consulted only when the style has a `fontWeight` or `fontStyle` to key on. `copyWith` re-resolves the family on every call, so a copied Google-Font style keeps tracking the builder instead of freezing a stale family name. The class exists as a workaround for a documented Flutter google_fonts issue, referenced in the source comment.

`ShadTextTheme.fromGoogleFont(builder, textTheme: ...)` is the composition root: it takes a base theme (defaulting to `ShadDefaultThemeVariant.defaultTextTheme`), strips family/package from each of the thirteen slots, wraps each in a `GoogleFontTextStyle`, and maps `custom` through the same transform — merging any extra `custom` entries passed alongside.

Sources: [theme.dart](lib/src/theme/text_theme/theme.dart#L7-L36), [theme.dart](lib/src/theme/text_theme/theme.dart#L38-L59), [theme.dart](lib/src/theme/text_theme/theme.dart#L61-L179), [theme.dart](lib/src/theme/text_theme/theme.dart#L249-L327)

## Material TextTheme Bridging in ShadApp

`ShadApp` derives a Material `ThemeData` from the active `ShadThemeData` in `materialTheme`. Two typography facts cross that boundary: the family becomes `ThemeData.fontFamily`, and the Google Font builder is applied to Material's own fifteen-slot `TextTheme` by `applyGoogleFontToTextTheme`. That function is a no-op when the builder is `null`; otherwise it wraps every Material slot in a `GoogleFontTextStyle` with `overrideFamilyWithBuilder: true`, after stripping family and package from each. The result is that a `Material` widget placed inside a `ShadApp` renders in the same family as the shad components around it, and a `materialThemeBuilder` hook can still post-process the outcome.

Sources: [app.dart](lib/src/app.dart#L519-L576), [app.dart](lib/src/app.dart#L804-L886)

## Extending the Text Theme with Custom Slots

The `custom` map is the sanctioned extension point: a `Map<String, TextStyle>` that survives every transformation. It is spread-merged by `merge` (`{...custom, ...other.custom}`), rebuilt by `apply` with `bodyColor`, interpolated by `lerp` over the union of both key sets, and mapped through the Google Font builder by `fromGoogleFont`. Because it is a plain string-keyed map, the idiomatic consumption pattern is a local extension that gives the key a typed getter — the bundled example app does exactly this, defining `myCustomStyle` once and reading it as `ShadTheme.of(context).textTheme.myCustomStyle`.

```dart
// lib/pages/typography.dart — the extension pattern
extension CustomStyleExtension on ShadTextTheme {
  TextStyle get myCustomStyle => custom['myCustomStyle']!;
}

// lib/main.dart — the declaration, per brightness
textTheme: ShadTextTheme(
  custom: {
    'myCustomStyle': const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: Colors.blue,
    ),
  },
),
```

The example declares the key twice — once in `theme` and once in `darkTheme` with a different color — which is the intended way to make a custom slot brightness-aware: the key is stable, the value is not.

Sources: [theme.dart](lib/src/theme/text_theme/theme.dart#L314-L326), [theme.dart](lib/src/theme/text_theme/theme.dart#L422), [theme.dart](lib/src/theme/text_theme/theme.dart#L586-L599), [theme.dart](lib/src/theme/text_theme/theme.dart#L627-L630), [typography.dart](example/lib/pages/typography.dart#L8-L12), [main.dart](example/lib/main.dart#L180-L207)

## Theme Extension Generation: `@themeGen` and the `.g.theme.dart` Seam

Every component theme in this package is a hand-written class with a generated mixin. The class is annotated `@themeGen` (or `@ThemeGen()` for the root), declares `part '<name>.g.theme.dart'`, and mixes in `_$<Name>`; the generator emits `canMerge`, `lerp`, `copyWith`, `merge`, `operator ==` and `hashCode`. The build target is scoped narrowly — `theme_extensions_builder` runs `generate_for: lib/src/theme/**.dart` — which is why the generated files are `data.g.theme.dart` plus one `.g.theme.dart` beside each of the thirty-nine component theme files.

```mermaid
graph TD
    A["card.dart<br/>@themeGen class ShadCardTheme"] -->|"part 'card.g.theme.dart'"| B["card.g.theme.dart<br/>mixin _$ShadCardTheme"]
    B -->|"provides"| C["canMerge / lerp / copyWith"]
    B -->|"provides"| D["merge / == / hashCode"]
    A -->|"with _$ShadCardTheme"| E["ShadCardTheme"]
    F["data.dart<br/>@ThemeGen() ShadThemeData"] -->|"part 'data.g.theme.dart'"| G["_$ShadThemeData"]
    G -->|"textTheme: ShadTextTheme.lerp(...)"| H["ShadThemeData.lerp"]
    G -->|"textTheme: _this.textTheme.merge(...)"| I["ShadThemeData.merge"]
```

The generated `merge` is uniform across all component themes: return `other` when `other.canMerge` is `false`, otherwise `copyWith` with each field taken from `other` and nested theme objects merged recursively. For `ShadThemeData` specifically, the typography field follows the same rule — `textTheme: _this.textTheme.merge(other.textTheme)` — and `lerp` delegates to `ShadTextTheme.lerp`, which is the hand-written implementation, not a generated one. That hand-written `lerp` is what makes `ShadAnimatedTheme` and `ShadThemeDataTween` able to animate a theme change without dropping the `custom` map.

Two build notes matter for contributors. `build.yaml` opens with a comment explaining that `zfa build` refuses this file because the repository registers no zorphy builder, and that the refactor pass's `dart format`/`analyze` steps are therefore run manually. And the slang builder is deliberately switched to its `legacy` variant because the default writer cannot overwrite committed `.g.dart` files on a fresh checkout.

Sources: [card.dart](lib/src/theme/components/card.dart#L1-L9), [card.g.theme.dart](lib/src/theme/components/card.g.theme.dart#L12-L120), [data.dart](lib/src/theme/data.dart#L51-L55), [data.g.theme.dart](lib/src/theme/data.g.theme.dart#L12-L13), [data.g.theme.dart](lib/src/theme/data.g.theme.dart#L96), [data.g.theme.dart](lib/src/theme/data.g.theme.dart#L387-L430), [build.yaml](lib/../build.yaml#L1-L41), [theme.dart](lib/src/theme/theme.dart#L98-L159)

## Consuming Typography in Components and UINode

Inside the package, `ShadThemeVariant` receives the already-merged `effectiveTextTheme` and threads it into component themes: `ShadDefaultThemeVariant.textTheme()` simply returns it, while `inputTheme`, `alertTheme`, `dialogTheme`, `tableTheme` and the calendar family derive their `TextStyle` fields from named slots with `copyWith` and the `fallback` extension. `fallback` is the null-coalescing counterpart to `copyWith`: it fills only properties that are currently `null`, which is how a component theme can supply a color without clobbering a size the scale already set.

At the widget level the resolution order is consistently *widget parameter → component theme → text theme slot* — for example a button resolves `widget.textStyle ?? buttonTheme(theme).textStyle ?? theme.textTheme.small`, and an alert composes `textTheme.p.copyWith(...).merge(theme.titleStyle).merge(titleStyle)` so that both the theme-level and widget-level overrides win over the scale. The generative-UI layer reuses the same slots: the text node mapper switches on a style name and returns `h1`–`h4`, `muted`, `small`, `large`, a bolded `p`, or `p` as the default.

Sources: [default_theme_variant.dart](lib/src/theme/themes/default_theme_variant.dart#L865-L867), [default_theme_variant.dart](lib/src/theme/themes/default_theme_variant.dart#L240-L253), [default_theme_variant.dart](lib/src/theme/themes/default_theme_variant.dart#L617-L646), [text_style.dart](lib/src/utils/extensions/text_style.dart#L3-L69), [button.dart](lib/src/components/button.dart#L1010-L1013), [alert.dart](lib/src/components/alert.dart#L242-L254), [node_mappers.dart](lib/src/uinode/render/node_mappers.dart#L114-L127)

## Surface, Aliases and Verification

On the public surface, `ShadTextTheme` and `ShadTextDefaultTheme` are exported from the engine barrel `lib/zfa.dart` and aliased as `ZfaTextTheme` and `ZfaTextDefaultTheme` in the generated brand map, so a skin writing Zfa names only never spells a `Shad` identifier. The certified barrel `lib/zuraffa_ui.dart` deliberately does *not* export them: it carries only `ZfaTheme`/`ZfaThemeData`, which are `typedef`s of `ShadTheme`/`ShadThemeData` and therefore expose `textTheme` structurally without naming the engine type. The `GoogleFontTextStyle` class, the `GoogleFontBuilder` typedef and the `omitFamilyAndPackage` extension have no Zfa alias — they are reached by dot notation or through `ShadTextTheme.fromGoogleFont`, consistent with the generator's rule that extensions cannot be aliased.

When you change the scale, four things must move together: the static functions in `text_styles_default.dart`, the `defaultTextTheme` getter that wires them to `kDefaultFontFamily`, the thirteen `TextStyle.lerp` calls in `ShadTextTheme.lerp`, and the `==`/`hashCode` pair. The bundled `/typography` page in the example app renders all thirteen slots plus the custom slot and a monospace toggle, which makes it the fastest visual regression check available.

Sources: [zfa.dart](lib/zfa.dart#L96-L99), [zfa_engine_aliases.dart](lib/src/identified/mapping/zfa_engine_aliases.dart#L254-L258), [zfa_engine_aliases.dart](lib/src/identified/mapping/zfa_engine_aliases.dart#L22-L27), [zuraffa_ui.dart](lib/zuraffa_ui.dart#L11-L19), [zfa_theme.dart](lib/src/identified/theme/zfa_theme.dart#L13-L23), [default_theme_variant.dart](lib/src/theme/themes/default_theme_variant.dart#L392-L409), [typography.dart](example/lib/pages/typography.dart#L21-L137)

## Where to Go Next

For the color half of the same `ShadThemeData` object — `ShadColorScheme`, the `custom` color map and per-component color themes — continue to [Theme Data, Color Schemes and Component Themes](15-theme-data-color-schemes-and-component-themes). To see how the scale interacts with layout density and `ShadBreakpoints`, read [Responsive Layout and Breakpoints](17-responsive-layout-and-breakpoints). For the contract protocol that governs which theme names are certified for skin consumption, see [The Identified Layer: Certified Components and the Contract Protocol](12-the-identified-layer-certified-components-and-the-contract-protocol), and for the alias mechanics behind `ZfaTextTheme`, see [The Zfa Brand Map and Alias Code Generation](13-the-zfa-brand-map-and-alias-code-generation).