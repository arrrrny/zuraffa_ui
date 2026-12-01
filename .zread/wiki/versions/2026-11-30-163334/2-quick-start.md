This page takes you from an empty Flutter project to a running Zuraffa UI app in five verifiable steps: install the package, pick an import surface, mount the certified app shell, drop in certified components, and confirm the wiring works. Everything here is deliberately narrow — it covers only the path a first-time consumer walks, and defers component depth, theming, and the generative-UI substrate to the pages listed at the end.

## What You Need Before Starting

Zuraffa UI is a **repackage of the `shadcn_ui` Flutter port**, renamed end to end and extended with a certified `Zfa*` vocabulary. Because the 0.60.0 upstream line migrated off `package:flutter/material.dart` onto the standalone `material_ui` and `cupertino_ui` packages, the toolchain floor is higher than a typical Flutter library: the package declares a Dart SDK constraint of `>=3.11.0 <4.0.0` and a Flutter floor of `>=3.47.0`, and a consumer that ignores this will fail at resolution rather than at compile time.

| Requirement | Minimum | Where it is declared |
| :--- | :--- | :--- |
| Dart SDK | 3.11.0 | `environment.sdk` in the package manifest |
| Flutter | 3.47.0 | `environment.flutter` in the package manifest |
| Package version to request | `^7.6.0` | `version` in the package manifest |
| Platforms | Any Flutter target (mobile, desktop, web) | No platform gating in the manifest |

