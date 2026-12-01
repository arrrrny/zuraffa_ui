**Zuraffa UI** (`zuraffa_ui`) is a Flutter component package that gives you a complete, customizable design system plus a certified "skin" vocabulary built on top of it. Under the hood it is a full repackaging of the [`shadcn_ui`](https://github.com/nank1ro/flutter-shadcn-ui) Flutter port (forked at `shadcn_ui` 0.56.3); on top of that engine it adds a thin, contract-aware layer that lets tooling identify components without grepping source. This page is your map of the whole system: what the package contains, how its layers fit together, and where to go next depending on what you want to build.

Sources: [README.md](README.md#L14-L20), [pubspec.yaml](pubspec.yaml#L1-L16)

## What the Package Is, In One Sentence

The package ships three things at once: a **full shadcn/ui-style component engine** (buttons, cards, inputs, dialogs, sheets, tables, and dozens more), a **certified `Zfa*` vocabulary** layered on top of that engine so consuming apps never type an engine name, and a **generative-UI substrate** (the "UINode" layer) that turns JSON from the wire into a live widget tree. Everything is versioned together as one package — the current version is `7.6.0`, and it targets Dart `>=3.11.0` and Flutter `>=3.47.0`.

Sources: [pubspec.yaml](pubspec.yaml#L1-L16), [lib/zfa.dart](lib/zfa.dart#L1-L17), [lib/uinode.dart](lib/uinode.dart#L1-L16)

## The Big Picture: How the Layers Fit Together

The most important idea to internalize as a beginner is that this package is **layered**, not flat. There is an engine at the bottom that preserves upstream naming (`Shad*`), a certified skin layer in the middle that renames and wraps that engine (`Zfa*`), and a data-driven UINode layer that can render certified components from JSON. The diagram below shows how a single import choice determines which layer you are talking to.

```mermaid
graph TD
    subgraph Public["Public import surfaces (pick one)"]
        A["package:zuraffa_ui/zuraffa_ui.dart<br/>certified skin barrel"]
        B["package:zuraffa_ui/zfa.dart<br/>engine barrel + Zfa aliases"]
        C["package:zuraffa_ui/uinode.dart<br/>generative-UI substrate"]
    end

    subgraph Identified["Identified layer (lib/src/identified)"]
        D["ZuraffaApp + ZfaButton/ZfaCard/...<br/>carry ZfaContract (contractId)"]
        E["ZfaTheme / ZfaThemeData<br/>typedef aliases of ShadTheme( Data)"]
        F["Zfa engine aliases<br/>generated Zfa* per Shad* name"]
    end

    subgraph Engine["Engine layer (lib/src, upstream lineage)"]
        G["Shad* components + ShadApp + ShadTheme"]
        H["theme/, i18n/, utils/, raw_components/"]
    end

    subgraph UINode["UINode layer (lib/src/uinode)"]
        I["Parser -> node tree -> Renderer -> widgets<br/>Actions + canonical JSON"]
    end

    A --> D
    A --> E
    B --> F
    B --> G
    B --> C
    F --> G
    D --> G
    C --> I
    I -.renders.-> D
```

Read the diagram top-down: a **skin** imports the certified barrel (`zuraffa_ui.dart`) and only ever sees `Zfa*` names; an app that wants the whole engine imports `zfa.dart`; and the UINode layer sits beside both, able to render certified components from serialized data. The engine layer at the bottom keeps its upstream `Shad*` spelling precisely so that upstream merges stay mechanical.

Sources: [lib/zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L19), [lib/zfa.dart](lib/zfa.dart#L19-L199), [lib/uinode.dart](lib/uinode.dart#L1-L18)

## The Three Import Surfaces

Choosing the right import is the first decision every beginner makes. The table below summarizes what each surface exposes and when to reach for it.

| Import | Exposes | Engine (`Shad*`) names visible? | Use it when |
| --- | --- | --- | --- |
| `package:zuraffa_ui/zuraffa_ui.dart` | `ZuraffaApp`, six certified components, `ZfaTheme`/`ZfaThemeData`, contract kit | No — certified names only | You are building a skin and want the smallest, safest surface |
| `package:zuraffa_ui/zfa.dart` | Everything: engine components, theme, i18n, utils, generated `Zfa*` aliases, plus the certified surface | Yes (and `Zfa*` aliases for all) | You want the full vocabulary under `Zfa*` names |
| `package:zuraffa_ui/uinode.dart` | Parser, node tree, renderer, actions, canonical JSON, typed errors | No | You are rendering UI from JSON (generative UI) |

The certified skin barrel exports exactly the app shell, six components, the contract kit, and the theme aliases — nothing else. The engine barrel re-exports the entire engine and then, at its tail, re-exports the certified surface so a single import reaches both vocabularies.

Sources: [lib/zuraffa_ui.dart](lib/zuraffa_ui.dart#L11-L19), [lib/zfa.dart](lib/zfa.dart#L100-L101), [lib/zfa.dart](lib/zfa.dart#L194-L199)

## The Certified Vocabulary and the Contract Protocol

The distinguishing feature of the skin layer is the **typed contract protocol**. Every identified component mixes in `ZfaContract`, which answers two questions at runtime: `contractId` (a stable id like `zfa.button`) and `contractEnabled` (whether this instance participates in auditing). This replaces the fragile duck-typing that earlier tooling had to use. The app shell (`ZuraffaApp`) mounts this contract infrastructure by default: a route observer that flags unnamed routes, a shared audit bus, and a violation banner you can toggle off.

The certified set is deliberately small — seven ids — and grows only as new specs identify more components:

| Contract id | Certified widget | Role |
| --- | --- | --- |
| `zfa.app` | `ZuraffaApp` | App shell that wires the contract infrastructure |
| `zfa.button` | `ZfaButton` | Buttons (primary, outline, secondary, ghost, link, destructive) |
| `zfa.input` | `ZfaInput` | Text input |
| `zfa.card` | `ZfaCard` | Card container |
| `zfa.sheet` | `ZfaSheet` | Slide-in panel |
| `zfa.dialog` | `ZfaDialog` | Modal dialog |
| `zfa.toaster` | `ZfaToaster` | Toast notifications |

Sources: [lib/src/identified/contract/skin_contract_kit.dart](lib/src/identified/contract/skin_contract_kit.dart#L17-L26), [lib/src/identified/contract/skin_contract_kit.dart](lib/src/identified/contract/skin_contract_kit.dart#L134-L142), [lib/src/identified/components/zfa_button.dart](lib/src/identified/components/zfa_button.dart#L33-L49)

## A Minimal First App

Putting the pieces together, the smallest certified app is just an app shell plus a theme and a home widget. The `ZfaTheme`/`ZfaThemeData` names are type aliases of the engine's `ShadTheme`/`ShadThemeData` — a zero-cost rename, not a copy — so nothing is lost by adopting the certified names.

```dart
import 'package:zuraffa_ui/zuraffa_ui.dart';

ZuraffaApp(
  theme: ZfaThemeData(brightness: Brightness.dark),
  home: const SkinShell(),
)
```

Sources: [README.md](README.md#L29-L36), [lib/src/identified/theme/zfa_theme.dart](lib/src/identified/theme/zfa_theme.dart#L17-L22)

## Repository Layout

The repository is more than the published library — it bundles example apps, a documentation site, a CLI installer, spec-driven development artifacts, and a local CI runner. The tree below shows the top-level areas a beginner will encounter, with the library source called out.

```
zuraffa_ui/
├── lib/                    # the published package
│   ├── zuraffa_ui.dart      # certified skin barrel (skin imports this)
│   ├── zfa.dart             # engine barrel + Zfa aliases
│   ├── uinode.dart          # generative-UI substrate barrel
│   └── src/
│       ├── identified/      # certified layer: app, components, contract, theme
│       ├── components/      # engine components (Shad*)
│       ├── theme/           # color schemes, component themes, text themes
│       ├── uinode/          # parser, nodes, renderer, actions, canonical JSON
│       ├── i18n/            # slang-based localization (100+ locales)
│       └── utils/           # responsive, provider, animation helpers
├── example/                # runnable component gallery app
├── playground/             # a second demo app (Firebase deploy config)
├── cli/                    # zuraffa CLI: install components into your source
├── docs/                   # Astro documentation site
├── specs/                  # spec-driven development artifacts (spec/plan/tasks)
├── scripts/                # local_ci.sh, alias generation, skill generation
└── test/                   # unit, golden, and UINode tests
```

Sources: [lib/zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L19), [lib/zfa.dart](lib/zfa.dart#L46-L96), [example/lib](example/lib), [cli/README.md](cli/README.md#L1-L5)

## Suggested Reading Path

This Overview is your starting point. From here, follow the catalog in this order to build understanding progressively:

1. **[Quick Start](2-quick-start)** — get a running app in the shortest path.
2. **[Installing the Package and Choosing an Import Surface](3-installing-the-package-and-choosing-an-import-surface)** — go deeper on the three barrels introduced above.
3. **[Building Your First App with the Certified App Shell](4-building-your-first-app-with-the-certified-app-shell)** — use `ZuraffaApp` and the contract infrastructure hands-on.
4. **[Trying the Bundled Example and Playground Apps](5-trying-the-bundled-example-and-playground-apps)** — run the gallery apps in this repo.
5. **[Component Catalog: Buttons, Cards, Inputs and Overlays](6-component-catalog-buttons-cards-inputs-and-overlays)** — meet the components you will use most.

When you are ready to understand *why* the package is shaped this way, continue into the Deep Dive section, beginning with **[Package Architecture and the Fork Lineage Model](11-package-architecture-and-the-fork-lineage-model)** and **[The Identified Layer: Certified Components and the Contract Protocol](12-the-identified-layer-certified-components-and-the-contract-protocol)**.