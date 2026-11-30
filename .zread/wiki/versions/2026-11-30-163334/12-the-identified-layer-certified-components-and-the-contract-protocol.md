The identified layer is the fork's answer to a deceptively simple question: **how does a runtime auditor, an xray deck, or a slice manifest ask any widget in a live tree "which contract element are you?"** — without grepping source or resorting to duck-typed `try`/`on NoSuchMethodError` probes. It is a thin, isolated vocabulary of `Zfa*` wrappers that sit between the raw `Shad*` engine and the skin author, each carrying a typed contract identity. This page dissects that layer: the `ZfaContract` protocol, the certified component set, the audit bus and route observer, the app shell that wires it all together, and the compile-time gates that keep the surface honest. It deliberately stops short of the alias code-generation mechanics (covered in [The Zfa Brand Map and Alias Code Generation](13-the-zfa-brand-map-and-alias-code-generation)) and the barrel topology (covered in [Three Public Libraries: Skin Barrel, Engine Barrel and UINode Surface](14-three-public-libraries-skin-barrel-engine-barrel-and-uinode-surface)).

## First Principles: Why an Identified Layer Exists at All

The engine keeps the upstream `Shad*` spelling so that upstream merges stay mechanical; every public engine declaration receives a generated `Zfa*` alias, but an alias is a zero-cost rename — it carries no identity a runtime can query. The identified layer is the complementary construct: a small set of hand-written wrappers that do carry identity, isolated in `lib/src/identified/` precisely because upstream never touches that directory. The specification is explicit that the engine (`lib/src/` minus `lib/src/identified/`) is synced mechanically while the identified layer is additive-only, so upstream sync cannot drift into the certified vocabulary. This separation is the structural precondition for everything else on this page: certification is a property of a directory boundary, not of a naming convention.
Sources: [spec.md](specs/1099-zfa-components-zuraffaapp/spec.md#L58-L64)

The following diagram shows the layering. The skin author imports only the certified barrel; certified components compose engine widgets; the contract kit is the shared substrate both the app shell and the chrome read from.

```mermaid
graph TD
    Skin["Skin author<br/>(imports zuraffa_ui.dart only)"]
    subgraph Identified["lib/src/identified/ — certified layer"]
        App["ZuraffaApp<br/>contractId: zfa.app"]
        Comp["ZfaButton / ZfaInput / ZfaCard<br/>ZfaSheet / ZfaDialog / ZfaToaster"]
        Theme["ZfaTheme / ZfaThemeData<br/>(typedef aliases)"]
        Kit["SkinContractKit<br/>ZfaAuditBus + ZuraffaRouteObserver"]
        Contract["ZfaContract mixin<br/>contractId + contractEnabled"]
    end
    subgraph Engine["lib/src/ — raw Shad* engine"]
        ShadApp["ShadApp"]
        ShadComp["ShadButton / ShadInput / ..."]
    end
    Skin --> App
    Skin --> Comp
    Skin --> Theme
    App --> ShadApp
    Comp --> ShadComp
    App -.mounts.-> Kit
    Comp -.with.-> Contract
    App -.with.-> Contract
    Kit --> Contract
```

## The Contract Protocol: `ZfaContract`

The protocol is a mixin, not a base class, so any widget — certified or user-authored — can adopt it. It declares exactly two members: a stable `contractId` (e.g. `zfa.button`) and a `contractEnabled` flag that defaults to `true` but can be constructed to `false` to exempt a specific instance (a purely decorative button, say) from auditing. The docstring is candid about the lineage: this is the typed replacement for the 006-login-skin pilot's duck-typed `.onPressed` probe. An identified component answers `button.contractId` directly instead of the auditor catching a `NoSuchMethodError`.
Sources: [skin_contract_kit.dart](lib/src/identified/contract/skin_contract_kit.dart#L3-L26)

The protocol's value is that it converts an implicit, source-level convention into a **runtime-queryable fact**. A tool walking the element tree reads `contractId` off any node that opts in, and the `contractEnabled` gate lets a subtree be carved out of the audit without changing its structure. The test suite pins both halves of this contract — a probe widget proves arbitrary adoption, and every certified component test asserts its id and its default-on / constructible-off behavior.
Sources: [skin_contract_kit_test.dart](test/identified/skin_contract_kit_test.dart#L133-L153)

## The Certified Vocabulary

Certification is a deliberately small, closed set. `SkinContractKit.certifiedIds` enumerates exactly seven ids — `zfa.app`, `zfa.button`, `zfa.input`, `zfa.card`, `zfa.sheet`, `zfa.dialog`, `zfa.toaster` — and the docstring states the boundary plainly: components beyond this list are engine-only, reachable through `package:zuraffa_ui/zfa.dart`, until a later spec identifies them. This is the identified layer's contract with the rest of the system — a component is certified if and only if it appears here, and the barrel surface test enforces that the count and membership stay aligned.

| Certified id | Wrapper | Wraps (engine) | Presentation |
|---|---|---|---|
| `zfa.app` | `ZuraffaApp` | `ShadApp` | App shell; mounts contract infra |
| `zfa.button` | `ZfaButton` | `ShadButton.raw` | Inline; six variant constructors |
| `zfa.input` | `ZfaInput` | `ShadInput` | Inline text field |
| `zfa.card` | `ZfaCard` | `ShadCard` | Inline surface |
| `zfa.sheet` | `ZfaSheet` | `ShadSheet` | Imperative via `ZfaSheet.show` |
| `zfa.dialog` | `ZfaDialog` | `ShadDialog` | Imperative via `ZfaDialog.show` |
| `zfa.toaster` | `ZfaToaster` | `ShadToaster` | Overlay host |

Sources: [skin_contract_kit.dart](lib/src/identified/contract/skin_contract_kit.dart#L130-L142), [zuraffa_ui.dart](lib/zuraffa_ui.dart#L11-L19)

Each wrapper follows one uniform shape: it is a `StatelessWidget` that mixes in `ZfaContract`, exposes `contractEnabled` as a defaulted constructor parameter, forwards every prop to the engine widget in `build`, and returns the engine widget as its subtree. `ZfaButton` is the fullest expression of the pattern — it mirrors `ShadButton.raw` with a named constructor per variant (`primary`, `destructive`, `outline`, `secondary`, `ghost`, `link`) and re-exports the engine enums under certified names so a barrel-only skin never spells an engine identifier.
Sources: [zfa_button.dart](lib/src/identified/components/zfa_button.dart#L33-L68), [zfa_button.dart](lib/src/identified/components/zfa_button.dart#L195-L217)

Two wrappers add a wrinkle worth noting for advanced readers. `ZfaDialog` and `ZfaSheet` expose an imperative `show<T>` static that wraps `showShadDialog` / `showShadSheet` and accepts a `routeSettings` — the deliberate seam through which a consumer names the pushed route so the route observer sees a contract-clean identity. `ZfaDialog` additionally places a chrome-neutral Flutter `Dialog` around `ShadDialog` (transparent, zero elevation, zero insets) so that Flutter's canonical `byType(Dialog)` finder scope resolves the certified dialog; the comment records that `ShadDialog` paints the entire surface, so the wrapper contributes no visual chrome and only exists to satisfy the canonical scope.
Sources: [zfa_dialog.dart](lib/src/identified/components/zfa_dialog.dart#L52-L100), [zfa_sheet.dart](lib/src/identified/components/zfa_sheet.dart#L48-L70)

## The Audit Bus and the Route Observer

Certification would be inert without a sink for violations. `ZfaContractViolation` is the record type — a stable `code`, a human-readable `message`, and a timestamp — and `ZfaAuditBus` is a `ChangeNotifier` that accumulates violations in an unmodifiable, oldest-first list and notifies listeners on `report` and `clear`. The bus is the single shared channel: the route observer reports into it, the violation chrome listens to it, and skins may report their own violations through it. The test suite pins the invariants that make the bus trustworthy — history is unmodifiable (`throwsUnsupportedError` on mutation), `report` and `clear` each notify exactly once.
Sources: [skin_contract_kit.dart](lib/src/identified/contract/skin_contract_kit.dart#L28-L72), [skin_contract_kit_test.dart](test/identified/skin_contract_kit_test.dart#L10-L45)

`ZuraffaRouteObserver` is the concrete auditor. It overrides `didPush` and `didReplace`, and on each new route it checks `route.settings.name`: a route pushed without a name (or with an empty one) is reported as a `route.unidentified` violation; a named push is contract-clean. The observer tolerates a null bus (a silent observer that never crashes), which the tests exercise directly. `SkinContractKit` is the facade that ties the two together — it owns a fresh bus (or reuses a supplied one) and lazily builds an observer wired to that same bus, so `kit.observer.bus` is identical to `kit.bus`.
Sources: [skin_contract_kit.dart](lib/src/identified/contract/skin_contract_kit.dart#L74-L128), [skin_contract_kit_test.dart](test/identified/skin_contract_kit_test.dart#L47-L83), [skin_contract_kit_test.dart](test/identified/skin_contract_kit_test.dart#L120-L130)

The kit also carries the pilot's `zfa:` key convention as a static parser. `contractIdOf` accepts a `ValueKey<String>` whose value starts with `zfa:`, strips an optional `#fragment` suffix (per-instance disambiguation, not part of the id), and normalizes a bare element name to its fully-qualified id — `zfa:button` and `zfa:button#login` both resolve to `zfa.button`, while a fully-qualified `zfa:zfa.button` passes through unchanged and any non-`zfa:` key returns null.
Sources: [skin_contract_kit.dart](lib/src/identified/contract/skin_contract_kit.dart#L144-L168), [skin_contract_kit_test.dart](test/identified/skin_contract_kit_test.dart#L101-L118)

## The App Shell as Default Wiring

`ZuraffaApp` is where the contract infrastructure stops being opt-in. It wraps `ShadApp` and, by default, mounts the entire kit in one place: the route observer appended to the user's `navigatorObservers`, the shared audit bus, the violation chrome overlaid through `builder`, and a `ScaffoldMessenger` above the navigator so Material feedback APIs resolve for every descendant (the wrapped `ShadApp` mounts none of its own). The docstring frames this as the promotion of the 006-login-skin pilot's hand-assembled `main_skin.dart` wiring into a default. `ZuraffaApp` itself carries `contractId => 'zfa.app'`.
Sources: [zuraffa_app.dart](lib/src/identified/app/zuraffa_app.dart#L6-L31), [zuraffa_app.dart](lib/src/identified/app/zuraffa_app.dart#L192-L199)

The shell has two construction paths that share one `build`. The state resolves a lazily-created bus (`widget.auditBus ?? (_createdBus ??= ZfaAuditBus())`), then branches on whether any router input is present. The navigator path forwards to `ShadApp` with `navigatorObservers: [...widget.navigatorObservers, _observer]`; the router path forwards to `ShadApp.router` and — because `RouterConfig` carries no navigator observers (an SDK constraint) — cannot attach the observer itself, so it drops the observer from the wiring and documents that the consumer must add `kit.observer` to their delegate's own navigator. Both paths wrap the content identically: the user's `builder` runs first, then `ScaffoldMessenger` wraps `ZfaViolationChrome`.

```mermaid
graph LR
    User["user builder(context, child)"] --> SM["ScaffoldMessenger"]
    SM --> Chrome["ZfaViolationChrome(bus, enabled)"]
    Chrome --> Inner["inner child / SizedBox.shrink"]
    Chrome -.ListenableBuilder on bus.-> Banner["_ZfaViolationBanner<br/>(only when violations + enabled)"]
```

Sources: [zuraffa_app.dart](lib/src/identified/app/zuraffa_app.dart#L202-L270)

`ZuraffaApp.router` carries a constructor assert requiring `routerDelegate` or `routerConfig` to be non-null, with a message explaining that a provider/parser-only configuration would fall into the engine's navigator path and crash on the shell's nulled `home`/`navigatorObservers`. This is a concrete example of the identified layer encoding an engine constraint as a fail-fast contract at the certified boundary rather than letting it surface as a runtime crash deeper in the tree.
Sources: [zuraffa_app.dart](lib/src/identified/app/zuraffa_app.dart#L60-L119)

## The Violation Chrome

`ZfaViolationChrome` is a `StatelessWidget` that listens to the bus through a `ListenableBuilder`. When `enabled` is false or the violation list is empty it returns the child untouched; otherwise it overlays a top-anchored `_ZfaViolationBanner` in a `Stack` above the child. The banner is a red `ColoredBox` (`0xCCB3261E`) showing the violation count and the most recent message, and it defensively wraps itself in a LTR `Directionality` when none is available — a necessary guard because the chrome may sit above any user-introduced `Directionality`. The `showViolationChrome` flag on the shell controls only the banner's visibility; the observer keeps recording into the bus regardless.
Sources: [zuraffa_app.dart](lib/src/identified/app/zuraffa_app.dart#L273-L361)

## Certification Enforced at Compile Time and by Static Gates

The identified layer does not trust convention to hold its surface; it enforces it. The barrel surface test asserts that `lib/zuraffa_ui.dart` exports only `src/identified/*` paths, that it does not re-export the raw engine, and — most importantly — it compiles a `List<Type>` of all sixteen certified names from the barrel, so a missing export fails the test file at compile time rather than at runtime. It then reads `contractId` off a `ZfaButton()` instance to prove the protocol is typed on the certified names.
Sources: [barrel_surface_test.dart](test/identified/barrel_surface_test.dart#L101-L161)

A second gate keeps raw engine names out of type positions. The test scans every exported file (excluding the single `zfa_theme.dart` alias seam) for `Shad[A-Z]...` identifiers and flags any that appear in a *type* position — distinguishing a legitimate call site (`ShadButton(`, `showShadSheet<`, `ShadTheme.of`) from a leak (`final ShadThemeData theme;`) by inspecting the token that follows the match. A companion assertion pins that `ZuraffaApp` types its `theme` and `darkTheme` fields as `ZfaThemeData`, closing the loop between the alias seam and the certified surface.
Sources: [barrel_surface_test.dart](test/identified/barrel_surface_test.dart#L191-L247)

## Component Certification Tests

The identification suite proves each wrapper's two-part contract: it answers the typed protocol and it renders the engine widget beneath it. For `ZfaButton` the tests assert the id and default-on/constructible-off flag, that taps reach `onPressed`, that `find.byType(ShadButton)` resolves beneath `find.byType(ZfaButton)`, that every variant constructor renders its engine variant, that `.raw` mirrors `ShadButton.raw`, and that an unset `size` stays theme-resolved while an explicit size forwards through. The `ZfaInput` group covers controller/`onChanged` forwarding, `padding`/`leading`, and `maxLines`/`minLines`. The file's header states the intent sharply: on the shadcn_ui substrate this file does not compile — `Couldn't find declaration for 'ZfaButton'` is exactly the red the pilot's duck-typed probes were working around.
Sources: [zfa_components_test.dart](test/identified/zfa_components_test.dart#L1-L15), [zfa_components_test.dart](test/identified/zfa_components_test.dart#L31-L140)

## Where to Go Next

The identified layer is one of three seams that together define the package's public shape. To understand how the `Zfa*` engine aliases that the certified wrappers compose are generated in the first place, continue to [The Zfa Brand Map and Alias Code Generation](13-the-zfa-brand-map-and-alias-code-generation). To see how the certified barrel, the engine barrel, and the UINode surface relate as three distinct import surfaces, read [Three Public Libraries: Skin Barrel, Engine Barrel and UINode Surface](14-three-public-libraries-skin-barrel-engine-barrel-and-uinode-surface). For the broader fork-lineage rationale that motivates isolating this layer from upstream, return to [Package Architecture and the Fork Lineage Model](11-package-architecture-and-the-fork-lineage-model).