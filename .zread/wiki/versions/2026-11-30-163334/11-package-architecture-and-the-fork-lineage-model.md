This page explains the structural contract of `zuraffa_ui`: what the package contains, how its layers depend on one another, and how the fork preserves an upstream lineage without surrendering its own certified surface. The scope is architectural rather than operational; detailed component contracts, alias generation, UINode parsing, and merge procedures are covered on their own pages.

## The Architectural Thesis: The Fork Is the Substrate

The foundational decision is that **Zuraffa UI is a repackaged fork, not a wrapper around a published `shadcn_ui` dependency**. The package description explicitly calls it a “repackaged end to end” version of the `shadcn_ui` Flutter port, and the dependency graph contains no `shadcn_ui` package. The upstream code is therefore present inside this repository and evolves through merges, rather than being resolved from pub.dev at build time.
Sources: [pubspec.yaml](pubspec.yaml#L1-L39), [README.md](README.md#L14-L20)

The implementation plan states the same principle directly: **“The fork IS the substrate.”** Its strategy is to keep the engine files upstream-shaped, apart from the package-URI rewrite, and to add a separate identified layer on top. That layer is described as new territory that upstream does not touch. This is the architectural inversion that makes the rest of the model coherent: the fork owns the engine tree, so it can merge upstream history while still defining a distinct public vocabulary.
Sources: [plan.md](specs/1099-zfa-components-zuraffaapp/plan.md#L7-L33)

The practical consequence is a **two-track codebase**. One track is the engine: components, themes, utilities, app shell, and raw primitives under `lib/src`, retaining upstream `Shad*` names. The other track is fork-owned: the certified `Zfa*` vocabulary, the contract infrastructure, the generated brand map, and the UINode substrate. The engine track is optimized for merge continuity; the fork track is optimized for a stable consumer experience.
Sources: [zfa.dart](lib/zfa.dart#L1-L17), [zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L20), [AGENTS.md](AGENTS.md#L154-L172)

## Repository Topology and Package Boundaries

The repository is a **package root with several non-published satellites**. The root is the public Flutter package. The CLI is a separate private package with its own version timeline. The example and playground applications consume the root through path dependencies and are marked `publish_to: none`. The documentation site is an Astro project and is excluded from the pub archive.
Sources: [pubspec.yaml](pubspec.yaml#L1-L16), [cli/pubspec.yaml](cli/pubspec.yaml#L1-L20), [example/pubspec.yaml](example/pubspec.yaml#L1-L15), [playground/pubspec.yaml](playground/pubspec.yaml#L1-L19), [.pubignore](.pubignore#L1-L22)

```text
zuraffa_ui/
├── pubspec.yaml                  # public package identity and dependencies
├── lib/
│   ├── zuraffa_ui.dart           # certified-only skin barrel
│   ├── zfa.dart                  # engine barrel + full Zfa vocabulary
│   ├── uinode.dart               # generative-UI substrate barrel
│   └── src/
│       ├── app.dart              # upstream-shaped ShadApp
│       ├── components/           # upstream-shaped Shad* components
│       ├── theme/                # upstream-shaped themes and utilities
│       ├── raw_components/       # low-level engine primitives
│       ├── identified/           # fork-owned certified layer
│       └── uinode/               # fork-owned node/renderer substrate
├── cli/                          # private zuraffa package, own timeline
├── example/                      # path-dependency sample app
├── playground/                   # path-dependency docs playground
├── docs/                         # Astro documentation site
└── .github/FORK_OWNED_FILES      # machine-readable fork survival contract
```
Sources: [zfa.dart](lib/zfa.dart#L46-L105), [zuraffa_ui.dart](lib/zuraffa_ui.dart#L11-L19), [uinode.dart](lib/uinode.dart#L18-L18), [.pubignore](.pubignore#L1-L22), [FORK_OWNED_FILES](.github/FORK_OWNED_FILES#L1-L31)

| Area | Package identity | Publication status | Architectural role |
|---|---|---|---|
| Repository root | `zuraffa_ui` | Public pub.dev package | Engine, certified surface, and UINode |
| `cli/` | `zuraffa` | Private, version `0.0.0` | Separate installer timeline |
| `example/` | `example` | `publish_to: none` | Manual component harness |
| `playground/` | `playground` | `publish_to: none` | Documentation component host |
| `docs/` | `docs` | npm/Astro project | Documentation site, excluded from pub archive |

Sources: [pubspec.yaml](pubspec.yaml#L1-L12), [cli/pubspec.yaml](cli/pubspec.yaml#L1-L20), [example/pubspec.yaml](example/pubspec.yaml#L4-L15), [playground/pubspec.yaml](playground/pubspec.yaml#L4-L19), [.pubignore](.pubignore#L1-L9)

## Layer and Dependency Model

The package has **three public libraries over one internal source tree**. The certified barrel exports only `src/identified`; the engine barrel exports the upstream-shaped engine plus the generated aliases and re-exports the certified and UINode surfaces; the UINode barrel exposes the serializable tree, parser, renderer, and action registry. This gives consumers a narrow certified entry point, a complete vocabulary entry point, and a generative-UI entry point without creating three separate packages.
Sources: [zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L20), [zfa.dart](lib/zfa.dart#L46-L199), [uinode.dart](lib/uinode.dart#L1-L19)

The following diagram assumes those three libraries exist. Solid arrows represent compile-time export or implementation dependencies; the dashed arrow represents the repository-level upstream merge.

```mermaid
flowchart TB
    U["Upstream engine history<br/>nank1ro/flutter-shadcn-ui"]

    subgraph Root["zuraffa_ui package"]
        E["Engine layer<br/>ShadApp, Shad* components,<br/>themes, utils, raw primitives"]
        I["Identified layer<br/>ZuraffaApp, certified Zfa* components,<br/>contract kit, generated aliases"]
        N["UINode layer<br/>nodes, parser, canonical JSON,<br/>renderer, action registry"]

        B1["zuraffa_ui.dart<br/>certified-only barrel"]
        B2["zfa.dart<br/>full-vocabulary barrel"]
        B3["uinode.dart<br/>generative-UI barrel"]
    end

    C["Consumer applications and skins"]

    U -. "daily upstream merge" .-> E
    E --> I
    E --> N
    I --> B1
    E --> B2
    I --> B2
    N --> B2
    N --> B3
    B1 --> C
    B2 --> C
    B3 --> C
```

The dependency direction is visible in the implementation. `ZuraffaApp` imports the engine’s `src/app.dart` and wraps `ShadApp`; `ZfaButton` imports the engine button and composes it; `ZfaTheme` and `ZfaThemeData` are type aliases of the engine theme types. The identified layer therefore depends on the engine, never the reverse.
Sources: [zuraffa_app.dart](lib/src/identified/app/zuraffa_app.dart#L1-L31), [zfa_button.dart](lib/src/identified/components/zfa_button.dart#L1-L33), [zfa_theme.dart](lib/src/identified/theme/zfa_theme.dart#L12-L22)

The UINode renderer follows the same direction. Its mappers import granular engine component files and the engine theme, then map node kinds to raw `Shad*` widgets. UINode is thus a **second consumer of the engine**, not a replacement for it and not a dependency of the certified wrappers.
Sources: [node_mappers.dart](lib/src/uinode/render/node_mappers.dart#L1-L26), [node_mappers.dart](lib/src/uinode/render/node_mappers.dart#L28-L80)

Import hygiene is part of the architecture, not merely a lint preference. The CI gate prohibits `lib/` code from importing the `zfa.dart` or `zuraffa_ui.dart` package barrels, forcing internal engine-to-engine dependencies to remain granular. It also restricts Material and Cupertino imports to the app-level shells and the one documented dialog exception. This keeps the public barrels from becoming internal shortcuts and preserves the upstream-shaped engine boundary.
Sources: [check-imports.yaml](.github/workflows/check-imports.yaml#L20-L58), [check-imports.yaml](.github/workflows/check-imports.yaml#L63-L86)

## Public Surfaces as Architectural Seams

The three libraries are best understood as **three different consumer contracts over the same source tree**. The certified barrel is a narrow waist: it exposes only identified names and deliberately hides raw engine names. The engine barrel is the full-vocabulary facade: it carries upstream exports, generated `Zfa*` aliases, the UINode layer, and the certified surface. The UINode barrel is the wire-facing substrate.
Sources: [zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L20), [zfa.dart](lib/zfa.dart#L1-L17), [uinode.dart](lib/uinode.dart#L1-L19)

| Library | What it exports | Intended use | Architectural meaning |
|---|---|---|---|
| `package:zuraffa_ui/zuraffa_ui.dart` | Identified app, six certified components, contract kit, theme aliases | Skin applications that want only certified vocabulary | Narrow certified contract |
| `package:zuraffa_ui/zfa.dart` | Engine exports, generated aliases, UINode, certified surface | Applications that want the complete Zfa vocabulary | Full brand facade over the engine |
| `package:zuraffa_ui/uinode.dart` | Node model, parser, canonical JSON, renderer, actions | Generative-UI hosts and cross-repo consumers | Serializable UI substrate |

Sources: [zuraffa_ui.dart](lib/zuraffa_ui.dart#L11-L19), [zfa.dart](lib/zfa.dart#L46-L199), [uinode.dart](lib/uinode.dart#L1-L19)

The barrel test enforces the first row mechanically: every export in `lib/zuraffa_ui.dart` must start with `src/identified/`, and the barrel must not re-export the engine app, components, theme, or `zfa.dart`. This is an architectural assertion expressed as a test, not just documentation. A future contribution that leaks a raw `Shad*` name into the certified barrel fails the acceptance suite.
Sources: [barrel_surface_test.dart](test/identified/barrel_surface_test.dart#L101-L131)

The engine barrel’s name is historically important. Version `0.3.0` records the breaking move from `lib/shad.dart` to `lib/zfa.dart`, while preserving the engine’s internal `Shad*` spelling. The file is therefore not “the raw engine only”; it is the **full-vocabulary barrel** that also re-exports the certified and UINode surfaces. The narrower certified library remains the skin-safe entry point.
Sources: [CHANGELOG.md](CHANGELOG.md#L121-L129), [zfa.dart](lib/zfa.dart#L194-L203)

## Fork Lineage and Version Semantics

The fork has **two version timelines**, and conflating them is the most common source of confusion. The package timeline belongs to `zuraffa_ui`; the engine timeline belongs to upstream `shadcn_ui`. The changelog records both. Release `0.1.0` names base fork SHA `afc95690e53629324ddbf094ca78021f56848bd4` and upstream `shadcn_ui` `0.56.3`, then resets the package to its own `0.1.0` semver line. A later upstream sync can therefore appear as a fork release without adopting upstream’s version number.
Sources: [CHANGELOG.md](CHANGELOG.md#L179-L199), [pubspec.yaml](pubspec.yaml#L1-L7)

| Fork release | Recorded upstream lineage | Architectural significance |
|---|---|---|
| `0.1.0` | Base fork `afc9569`, upstream `0.56.3` | End-to-end repackage; package semver starts independently |
| `0.3.0` | Upstream `b7c4ad0`, `shadcn_ui` `0.57.0` | Raw engine barrel becomes `lib/zfa.dart`; alias map introduced |
| `0.4.0` | Base fork `a6e7688`, upstream `0.57.0` plus fixes | UINode substrate added; wire contract becomes cross-repo |
| `7.6.0` | Adopted `shadcn_ui` `0.60.0` breaking changes | Fork absorbs an upstream breaking type change under its own version |

Sources: [CHANGELOG.md](CHANGELOG.md#L179-L199), [CHANGELOG.md](CHANGELOG.md#L121-L154), [CHANGELOG.md](CHANGELOG.md#L64-L94), [CHANGELOG.md](CHANGELOG.md#L7-L13)

The `7.x` line is also a **fleet release line**. The changelog repeatedly describes mono-version alignment across the Zuraffa family, and the publish notes state that every package in the fleet shares one version number. The package version should therefore be read as the release identity of this fork and its consuming fleet, not as a statement that upstream is at version `7.6.0`.
Sources: [CHANGELOG.md](CHANGELOG.md#L31-L63), [PUBLISH.md](PUBLISH.md#L80-L83)

Tag naming is another lineage artifact. The fork inherited a large `v0.*` tag namespace from upstream, so `PUBLISH.md` mandates unprefixed tags such as `0.1.0` for the fork’s own line. The same document records that the inherited tag pattern and unconfigured pub.dev automation make the checked-in publish workflow non-functional; releases are performed manually from a clean `master` checkout. This is a release-process exception, not a change to the package’s architectural boundaries.
Sources: [PUBLISH.md](PUBLISH.md#L35-L40), [PUBLISH.md](PUBLISH.md#L44-L59), [publish.yaml](.github/workflows/publish.yaml#L1-L19)

## How Upstream Sync Preserves the Architecture

The fork’s lineage model is enforced by a **merge pipeline with explicit preservation gates**. The scheduled job fetches `upstream/main`, performs a `--no-ff` merge, and aborts on any conflict. A conflict is never auto-resolved in favour of upstream because conflicts can contain fork-owned code. The job opens an issue and fails, leaving manual resolution to a dedicated branch and pull request.
Sources: [sync-upstream.yml](.github/workflows/sync-upstream.yml#L1-L17), [sync-upstream.yml](.github/workflows/sync-upstream.yml#L75-L121)

```mermaid
flowchart LR
    A["Fetch upstream/main"] --> B["git merge --no-ff"]
    B --> C{"Conflicts?"}
    C -- "Yes" --> D["Abort merge<br/>open issue<br/>fail job"]
    C -- "No" --> E["Verify FORK_OWNED_FILES<br/>paths and markers"]
    E --> F{"All fork-owned<br/>invariants present?"}
    F -- "No" --> G["Open sync issue<br/>fail job"]
    F -- "Yes" --> H["Regenerate Zfa aliases<br/>and CLI hashes"]
    H --> I["Push master"]
```

After a clean merge, the job checks every entry in `.github/FORK_OWNED_FILES`. Each entry is a path plus a survival marker; a missing file or missing marker fails the sync. The manifest covers package identity, both public barrels, the identified app and components, the contract kit, the theme alias seam, the alias generator, the coverage tests, and the import gate. It is therefore a **machine-readable definition of the fork’s architectural surface**.
Sources: [FORK_OWNED_FILES](.github/FORK_OWNED_FILES#L1-L31), [sync-upstream.yml](.github/workflows/sync-upstream.yml#L202-L242)

The final gate is derived-artifact freshness. A clean merge regenerates the Zfa brand map and CLI hashes, commits them if they changed, and only then pushes. The alias coverage test independently walks the engine export graph and fails on missing, stale, or malformed aliases. This closes the loop between upstream additions and the fork’s consumer vocabulary: upstream may add an engine name, but the fork’s full-vocabulary surface must be regenerated to cover it.
Sources: [sync-upstream.yml](.github/workflows/sync-upstream.yml#L289-L313), [zfa_alias_coverage_test.dart](test/identified/zfa_alias_coverage_test.dart#L69-L116), [generate_zfa_aliases.dart](scripts/generate_zfa_aliases.dart#L1-L12)

The workflow-file guard is a smaller but important part of the same model. Because a job token cannot push `.github/workflows/**`, the sync restores the fork’s workflow copies when `SYNC_PAT` is absent; everything else from upstream still lands. This prevents an otherwise clean merge from failing on inherited CI edits while keeping the fork’s automation under fork control.
Sources: [sync-upstream.yml](.github/workflows/sync-upstream.yml#L18-L29), [sync-upstream.yml](.github/workflows/sync-upstream.yml#L192-L200), [AGENTS.md](AGENTS.md#L173-L183)

## Architectural Invariants and the Publication Boundary

The model can be reduced to a small set of enforceable invariants. They explain why the repository looks the way it does and why certain changes are architectural rather than cosmetic.

| Invariant | Mechanism | Architectural effect |
|---|---|---|
| Certified barrel stays narrow | Exports restricted to `src/identified`; acceptance test rejects engine exports | Skin consumers never depend on raw engine names |
| Engine keeps upstream spelling | `Shad*` names remain in engine files; aliases are generated | Upstream merges remain mechanical |
| Fork surface survives merges | Path-and-marker manifest checked after every clean merge | Fork identity cannot be silently dropped |
| Derived vocabulary stays current | Alias generator plus coverage test | Upstream additions propagate into the Zfa surface |
| Internal dependencies stay granular | Import gate bans package-barrel imports inside `lib/` | Public barrels do not become internal coupling points |
| Published archive stays clean | `.pubignore` excludes satellites and local TDD scaffolding | Consumers receive the package, not the development workspace |

Sources: [zuraffa_ui.dart](lib/zuraffa_ui.dart#L1-L20), [barrel_surface_test.dart](test/identified/barrel_surface_test.dart#L101-L131), [FORK_OWNED_FILES](.github/FORK_OWNED_FILES#L16-L31), [zfa_alias_coverage_test.dart](test/identified/zfa_alias_coverage_test.dart#L69-L116), [check-imports.yaml](.github/workflows/check-imports.yaml#L55-L58), [.pubignore](.pubignore#L1-L22)

The publication boundary follows directly from the topology. The public archive contains the root package’s `lib`, fonts, and metadata; it excludes `docs`, `playground`, `cli`, platform build directories, golden-test debris, and the local TDD lane. The TDD exclusion is especially important: its acceptance subjects import `flutter_test`, so publishing them would place test-runner code under `lib/` and force consumers to resolve a dev dependency. The package therefore ships the architectural layers, not the verification scaffolding used to protect them.
Sources: [.pubignore](.pubignore#L1-L22), [PUBLISH.md](PUBLISH.md#L60-L66)

The resulting design is neither a thin wrapper nor a hard fork with no upstream relationship. It is a **maintained fork with a certified consumer contract**: upstream supplies the engine lineage, the identified layer supplies the stable Zfa vocabulary, UINode supplies the serializable UI substrate, and the sync gates ensure that the first track can move without erasing the other two.

## Reading Progression

Continue with [The Identified Layer: Certified Components and the Contract Protocol](12-the-identified-layer-certified-components-and-the-contract-protocol) to see how the certified wrappers and runtime contract kit realize the narrow barrel described here. Then read [The Zfa Brand Map and Alias Code Generation](13-the-zfa-brand-map-and-alias-code-generation) for the generator and coverage rules that keep the full-vocabulary surface aligned with the engine. [Three Public Libraries: Skin Barrel, Engine Barrel and UINode Surface](14-three-public-libraries-skin-barrel-engine-barrel-and-uinode-surface) expands the three-library seam into consumer-facing detail.

For the operational side of the lineage model, continue with [Upstream Sync Policy and Fork-Owned File Protection](27-upstream-sync-policy-and-fork-owned-file-protection). If you are choosing an import surface before writing application code, return to [Installing the Package and Choosing an Import Surface](3-installing-the-package-and-choosing-an-import-surface).