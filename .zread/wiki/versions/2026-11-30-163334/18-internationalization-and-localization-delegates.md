Every polished app eventually needs to speak more than one language. In this package, internationalization (i18n) is not an afterthought bolted onto individual widgets — it is a **first-class localization delegate** that the certified app shell installs automatically. This page explains, from the ground up, how translated strings are defined, generated, resolved per locale, and made available to any widget through a single line of code. By the end you will understand the full path from a YAML translation file to `ShadLocalizations.of(context).input.copy` rendering "Copy" in English or "Copia" in Italian.

Sources: [localizations_delegate.dart](lib/src/i18n/localizations_delegate.dart#L1-L59), [strings.g.dart](lib/src/i18n/strings.g.dart#L1-L17)

## The Big Picture: How the Pieces Fit

Before diving into code, it helps to see how the four moving parts relate. The **source of truth** is a set of YAML files (one per language). A code generator turns those into Dart classes. A **delegate** bridges Flutter's locale system to those classes, and the **app shell** wires the delegate into the widget tree so any descendant can look up the current language's strings.

```mermaid
flowchart TD
    YAML["en.i18n.yaml + 81 other locale files<br/>(source of truth)"] -->|dart run slang| GEN["strings.g.dart + strings_&lt;locale&gt;.g.dart<br/>(generated Dart classes)"]
    GEN --> ENUM["ShadLocale enum<br/>(82 locales, buildSync)"]
    GEN --> DATA["ShadLocalizationsData<br/>(typed string getters)"]
    ENUM --> DELEGATE["GlobalShadLocalizations<br/>(LocalizationsDelegate)"]
    DATA --> DELEGATE
    DELEGATE -->|installed by| APP["ShadApp.effectiveLocalizationsDelegates"]
    APP --> LOOKUP["ShadLocalizations.of(context)"]
    LOOKUP --> WIDGET["Your widgets read translated strings"]
```

The key insight for a beginner: you almost never touch the delegate or generated files directly. You edit a YAML file, run one command, and the app shell handles the rest. The delegate is the invisible glue that makes `ShadLocalizations.of(context)` return the right language.

Sources: [strings.g.dart](lib/src/i18n/strings.g.dart#L1-L17), [app.dart](lib/src/app.dart#L443-L461)

## Defining Strings: The YAML Source of Truth

Translations live in flat YAML files named `<language>.i18n.yaml`. The English file is the reference set that all other languages mirror. Each file is organized into named groups (`timePicker`, `datePicker`, `input`, `keyboardToolbar`), and each group contains simple key-value string pairs. There are 82 locale files in total, contributing 11 strings each.

```yaml
timePicker:
  hours: "Hours"
  minutes: "Minutes"
  periodPlaceholder: "AM"
input:
  cut: "Cut"
  copy: "Copy"
  paste: "Paste"
  selectAll: "Select All"
keyboardToolbar:
  done: "Done"
```

The nested structure becomes a nested path in code: `timePicker.hours`, `input.copy`, and so on. This means the YAML hierarchy is not just organizational — it directly determines how you access the string later. To add a new translatable string, you add the key to the English file and to each locale file, then regenerate.

Sources: [en.i18n.yaml](lib/src/i18n/en.i18n.yaml#L1-L19), [strings.g.dart](lib/src/i18n/strings.g.dart#L3-L7)

## Code Generation: From YAML to Typed Dart

The package uses **slang** (declared as a dependency alongside `slang_flutter` and `slang_build_runner`) to transform YAML into Dart. Running `dart run slang` produces two kinds of files: a central `strings.g.dart` that imports every locale, and one `strings_<locale>.g.dart` per language (for example `strings_en.g.dart`). Every generated file is marked "Generated file. Do not edit" and is excluded from coverage, so you should treat them as build artifacts.

The central file declares the **`ShadLocale` enum**, which lists all 82 supported locales. Each enum value carries a language code (and optionally script/country codes) and knows how to build its own translation data through `buildSync()`. English is defined first because it is the base locale that everything falls back to.

| Generated Artifact | Role |
|---|---|
| `strings.g.dart` | Central hub: `ShadLocale` enum, `buildSync()` switch, `AppLocaleUtils` |
| `strings_<locale>.g.dart` | One `ShadLocalizationsData<Locale>` class per language |
| `en.i18n.yaml` … `zu.i18n.yaml` | Hand-edited source files (82 total) |

Sources: [strings.g.dart](lib/src/i18n/strings.g.dart#L100-L216), [strings_en.g.dart](lib/src/i18n/strings_en.g.dart#L1-L42), [pubspec.yaml](pubspec.yaml#L31-L47)

## The Shape of a Translation: ShadLocalizationsData

Each locale compiles to a class extending `ShadLocalizationsData`, which mixes in slang's `BaseTranslations`. The English version is the canonical class; other locales are typedefs or subclasses of the same shape. Strings are exposed as **typed getters** grouped into sub-objects that mirror the YAML groups.

```dart
// Access is fully typed — no string keys, no typos
final l = ShadLocalizations.of(context);
l.input.copy;              // "Copy"
l.timePicker.hours;        // "Hours"
l.keyboardToolbar.done;    // "Done"
```

Because the getters are real Dart members, your IDE autocompletes them and the compiler catches mistakes. There is also a flat-map escape hatch (`operator[]` and a `_flatMapFunction` switch keyed by paths like `'input.cut'`) for rare edge cases where you need to look up a string by a dynamic key rather than a compile-time getter.

Sources: [strings_en.g.dart](lib/src/i18n/strings_en.g.dart#L37-L135), [strings.g.dart](lib/src/i18n/strings.g.dart#L215-L233)

## The Delegate: Bridging Flutter and slang

`GlobalShadLocalizations` is a Flutter `LocalizationsDelegate<ShadLocalizationsData>`. This is the object Flutter's localization machinery calls when it needs the strings for the current locale. It is a `const` singleton exposed as `GlobalShadLocalizations.delegate`, so it can be referenced without allocation.

Its `load` method performs a **three-tier fallback** to guarantee a string set is always available: first it tries an exact language-plus-country match, then a language-only match, and finally it falls back to English. Crucially, it returns a `SynchronousFuture`, meaning the strings are ready on the very first frame — there is no async loading flicker when the app starts in a non-English locale.

| Method | Behavior |
|---|---|
| `isSupported(locale)` | Always returns `true` — the delegate accepts any locale |
| `load(locale)` | Exact match → language-only → English, returned synchronously |
| `shouldReload(old)` | Always `false` — loaded data never needs reloading |

A companion helper, `ShadLocalizations.of(context)`, reads the nearest `Localizations` ancestor and returns its data, defaulting to a fresh English instance if no delegate is present. This makes lookups safe even in tests or partial widget trees.

Sources: [localizations_delegate.dart](lib/src/i18n/localizations_delegate.dart#L9-L59)

## Wiring It Into the App Shell

You do not have to register the delegate yourself — `ShadApp` does it for you. The shell's `effectiveLocalizationsDelegates` getter assembles the full delegate chain: any delegates you pass explicitly, then `GlobalShadLocalizations.delegate`, then the material_ui delegates, and finally the Flutter SDK's `GlobalMaterialLocalizations`. That last entry exists because widgets from `package:flutter/material` (Scaffold, AppBar, tooltips) look up the SDK's material localizations type, which the forked material library does not provide on its own.

The shell also exposes the standard `locale`, `supportedLocales`, `localeResolutionCallback`, and `localeListResolutionCallback` parameters (defaulting to `Locale('en', 'US')`), passing them straight through to the underlying `WidgetsApp`. The result is that setting a locale on `ShadApp` is all it takes to switch the entire app's language.

```mermaid
flowchart LR
    USER["Your explicit<br/>localizationsDelegates"] --> CHAIN
    CHAIN["effectiveLocalizationsDelegates"] --> SHAD["GlobalShadLocalizations.delegate"]
    SHAD --> MAT["GlobalMaterialLocalizations.delegates<br/>(material_ui fork)"]
    MAT --> SDK["SDK GlobalMaterialLocalizations.delegate"]
    SDK --> WIDGETSAPP["WidgetsApp.localizationsDelegates"]
```

Sources: [app.dart](lib/src/app.dart#L443-L461), [app.dart](lib/src/app.dart#L300-L316), [app.dart](lib/src/app.dart#L625-L665)

## Using Translations in Practice

Reading a translated string is a single expression. Pass a `locale` and `supportedLocales` to `ShadApp`, then call `ShadLocalizations.of(context)` anywhere below it in the tree.

```dart
ShadApp(
  locale: const Locale('it'),
  supportedLocales: const [Locale('it')],
  home: Builder(
    builder: (context) =>
        Text(ShadLocalizations.of(context).input.copy), // renders "Copia"
  ),
)
```

The bundled test suite proves two guarantees a beginner can rely on. First, a non-English locale is correct on the **first frame** — the Italian test asserts "Copia" appears immediately after `pumpWidget`, confirming the synchronous load. Second, **every one of the 82 locales builds synchronously**, which matters on the web where a deferred locale would otherwise be a separate `.part.js` that a tab opened before a deploy could fail to fetch.

Sources: [localizations_delegate_test.dart](test/src/i18n/localizations_delegate_test.dart#L5-L24), [strings_test.dart](test/src/i18n/strings_test.dart#L5-L14)

## Where It Is Exported

Both the delegate and the generated strings are re-exported from the `zfa` barrel under a "Localizations" section, so importing the package surface gives you `GlobalShadLocalizations`, `ShadLocalizations`, the `ShadLocale` enum, and `ShadLocalizationsData` without any extra import. This is why the tests can simply `import 'package:zuraffa_ui/zfa.dart';` and use everything.

Sources: [zfa.dart](lib/zfa.dart#L97-L99)

## Next Steps

Now that you understand how localized strings flow through the app, continue building out your foundation:

- [Typography, Text Themes and Theme Extension Generation](16-typography-text-themes-and-theme-extension-generation) — pair your localized text with the package's typography system.
- [Building Your First App with the Certified App Shell](4-building-your-first-app-with-the-certified-app-shell) — see how `ShadApp` assembles theme, localization, and routing together.
- [Responsive Layout and Breakpoints](17-responsive-layout-and-breakpoints) — adapt layouts (including right-to-left considerations) across screen sizes.