Sources: [pubspec.yaml](pubspec.yaml#L1-L16), [CHANGELOG.md](CHANGELOG.md#L27-L29)

## Step 1 — Install the Package

Run the command below from the root of your Flutter project, or add the dependency by hand to `pubspec.yaml`. The package name is `zuraffa_ui`; there is no `shadcn_ui` dependency to add, and the repository's own import-hygiene gate fails any file that still imports the upstream package name, so a clean install never drags the old identifier along.

```bash
flutter pub add zuraffa_ui
```

```yaml
dependencies:
  zuraffa_ui: ^7.6.0
```

The package ships the Geist and GeistMono font families inside itself, registered under `packages/zuraffa_ui/Geist`, so you do not need to declare fonts or copy assets to get the default typography.

Sources: [pubspec.yaml](pubspec.yaml#L1-L16), [pubspec.yaml](pubspec.yaml#L64-L72), [test/identified/barrel_surface_test.dart](test/identified/barrel_surface_test.dart#L163-L189)

## Step 2 — Choose an Import Surface

This is the one decision a beginner must make consciously, because the package exposes **three public libraries** with different purposes. The certified barrel `package:zuraffa_ui/zuraffa_ui.dart` exports *only* the identified layer — the app shell, six certified components, the theme aliases and the contract kit — and its own barrel test asserts that every export path starts with `src/identified/`. The engine barrel `package:zuraffa_ui/zfa.dart` carries the full upstream component set plus a generated `Zfa*` alias for every public `Shad*` name, so consuming code never has to type an engine name. The UINode surface `package:zuraffa_ui/uinode.dart` is the generative-UI substrate and is also re-exported from the engine barrel.

```mermaid
flowchart TD
    A["Your app"] --> B["package:zuraffa_ui/zuraffa_ui.dart<br/>certified skin barrel"]
    A --> C["package:zuraffa_ui/zfa.dart<br/>engine barrel + Zfa aliases"]
    A --> D["package:zuraffa_ui/uinode.dart<br/>generative UI substrate"]
    B --> B1["ZuraffaApp, ZfaButton, ZfaInput,<br/>ZfaCard, ZfaSheet, ZfaDialog,<br/>ZfaToaster, ZfaTheme/Data, contract kit"]
    C --> C1["Every engine component<br/>(Accordion … Tooltip)"]
    C --> C2["Generated Zfa* aliases<br/>(ZfaTooltip, ZfaSelect, …)"]
    C --> C3["Everything the skin barrel has"]
    D --> D1["ShadNode, parser, renderer,<br/>action registry"]
```

| Surface | Import | Gives you | Use it when |
| :--- | :--- | :--- | :--- |
| Certified skin barrel | `package:zuraffa_ui/zuraffa_ui.dart` | App shell + 6 certified components + theme aliases + contract kit | You want the certified vocabulary and nothing else |
| Engine barrel | `package:zuraffa_ui/zfa.dart` | Full component set, `Zfa*` aliases, UINode, and the certified surface | You need components beyond the certified six |
| UINode surface | `package:zuraffa_ui/uinode.dart` | Node union, parser, renderer, action registry | You render UI from JSON |

Sources: [lib/zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L20), [lib/zfa.dart](lib/zfa.dart#L1-L17), [lib/zfa.dart](lib/zfa.dart#L194-L203), [test/identified/barrel_surface_test.dart](test/identified/barrel_surface_test.dart#L101-L161)

## Step 3 — Mount the Certified App Shell

`ZuraffaApp` is the front door. It is a `StatefulWidget` that wraps the engine's `ShadApp` and, in one place, mounts the contract infrastructure a skin would otherwise assemble by hand: the route-contract observer appended to your `navigatorObservers`, a shared `ZfaAuditBus`, the violation chrome overlaid through `builder`, and a `ScaffoldMessenger` above the navigator so Material feedback APIs resolve for every widget under the shell. Theme, toaster and sonner come from the wrapped engine app, so you do not mount them yourself.

```dart
import 'package:zuraffa_ui/zuraffa_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ZuraffaApp(
      theme: ZfaThemeData(brightness: Brightness.light),
      darkTheme: ZfaThemeData(brightness: Brightness.dark),
      themeMode: ThemeMode.system,
      home: const HomePage(),
    );
  }
}
```

`ZfaThemeData` is a **type alias**, not a copy: it *is* the engine's `ShadThemeData`, with constructors and statics intact, which keeps the identified layer a zero-cost rename that upstream merges cannot break. The same file re-exports `ThemeMode` from `material_ui`, and both barrels carry it, so you never need a direct `material_ui` dependency just to name a theme mode.

Sources: [lib/src/identified/app/zuraffa_app.dart](lib/src/identified/app/zuraffa_app.dart#L6-L58), [lib/src/identified/app/zuraffa_app.dart](lib/src/identified/app/zuraffa_app.dart#L202-L271), [lib/src/identified/theme/zfa_theme.dart](lib/src/identified/theme/zfa_theme.dart#L1-L23)

## Step 4 — Add Certified Components

The certified set is intentionally small — six components plus the shell — and each one carries the typed contract protocol so runtime auditors can identify it without grepping source. Every certified widget answers `contractId` and `contractEnabled` directly, and `SkinContractKit.certifiedIds` enumerates the whole vocabulary.

| Widget | Contract id | Notes for a first screen |
| :--- | :--- | :--- |
| `ZuraffaApp` | `zfa.app` | The shell; mounts the audit observer and messenger |
| `ZfaButton` | `zfa.button` | Named constructors: primary, `.outline`, `.secondary`, `.destructive`, `.ghost`, `.link`, `.raw` |
| `ZfaInput` | `zfa.input` | `placeholder` is a widget; `maxLines` defaults to 1 |
| `ZfaCard` | `zfa.card` | `title`, `description`, `footer`, `leading`, `trailing`, `padding` |
| `ZfaSheet` | `zfa.sheet` | Present with `ZfaSheet.show(context, …)` |
| `ZfaDialog` | `zfa.dialog` | Present with `ZfaDialog.show(context, …)` |
| `ZfaToaster` | `zfa.toaster` | Already mounted by the shell; construct only in a custom shell |

A first screen that exercises four of them at once looks like this — note that the button variants are named constructors, so a skin never spells an engine name:

```dart
ZfaCard(
  title: const Text('Session'),
  description: const Text('Signed in as skin operator'),
  child: Column(
    children: [
      ZfaInput(
        placeholder: const Text('you@skin.lane'),
        onChanged: audit,
      ),
      ZfaButton(
        onPressed: submit,
        child: const Text('Continue'),
      ),
      ZfaButton.outline(
        onPressed: cancel,
        child: const Text('Cancel'),
      ),
    ],
  ),
)
```

Sources: [lib/src/identified/components/zfa_button.dart](lib/src/identified/components/zfa_button.dart#L13-L154), [lib/src/identified/components/zfa_input.dart](lib/src/identified/components/zfa_input.dart#L6-L38), [lib/src/identified/components/zfa_card.dart](lib/src/identified/components/zfa_card.dart#L6-L30), [lib/src/identified/contract/skin_contract_kit.dart](lib/src/identified/contract/skin_contract_kit.dart#L130-L142)

## Step 5 — Run It and Confirm the Wiring

Start the app with `flutter run` from your project root. Two behaviours confirm the shell is live: the app renders with the certified theme, and any route pushed **without a name** raises a visible `Zfa contract violation` banner, because `ZuraffaRouteObserver` reports unnamed pushes into the audit bus as `route.unidentified`. Push a route with `RouteSettings(name: 'zfa.detail')` and the banner stays clear — that contrast is the fastest possible proof the contract layer is actually mounted.

```mermaid
flowchart LR
    A["flutter run"] --> B["ZuraffaApp mounts<br/>observer + bus + chrome"]
    B --> C{"Push a route"}
    C -->|"no name"| D["route.unidentified<br/>banner appears"]
    C -->|"RouteSettings(name: …)"| E["contract-clean<br/>no banner"]
    D --> F["Fix: name the route"]
    F --> E
```

If you prefer to see the library in motion before writing your own shell, the repository bundles two runnable apps: `example/` is a component gallery whose pages are registered in a single route map, and `playground/` is the web build embedded in the documentation site. The example app depends on the package by path, so it always exercises the working tree rather than a published version.

Sources: [lib/src/identified/contract/skin_contract_kit.dart](lib/src/identified/contract/skin_contract_kit.dart#L74-L112), [test/identified/zuraffa_app_test.dart](test/identified/zuraffa_app_test.dart#L12-L75), [example/lib/main.dart](example/lib/main.dart#L57-L113), [example/pubspec.yaml](example/pubspec.yaml#L11-L16)

## Project Layout After Setup

A consuming app stays small; the package behind it is what carries the structure. The tree below shows only the parts a beginner touches, with the identified layer called out because that is the only layer the certified barrel exposes.

```
your_app/
├── lib/
│   └── main.dart              # ZuraffaApp + Zfa* components
└── pubspec.yaml               # zuraffa_ui: ^7.6.0

zuraffa_ui/ (the package)
├── lib/
│   ├── zuraffa_ui.dart        # certified skin barrel (identified only)
│   ├── zfa.dart               # engine barrel + generated Zfa* aliases
│   ├── uinode.dart            # generative-UI surface
│   └── src/
│       ├── identified/        # app shell, 6 components, contract kit, theme
│       ├── components/        # the engine component set
│       ├── theme/             # color schemes, component themes, text themes
│       └── i18n/              # localization delegates and strings
├── example/                   # runnable component gallery
└── playground/                # web build used by the docs site
```

Sources: [lib/zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L20), [lib/zfa.dart](lib/zfa.dart#L46-L101), [example/lib/main.dart](example/lib/main.dart#L1-L60), [playground/lib/main.dart](playground/lib/main.dart#L110-L132)

## Troubleshooting First-Run Problems

The four failures below account for nearly every first-run report, and each has a mechanical fix rather than a design decision behind it.

| Symptom | Cause | Fix |
| :--- | :--- | :--- |
| `argument_type_not_assignable` on `themeMode` | You passed the Flutter SDK's `ThemeMode` while also importing `package:flutter/material.dart`; `material_ui` re-declares the enum instead of re-exporting it | Import `package:flutter/material.dart` with `hide ThemeMode`, or take `ThemeMode` from the Zuraffa barrel |
| `ScaffoldMessenger` not found in a routed app | A router-based shell cannot attach navigator observers, and a hand-rolled `ShadApp.router` mounts no messenger | Use `ZuraffaApp.router`, which mounts the messenger above the router; add the kit's observer to your delegate's navigator for route auditing |
| Red `Zfa contract violation` banner on every push | Routes are pushed without `RouteSettings.name` | Name the route, or pass `routeSettings` to `ZfaDialog.show` / `ZfaSheet.show` |
| Missing localizations errors from Material widgets | A custom shell without the delegate chain | `ShadApp` already yields the Shad, Material and SDK delegates by default; only a fully custom `appBuilder` needs them added |

Sources: [docs/src/content/docs/index.md](docs/src/content/docs/index.md#L90-L112), [lib/src/identified/app/zuraffa_app.dart](lib/src/identified/app/zuraffa_app.dart#L60-L119), [lib/src/app.dart](lib/src/app.dart#L434-L461), [CHANGELOG.md](CHANGELOG.md#L3-L5)

## Where to Go Next

Follow the catalog in order: the next page expands the install step into a full import-surface decision, then the certified shell gets its own build walkthrough, and the bundled apps get a guided tour. From there the component pages take over.

1. [Installing the Package and Choosing an Import Surface](3-installing-the-package-and-choosing-an-import-surface) — the decision from Step 2 in full.
2. [Building Your First App with the Certified App Shell](4-building-your-first-app-with-the-certified-app-shell) — `ZuraffaApp` constructor by constructor.
3. [Trying the Bundled Example and Playground Apps](5-trying-the-bundled-example-and-playground-apps) — running the two in-repo apps.
4. [Component Catalog: Buttons, Cards, Inputs and Overlays](6-component-catalog-buttons-cards-inputs-and-overlays) — the wider component vocabulary.
5. [Theme Data, Color Schemes and Component Themes](15-theme-data-color-schemes-and-component-themes) — restyling what you just built.
6. [UINode Pipeline: From Wire JSON to Widget Tree](19-uinode-pipeline-from-wire-json-to-widget-tree) — the generative-UI path.

For orientation before any of these, [Overview](1-overview) frames the fork lineage and the three-library split.