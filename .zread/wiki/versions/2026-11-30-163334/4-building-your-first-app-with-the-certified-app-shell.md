This page walks a first-time skin developer from an empty `main.dart` to a running application built on `ZuraffaApp`, the certified app shell of the zuraffa_ui skin lane. The scope is deliberately narrow: how the shell is constructed, what it wires up for you by default, how theming flows through it, and how the contract-auditing machinery behaves out of the box. Component-level detail, the UINode substrate, and the fork-lineage internals live on their own pages and are only referenced here.

## What the Certified App Shell Is

`ZuraffaApp` is a thin, certified wrapper over the engine's `ShadApp`. Its job is to make correct application wiring the *default* rather than something every skin must assemble by hand. When you mount it, five pieces of infrastructure come online in one place: the engine `ShadApp` itself, a route-contract observer appended to your navigator observers, a shared audit bus that drives both the observer and the on-screen chrome, a violation banner overlaid on the navigator, and a `ScaffoldMessenger` placed above the navigator so Material feedback APIs resolve for every widget beneath the shell. Theme, toaster, and sonner are provided through the wrapped engine app. The class carries the `ZfaContract` mixin with a stable `contractId` of `zfa.app`, so even the shell answers the question "which contract element are you?"

Sources: [zuraffa_app.dart](lib/src/identified/app/zuraffa_app.dart#L6-L31), [skin_contract_kit.dart](lib/src/identified/contract/skin_contract_kit.dart#L17-L26)

The following diagram shows the composition order the shell establishes, from the outermost scroll and hero scaffolding down to your `home` widget. Each layer is introduced so that the certified infrastructure sits *above* your content and can observe or decorate it without your code participating.

```mermaid
flowchart TD
    A["ZuraffaApp (ZfaContract, id: zfa.app)"] --> B["ShadApp / ShadApp.router"]
    B --> C["ScrollConfiguration + HeroControllerScope"]
    C --> D["ShadAnimatedTheme (ZfaThemeData)"]
    D --> E["WidgetsApp (navigator or router)"]
    E --> F["ScaffoldMessenger (above navigator)"]
    F --> G["ZfaViolationChrome (listens to ZfaAuditBus)"]
    G --> H["Your builder / home widget"]
    B -. "navigator path only" .-> O["ZuraffaRouteObserver appended to navigatorObservers"]
    O -. "reports into" .-> BUS["ZfaAuditBus"]
    BUS -. "drives" .-> G
```

Sources: [zuraffa_app.dart](lib/src/identified/app/zuraffa_app.dart#L208-L270), [app.dart](lib/src/app.dart#L469-L488)

## Choosing Your Constructor

The shell offers two constructors that mirror the engine's own split. The default constructor takes a `home`, a `routes` map, and navigator-oriented inputs; the `.router` constructor takes router inputs and forwards them unchanged to `ShadApp.router`. The critical rule enforced by an assert is that `.router` requires at least one of `routerConfig` or `routerDelegate` — a provider, parser, or back-button dispatcher alone is rejected, because the engine only takes its router path when a delegate or config is present, and a partial configuration would otherwise crash on the shell's nulled `home`.

| Constructor | Use when | Required inputs | Navigator observers |
|---|---|---|---|
| `ZuraffaApp(...)` | You use named routes or a single `home` | none (home optional) | Shell appends `ZuraffaRouteObserver` automatically |
| `ZuraffaApp.router(...)` | You use `RouterConfig`/`RouterDelegate` (e.g. GoRouter) | `routerConfig` **or** `routerDelegate` | You add the observer to your delegate's own navigator |

Sources: [zuraffa_app.dart](lib/src/identified/app/zuraffa_app.dart#L32-L119), [zuraffa_app_test.dart](test/identified/zuraffa_app_test.dart#L253-L305)

## Step 1 — Import the Certified Barrel

A skin imports exactly one file: the package barrel `package:zuraffa_ui/zuraffa_ui.dart`. This barrel exports *only* the identified `Zfa*` vocabulary — the app shell, the certified components, the theme aliases, and the contract kit. Raw `Shad*` engine names are internal and are never reachable through this barrel; they live behind the separate engine library. The acceptance test enforces this by asserting every export path starts with `src/identified/` and that the certified vocabulary compiles from the barrel alone.

```dart
import 'package:flutter/widgets.dart';
import 'package:zuraffa_ui/zuraffa_ui.dart';
```

Sources: [zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L19), [barrel_surface_test.dart](test/identified/barrel_surface_test.dart#L101-L160)

## Step 2 — Mount the Shell

With the barrel imported, the smallest complete app is a `ZuraffaApp` with a `home`. The shell supplies the theme, the toaster, the sonner, the scaffold messenger, and the contract observer without any further wiring on your part.

```dart
void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ZuraffaApp(
      title: 'My First Skin',
      theme: ZfaThemeData(brightness: Brightness.light),
      darkTheme: ZfaThemeData(brightness: Brightness.dark),
      themeMode: ThemeMode.system,
      home: const HomePage(),
    );
  }
}
```

Sources: [zuraffa_app.dart](lib/src/identified/app/zuraffa_app.dart#L25-L58), [zfa_theme.dart](lib/src/identified/theme/zfa_theme.dart#L12-L23)

## Step 3 — Understand Theme Flow

Theming is a zero-cost rename, not a parallel type system. `ZfaTheme` **is** the engine `ShadTheme`, and `ZfaThemeData` **is** `ShadThemeData` — both are `typedef` aliases, so constructors, statics, and `of(context)` lookups all behave identically while your source never spells an engine name. `ZuraffaApp.theme`, `darkTheme`, and `themeMode` are forwarded straight to the wrapped engine app, which selects between light and dark based on `themeMode` and the platform brightness, then derives a Material `ThemeData` from the active `ZfaThemeData` so that any Material widgets you mix in stay visually coherent. `ThemeMode` itself is re-exported from the theme alias file, so a migrating app needs no direct dependency on the underlying material fork to name it.

| Alias | Resolves to | What you write |
|---|---|---|
| `ZfaTheme` | engine `ShadTheme` | `ZfaTheme.of(context)` |
| `ZfaThemeData` | engine `ShadThemeData` | `ZfaThemeData(brightness: ...)` |
| `ThemeMode` | re-exported enum | `ThemeMode.system` |

Sources: [zfa_theme.dart](lib/src/identified/theme/zfa_theme.dart#L1-L23), [app.dart](lib/src/app.dart#L490-L576)

## Step 4 — Compose Certified Components

Inside the shell you build with certified components, each of which carries the typed contract protocol. A `ZfaButton` reports `contractId == 'zfa.button'` and `contractEnabled == true`, and it simply composes the engine button under the hood — the certification is additive, never a reimplementation. The certified set is intentionally small; the table below lists the contract ids the shell and its kit recognize. Components beyond this list are engine-only until a later spec identifies them.

| Certified component | contractId | Notes |
|---|---|---|
| `ZuraffaApp` | `zfa.app` | the shell itself |
| `ZfaButton` | `zfa.button` | primary/outline/secondary/destructive/ghost/link variants |
| `ZfaInput` | `zfa.input` | text input |
| `ZfaCard` | `zfa.card` | title/description/child/footer |
| `ZfaSheet` | `zfa.sheet` | slide-in panel |
| `ZfaDialog` | `zfa.dialog` | modal dialog |
| `ZfaToaster` | `zfa.toaster` | usually mounted by the shell already |

Sources: [skin_contract_kit.dart](lib/src/identified/contract/skin_contract_kit.dart#L130-L142), [zfa_button.dart](lib/src/identified/components/zfa_button.dart#L195-L217), [zfa_card.dart](lib/src/identified/components/zfa_card.dart#L6-L30)

```dart
ZfaCard(
  title: const Text('Session'),
  description: const Text('Signed in as skin operator'),
  child: ZfaButton(
    onPressed: () => ZfaToaster.of(context).show(
      const ZfaToast(title: Text('Saved')),
    ),
    child: const Text('Continue'),
  ),
)
```

Sources: [zfa_card.dart](lib/src/identified/components/zfa_card.dart#L10-L30), [zfa_toaster.dart](lib/src/identified/components/zfa_toaster.dart#L32-L50)

## Step 5 — Read the Contract Signals

The shell's most distinctive behavior is contract auditing, and it is on by default. When any route is pushed without a contract identity — meaning its `RouteSettings.name` is null or empty — the `ZuraffaRouteObserver` records a `route.unidentified` violation into the shared `ZfaAuditBus`, and the `ZfaViolationChrome` overlays a red banner at the top of your app. Pushing a *named* route is contract-clean and shows nothing. You can hide the banner with `showViolationChrome: false` while the observer keeps recording, and you can supply your own `auditBus` to inspect or clear violations from tests and tooling.

```mermaid
flowchart LR
    P["Navigator.push(route)"] --> Q{"route.settings.name empty?"}
    Q -- "yes" --> R["ZuraffaRouteObserver.didPush"]
    R --> S["ZfaAuditBus.report(route.unidentified)"]
    S --> T["ZfaViolationChrome rebuilds"]
    T --> U["Red banner overlaid on app"]
    Q -- "no" --> V["No violation recorded"]
```

Sources: [skin_contract_kit.dart](lib/src/identified/contract/skin_contract_kit.dart#L79-L112), [zuraffa_app.dart](lib/src/identified/app/zuraffa_app.dart#L273-L318), [zuraffa_app_test.dart](test/identified/zuraffa_app_test.dart#L13-L141)

The behavior is verified end to end: an anonymous push surfaces the chrome, a named push stays clean, a manual `bus.report(...)` becomes visible and then disappears on `bus.clear()`, and disabling the chrome hides only the banner while the bus still records. The same guarantees hold on the router path, where a `ScaffoldMessenger` above the router lets `showSnackBar` succeed from inside any route.

Sources: [zuraffa_app_test.dart](test/identified/zuraffa_app_test.dart#L143-L234), [zuraffa_app_test.dart](test/identified/zuraffa_app_test.dart#L307-L330)

## Putting It All Together

The complete first app is small because the shell absorbs the wiring. The narrative arc is: import the certified barrel, mount `ZuraffaApp` with a theme and a `home`, fill that home with certified components, and let the contract signals tell you when a route lacks identity. Nothing downstream ever imports a raw engine name, and no manual observer or banner wiring is required.

```dart
import 'package:flutter/widgets.dart';
import 'package:zuraffa_ui/zuraffa_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => ZuraffaApp(
        title: 'My First Skin',
        theme: ZfaThemeData(brightness: Brightness.light),
        home: const HomePage(),
      );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: ZfaButton(
            child: const Text('Go'),
            onPressed: () => Navigator.of(context).pushNamed('/detail'),
          ),
        ),
      );
}
```

Sources: [zuraffa_app.dart](lib/src/identified/app/zuraffa_app.dart#L25-L58), [zuraffa_ui.dart](lib/zuraffa_ui.dart#L11-L19)

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `ZuraffaApp.router requires a router delegate` (AssertionError) | `.router` constructed without `routerConfig` or `routerDelegate` | Pass a `routerConfig` or `routerDelegate`; a dispatcher/provider alone is insufficient |
| Red "Zfa contract violation" banner appears | A route was pushed with no `RouteSettings.name` | Give the route a name, or set `showViolationChrome: false` to hide the banner while keeping the audit |
| `showSnackBar` / messenger errors under the router | Messenger not mounted | Use `ZuraffaApp.router`, which mounts a `ScaffoldMessenger` above the router for you |
| A `Shad*` name is unresolved | You imported the certified barrel only | Raw engine names are internal; import the engine library, or use the `Zfa*` certified equivalent |

Sources: [zuraffa_app.dart](lib/src/identified/app/zuraffa_app.dart#L60-L119), [skin_contract_kit.dart](lib/src/identified/contract/skin_contract_kit.dart#L101-L111), [zuraffa_app_test.dart](test/identified/zuraffa_app_test.dart#L170-L207)

## Where to Go Next

Having mounted the certified shell, continue with [Installing the Package and Choosing an Import Surface](3-installing-the-package-and-choosing-an-import-surface) to confirm your dependency and import choice, then explore the building blocks in [Component Catalog: Buttons, Cards, Inputs and Overlays](6-component-catalog-buttons-cards-inputs-and-overlays). To see the shell and components running in the bundled apps, read [Trying the Bundled Example and Playground Apps](5-trying-the-bundled-example-and-playground-apps). For the reasoning behind the certified layer and its contract protocol, go deeper with [The Identified Layer: Certified Components and the Contract Protocol](12-the-identified-layer-certified-components-and-the-contract-protocol) and [Three Public Libraries: Skin Barrel, Engine Barrel and UINode Surface](14-three-public-libraries-skin-barrel-engine-barrel-and-uinode-surface).