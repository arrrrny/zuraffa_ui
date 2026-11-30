The Zuraffa UI repository ships **two runnable Flutter applications** that let you see every component in action before you write a single line against the library yourself. The `example/` app is a native, multi-platform showcase with live-editable properties, while the `playground/` app is a web-only variant purpose-built to be embedded inside the documentation site. Both consume the library through a local `path` dependency, so they always reflect the exact code in your working tree. This page walks you through running each app, understanding how they are wired, and knowing which one to reach for.

Sources: [pubspec.yaml](example/pubspec.yaml#L11-L23), [pubspec.yaml](playground/pubspec.yaml#L11-L23)

## Two Apps, Two Purposes

Before running anything, it helps to understand why the repository contains two separate demo applications rather than one. They share the same component vocabulary but differ in **rendering target**, **navigation strategy**, and **how they are consumed**. The example app is the canonical, self-contained reference you run locally on a device or desktop; the playground is a stripped-down web build whose individual routes are framed live inside the docs.

```mermaid
flowchart TD
    subgraph Repo["Zuraffa UI Repository"]
        LIB["zuraffa_ui package (path: ..)"]
        EX["example/ app"]
        PG["playground/ app"]
        DOCS["docs/ Astro site"]
    end
    LIB -->|path dependency| EX
    LIB -->|path dependency| PG
    EX -->|flutter run native| DEV["macOS / iOS / Android / Desktop"]
    PG -->|flutter build web| WEB["Static web bundle"]
    WEB -->|firebase deploy| HOST["Hosted playground URL"]
    HOST -->|iframe + postMessage| DOCS
```

The following table summarizes the structural differences that determine which app you should launch for a given goal.

| Dimension | `example/` | `playground/` |
|---|---|---|
| Target platform | Native (defaults to macOS via `dashmon`) | Web only (`chrome`) |
| Navigation | `Navigator` + `routes` map in `ShadApp` | `go_router` via `ShadApp.router` |
| Property controls | Live editable panel (`MyEnumProperty`, `MyBoolProperty`) | Selected via URL query parameters |
| Theming | Fixed Zinc light/dark with custom text style | 12 selectable color schemes from URL/message |
| Docs integration | None (standalone) | Embedded as `iframe` in docs |
| Entry dependency | `zuraffa_ui` via `path: ..` | `zuraffa_ui` via `path: ..` |

Sources: [main.dart](example/lib/main.dart#L62-L113), [router.dart](playground/lib/router.dart#L53-L62), [main.dart](playground/lib/main.dart#L17-L27)

## Prerequisites

Both apps declare the same Dart SDK constraint, so a single toolchain covers everything on this page. You need the Flutter SDK (which bundles Dart) at version 3.9.0 or higher, and you run commands from the repository root unless a step says otherwise. The example app additionally pulls a handful of helper packages (`flutter_solidart`, `get`, `boxy`, `disco`, `material_ui`, `google_fonts`) that are resolved automatically by `flutter pub get`.

Sources: [pubspec.yaml](example/pubspec.yaml#L8-L23), [pubspec.yaml](playground/pubspec.yaml#L8-L22)

## Running the Example App

The example app is the fastest way to explore the full component surface with interactive controls. The repository provides a convenience recipe in the `.justfile` that launches it on macOS through `dashmon`, but you can equivalently use the standard Flutter CLI. The decision flow below shows the two equivalent paths.

```mermaid
flowchart TD
    A["cd into repository root"] --> B{"Launch method"}
    B -->|just recipe| C["just example"]
    B -->|plain Flutter| D["cd example"]
    D --> E["flutter pub get"]
    E --> F["flutter run -d macos"]
    C --> G["Example app window opens"]
    F --> G
    G --> H["Search + tap any component"]
    H --> I["Toggle theme / RTL from app bar"]
```

Run it with the recipe:

```bash
just example
```

Or with the plain Flutter CLI:

```bash
cd example
flutter pub get
flutter run -d macos   # or -d chrome, -d ios, -d android
```

Sources: [.justfile](.justfile#L1-L5), [main.dart](example/lib/main.dart#L57-L60)

### What You See When It Launches

The entry point disables Solidart's devtools banner and starts a `ShadApp` configured with a `routes` map that pairs each URL path (like `/button` or `/dialog`) with a dedicated page widget. The `home` is a `MainPage` that renders a searchable list: type in the search field and the list filters to matching component routes, then tapping a tile pushes that component's page via `Navigator.pushNamed`.

Sources: [main.dart](example/lib/main.dart#L62-L113), [main.dart](example/lib/main.dart#L238-L278)

Each component page is built on a shared `BaseScaffold` that, when given editable properties, splits the body into a resizable two-panel layout: the live component preview on the left and the property controls on the right. The app bar (`MyAppBar`) carries two ghost buttons that flip the active **theme mode** (light/dark) and the **text direction** (LTR/RTL) using Solidart signals, so you can watch components react to those changes instantly.

Sources: [base_scaffold.dart](example/lib/common/base_scaffold.dart#L59-L88), [app_bar.dart](example/lib/common/app_bar.dart#L25-L74)

The interactive property controls are small reusable widgets. `MyEnumProperty` renders a `ShadSelect` populated from an enum's values, and `MyBoolProperty` renders a boolean toggle; a page like `ButtonPage` wires these to local state so changing the "Size" dropdown or the "Enabled" switch rebuilds the preview live.

Sources: [enum_property.dart](example/lib/common/properties/enum_property.dart#L19-L44), [button.dart](example/lib/pages/button.dart#L23-L48)

### Example Project Layout

```
example/
├── lib/
│   ├── main.dart              # ShadApp + routes map + searchable MainPage
│   ├── common/
│   │   ├── app_bar.dart       # theme + RTL toggle buttons
│   │   ├── base_scaffold.dart # resizable preview/property split
│   │   ├── component_view.dart
│   │   └── properties/        # bool / enum / string property controls
│   └── pages/                 # ~50 per-component demo pages
├── assets/                    # flutter.svg, zuraffa-banner.png
└── pubspec.yaml               # zuraffa_ui via path: ..
```

Sources: [main.dart](example/lib/main.dart#L1-L60), [pubspec.yaml](example/pubspec.yaml#L30-L33)

## Running the Playground App

The playground is a **web-only** app. Its `main()` calls `usePathUrlStrategy()` so routes map to clean browser paths, reads the initial theme from URL query parameters, and registers a `window` message listener so the parent docs page can drive it. Because it targets the web, the `.justfile` recipe launches it in Chrome.

```mermaid
flowchart TD
    A["just playground"] --> B["dashmon -d chrome"]
    B --> C["flutter run -d chrome (web)"]
    C --> D["Playground opens in browser"]
    D --> E["Read themeMode / themeColor from URL"]
    E --> F["Render ShadApp.router with go_router"]
    F --> G["Each route reads ?style= to pick variant"]
```

Run it with:

```bash
just playground
```

Or manually:

```bash
cd playground
flutter pub get
flutter run -d chrome
```

Sources: [.justfile](.justfile#L8-L11), [main.dart](playground/lib/main.dart#L17-L27)

### How the Playground Is Wired

Where the example uses a `routes` map and `Navigator`, the playground uses `go_router`. Every `GoRoute` reads a `style` query parameter (falling back to a sensible default) and uses `Enum.values.byName` to select the concrete variant, so a URL like `/button?style=outline` renders the outline button in isolation. Boolean flags such as `hideNavigation` on the calendar route are parsed through a `getBoolFromArg` helper that treats the mere presence of the parameter as `true`.

Sources: [router.dart](playground/lib/router.dart#L41-L62), [router.dart](playground/lib/router.dart#L202-L230)

Theming is data-driven. `main()` seeds two signals (`themeSignal`, `themeColorSignal`) from `themeMode` and `themeColor` query parameters, and `getShadColorScheme` maps a color name (blue, gray, green, zinc, and others) to the matching `ShadColorScheme` for light or dark brightness. The root widget rebuilds through a `SignalBuilder` around `ShadApp.router`.

Sources: [main.dart](playground/lib/main.dart#L10-L43), [main.dart](playground/lib/main.dart#L110-L189)

### Playground Project Layout

```
playground/
├── lib/
│   ├── main.dart    # web bootstrap, URL theme, postMessage listener
│   ├── router.dart  # go_router routes reading ?style= params
│   └── pages/       # ~37 per-component isolated pages
├── firebase.json    # static hosting of build/web with SPA rewrite
└── pubspec.yaml     # zuraffa_ui via path: .. + go_router + web
```

Sources: [main.dart](playground/lib/main.dart#L1-L27), [firebase.json](playground/firebase.json#L1-L16)

## Example vs. Playground: Choosing and Comparing

The two apps render the same components but package them very differently. Use the example app when you want to **feel** a component with live property controls on a real device; use the playground when you want **reproducible, linkable** single-variant views (ideal for sharing or embedding). The comparison below contrasts the same `ButtonPage` in each app to make the difference concrete.

| Aspect | Example `ButtonPage` | Playground `ButtonPage` |
|---|---|---|
| Class type | `StatefulWidget` with local `size`/`enabled` state | `StatelessWidget` driven by a `style` enum |
| Variant selection | All variants shown at once, live controls | One variant per route via `?style=` |
| Controls | `MyEnumProperty` + `MyBoolProperty` panel | None (selected by URL) |
| Layout | Resizable preview + properties split | Centered single component |

Sources: [button.dart](example/lib/pages/button.dart#L14-L48), [button.dart](playground/lib/pages/button.dart#L16-L82)

## How the Playground Connects to the Docs Site

If you have the docs site running, the playground doubles as the live preview engine behind each component's "Preview" tab. The `Preview.astro` component embeds the hosted playground in an `<iframe>`, appends the current `themeMode`/`themeColor` as query parameters, and keeps the framed app in sync by posting `theme-change` messages whenever the docs theme changes. On the receiving side, the playground's message listener verifies `event.origin` against `kParentOrigin` before applying any theme or navigation update — a security gate you should preserve if you adapt this pattern.

```mermaid
sequenceDiagram
    participant Docs as Docs page (Astro)
    participant Iframe as iframe (Preview.astro)
    participant PG as Playground (Flutter web)
    Docs->>Iframe: DOMContentLoaded
    Iframe->>PG: load URL + theme query params
    Docs->>Iframe: theme attribute changes
    Iframe->>PG: postMessage(theme-change)
    PG->>PG: verify origin == kParentOrigin
    PG->>PG: update themeSignal / navigate
```

Sources: [Preview.astro](docs/src/components/Preview.astro#L16-L20), [Preview.astro](docs/src/components/Preview.astro#L54-L93), [main.dart](playground/lib/main.dart#L13-L15), [main.dart](playground/lib/main.dart#L45-L82)

## Building and Deploying the Playground

Because the playground is meant to be hosted, the repository's `Makefile` provides the production build and deploy targets. The build uses the CanvasKit renderer and disables icon tree-shaking, then Firebase Hosting serves the static `build/web` bundle with a single-page-app rewrite so every route resolves to `index.html`.

| Task | Command | Effect |
|---|---|---|
| Build web bundle | `make compile` | `flutter build web` with CanvasKit |
| Deploy | `make deploy` | `firebase deploy` to hosting |
| Build + deploy | `make compile_and_deploy` | Both steps in sequence |

Sources: [Makefile](Makefile#L1-L7), [firebase.json](playground/firebase.json#L1-L16)

## Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| `just` recipe fails | `just` / `dashmon` not installed | Use plain `flutter run -d macos` / `-d chrome` instead |
| Playground shows blank theme | Missing/incorrect query params | Append `?themeMode=light&themeColor=zinc` to the URL |
| Embedded preview ignores docs theme | Origin mismatch | Keep `kParentOrigin` aligned with the docs origin |
| Web build serves 404 on refresh | Missing SPA rewrite | Ensure `firebase.json` rewrite to `/index.html` is present |
| Dependency resolution errors | Stale packages | Run `flutter pub get` in the app directory |

Sources: [.justfile](.justfile#L1-L11), [main.dart](playground/lib/main.dart#L29-L43), [main.dart](playground/lib/main.dart#L45-L50), [firebase.json](playground/firebase.json#L9-L14)

## Where to Go Next

Now that you have both apps running and understand how they are constructed, continue building your mental model of the library. Read [Component Catalog: Buttons, Cards, Inputs and Overlays](6-component-catalog-buttons-cards-inputs-and-overlays) to map what you saw in the demos to the actual APIs, then explore [Overlay and Portal Primitives: Dialogs, Sheets, Popovers and Toasts](8-overlay-and-portal-primitives-dialogs-sheets-popovers-and-toasts) for the interactive overlays. If you want to understand the shell that both apps render inside, see [Building Your First App with the Certified App Shell](4-building-your-first-app-with-the-certified-app-shell). To reproduce this setup on your own machine from scratch, pair this page with [Setting Up the Local Development Environment](10-setting-up-the-local-development-environment).