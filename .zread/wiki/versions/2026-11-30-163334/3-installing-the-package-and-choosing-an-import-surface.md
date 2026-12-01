This page takes a Flutter application from **no dependency** to a **resolved `zuraffa_ui` package with the correct Dart import**. It focuses on installation and library selection; it does not build the application screen or explore the component catalog. The central decision is not which package version to use, but which of the package’s three public libraries each Dart file should import.

Sources: [pubspec.yaml](pubspec.yaml#L1-L16), [zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L19)

## Before You Install

The package name is **`zuraffa_ui`**. That is the name your application depends on and the name used in every application import. The source checkout declares version **7.6.0**, Dart **`>=3.11.0 <4.0.0`**, and Flutter **`>=3.47.0`**. Check these constraints before troubleshooting a dependency-resolution failure.

Sources: [pubspec.yaml](pubspec.yaml#L1-L16)

The package registers the **Geist** and **GeistMono** fonts itself. You do not need to copy those font files into your application or declare them in your application’s `pubspec.yaml`. The default font constants also use the `packages/zuraffa_ui/...` namespace, which is how Flutter resolves fonts supplied by a dependency.

Sources: [pubspec.yaml](pubspec.yaml#L64-L71), [text_styles_default.dart](lib/src/theme/text_theme/text_styles_default.dart#L1-L4)

## Install the Package

Run the following command from your **application’s root directory**, alongside its `pubspec.yaml`:

```bash
flutter pub add zuraffa_ui
```

The command adds the dependency and resolves the package graph. If you edit `pubspec.yaml` manually instead, run `flutter pub get` afterward. The manual hosted-package form is:

```yaml
dependencies:
  zuraffa_ui: ^7.6.0
```

The `^7.6.0` example matches the version declared by this checkout. In a hosted application, allowing `flutter pub add` to write the constraint is the safer starting point because it selects a compatible published version rather than relying on a version copied from documentation.

Sources: [pubspec.yaml](pubspec.yaml#L1-L16), [README.md](README.md#L22-L27)

### Installing from a Local Checkout

Use a **path dependency** when your application must consume a checkout on your machine. The bundled example uses `path: ..` because its `pubspec.yaml` is inside the package repository. An external application would instead point to the checkout’s location:

```yaml
dependencies:
  flutter:
    sdk: flutter
  zuraffa_ui:
    path: ../zuraffa_ui
```

Then resolve dependencies from the application root:

```bash
flutter pub get
```

The bundled example and playground both use this local-path model. A path dependency changes where Pub finds the source; it does **not** change the import URIs described below.

Sources: [example/pubspec.yaml](example/pubspec.yaml#L11-L16), [playground/pubspec.yaml](playground/pubspec.yaml#L11-L22)

A minimal application dependency layout looks like this:

```text
my_flutter_app/
├── pubspec.yaml                 # declares zuraffa_ui
├── pubspec.lock                 # generated for an application after resolution
└── lib/
    └── main.dart                # imports one public zuraffa_ui library
```

Sources: [example/pubspec.yaml](example/pubspec.yaml#L1-L16), [main.dart](example/lib/main.dart#L53-L55)

## Understand the Three Import Surfaces

A Dart **library barrel** is an entry-point file that exports a selected vocabulary. Installing `zuraffa_ui` makes three public barrels available, but it does not automatically import any of them into your Dart code. The following diagram is an architectural selection map: the dependency is the same in every case, while the chosen barrel determines which names are exposed.

```mermaid
flowchart LR
    App[Your Flutter application] --> Dep[zuraffa_ui dependency]
    Dep --> Skin[lib/zuraffa_ui.dart]
    Dep --> Engine[lib/zfa.dart]
    Dep --> Nodes[lib/uinode.dart]

    Skin --> SkinNames[ZuraffaApp + certified Zfa components + contract kit]
    Engine --> EngineNames[Full engine vocabulary + generated Zfa aliases]
    Engine --> NodesAgain[UINode surface included]
    Nodes --> NodeNames[Node parser + renderer + action registry]
```

Sources: [zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L19), [zfa.dart](lib/zfa.dart#L1-L17), [uinode.dart](lib/uinode.dart#L1-L18)

| Surface | Public import | Vocabulary exposed | Best starting point when |
|---|---|---|---|
| **Certified skin barrel** | `package:zuraffa_ui/zuraffa_ui.dart` | `ZuraffaApp`, `ZfaButton`, `ZfaInput`, `ZfaCard`, `ZfaSheet`, `ZfaDialog`, `ZfaToaster`, theme aliases, and the contract kit | You are building a new application with the certified skin vocabulary |
| **Full engine barrel** | `package:zuraffa_ui/zfa.dart` | The full engine, generated `Zfa*` aliases, the certified surface, and UINode | You need a component or utility outside the certified subset |
| **UINode barrel** | `package:zuraffa_ui/uinode.dart` | Node types, parser, renderer, action registry, errors, and canonical JSON support | You are working directly with the JSON-to-widget pipeline |

Sources: [zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L19), [zfa.dart](lib/zfa.dart#L46-L46), [uinode.dart](lib/uinode.dart#L1-L18)

### Certified Skin Barrel

The certified barrel is deliberately narrow. It exports only files under `src/identified/`, and the acceptance tests enforce that boundary. This gives a new application a small, predictable vocabulary without exposing the raw engine through the package’s default library.

Sources: [zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L19), [barrel_surface_test.dart](test/identified/barrel_surface_test.dart#L101-L131)

Use this import as the default for a certified application:

```dart
import 'package:zuraffa_ui/zuraffa_ui.dart';
```

The certified components participate in the typed contract protocol, and the barrel includes `ZfaTheme`/`ZfaThemeData` plus `ThemeMode`. The application shell itself is covered in the next page; at installation time, the important fact is that these names resolve from this single import.

Sources: [zuraffa_ui.dart](lib/zuraffa_ui.dart#L11-L19), [zfa_theme.dart](lib/src/identified/theme/zfa_theme.dart#L4-L22)

### Full Engine Barrel

Choose `zfa.dart` when the certified subset is too small. It exports the engine implementation, generated aliases such as `ZfaTooltip`, localization support, themes, utilities, and the certified surface. The engine retains its upstream `Shad*` spelling internally, while the generated brand map supplies `Zfa*` counterparts for consumers.

Sources: [zfa.dart](lib/zfa.dart#L46-L101), [zfa_engine_aliases.dart](lib/src/identified/mapping/zfa_engine_aliases.dart#L1-L16)

```dart
import 'package:zuraffa_ui/zfa.dart';
```

This barrel also exports `uinode.dart` and `zuraffa_ui.dart`. Therefore, a file that needs both certified components and the full engine does not need three separate imports: **`zfa.dart` already includes the other two public surfaces**.

Sources: [zfa.dart](lib/zfa.dart#L194-L199)

The aliases are generated source files included in the package. As a consumer, you do not need to run the alias generator or a build step merely to use `Zfa*` names.

Sources: [zfa_engine_aliases.dart](lib/src/identified/mapping/zfa_engine_aliases.dart#L1-L10)

### UINode Barrel

Choose the focused UINode import when the file’s responsibility is the generative-UI substrate: parsing a node tree, rendering it, resolving actions, or working with canonical JSON. The barrel’s own documentation describes the `JSON → node tree → widget tree` relationship.

Sources: [uinode.dart](lib/uinode.dart#L1-L18)

```dart
import 'package:zuraffa_ui/uinode.dart';
```

The full engine barrel re-exports this same surface, so applications that already import `zfa.dart` can use UINode without adding another import. The focused import is most useful when you want the file’s dependencies to state that it works with the node pipeline rather than the whole component engine.

Sources: [zfa.dart](lib/zfa.dart#L194-L195), [uinode.dart](lib/src/uinode/uinode.dart#L1-L15)

## Apply the Import and Verify Resolution

For a new certified application, start with the narrow barrel:

```dart
import 'package:zuraffa_ui/zuraffa_ui.dart';
```

Then verify the installation from the application root:

```bash
flutter pub get
flutter analyze
```

`flutter pub get` confirms that the dependency graph resolves. `flutter analyze` checks that the selected import exposes the names used by the file. If analysis reports an undefined `Zfa*` name, first check whether that name belongs to the wider engine vocabulary rather than the certified subset.

Sources: [zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L19), [zfa.dart](lib/zfa.dart#L46-L101)

## Handle the `ThemeMode` Name Collision

`ZuraffaApp.themeMode` accepts the `ThemeMode` declared by `material_ui`, not the same-named enum from the Flutter SDK. Both public application barrels export the required type, so a direct `material_ui` dependency is not needed just to name that enum.

Sources: [zfa_theme.dart](lib/src/identified/theme/zfa_theme.dart#L4-L10), [index.md](docs/src/content/docs/index.md#L90-L100)

If a Dart file also imports `package:flutter/material.dart`, hide the SDK’s `ThemeMode` on that import:

```dart
import 'package:flutter/material.dart' hide ThemeMode;
import 'package:zuraffa_ui/zuraffa_ui.dart';
```

This prevents the two distinct declarations from competing for the same name. Passing the SDK enum where the package expects the `material_ui` enum produces an `argument_type_not_assignable` error.

Sources: [index.md](docs/src/content/docs/index.md#L90-L112)

## Troubleshooting Installation and Imports

| Symptom | Most likely cause | Action |
|---|---|---|
| `Couldn't resolve the package 'zuraffa_ui'` | The dependency was not saved, or the command ran outside the application root | Run `flutter pub add zuraffa_ui` from the directory containing the application’s `pubspec.yaml` |
| A certified import cannot find `ZfaTooltip` or another engine component | The file uses the narrow certified barrel | Switch that file to `package:zuraffa_ui/zfa.dart`, or use a component exposed by the certified barrel |
| `ThemeMode` is ambiguous or has the wrong type | Flutter’s SDK enum and `material_ui`’s enum are both visible | Hide `ThemeMode` on the Flutter Material import |
| Dependency resolution rejects the Dart or Flutter version | The local toolchain is below the package constraint | Upgrade to at least Dart 3.11 and Flutter 3.47 before resolving again |
| An old guide adds `shadcn_ui` | The package identity is `zuraffa_ui` | Depend on and import `zuraffa_ui`; the repository’s import-hygiene test rejects application imports of the old package name |

Sources: [pubspec.yaml](pubspec.yaml#L1-L16), [zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L19), [zfa.dart](lib/zfa.dart#L46-L101), [index.md](docs/src/content/docs/index.md#L90-L112), [barrel_surface_test.dart](test/identified/barrel_surface_test.dart#L163-L188)

## Recommended Reading Order

Continue with **[Building Your First App with the Certified App Shell](4-building-your-first-app-with-the-certified-app-shell)** to use the certified import in an actual application. If you want to run the repository’s bundled applications before designing your own screen, continue with **[Trying the Bundled Example and Playground Apps](5-trying-the-bundled-example-and-playground-apps)**.

For a deeper comparison of the barrels and their dependency boundaries, read **[Three Public Libraries: Skin Barrel, Engine Barrel and UINode Surface](14-three-public-libraries-skin-barrel-engine-barrel-and-uinode-surface)**. Return to **[Quick Start](2-quick-start)** whenever you need the short installation sequence.