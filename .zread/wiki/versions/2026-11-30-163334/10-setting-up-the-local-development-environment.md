This page turns a fresh checkout of `zuraffa_ui` into a working development environment: which toolchains the repository actually requires, how its five independent build roots relate, the exact bootstrap order, and how to reproduce the CI gate on your own machine. It is deliberately operational — every command and constraint below is read from a file in the repository, not inferred. The scope stops at "the environment works"; component authoring, theming, the UINode pipeline and the spec-driven workflow each have their own pages in the catalog.

## The Shape of the Workspace

The repository is not a single Flutter project but a **package with four satellite roots**, each carrying its own dependency resolution. The root `pubspec.yaml` declares `zuraffa_ui` as a library package (`project_type: package`) whose `example`, `playground` and `cli` subdirectories resolve independently, and the `docs` directory is a Node/Astro project with no Dart involvement at all. Understanding this topology first prevents the most common bootstrap mistake — running `flutter pub get` once at the root and wondering why the playground will not build.

```mermaid
graph TD
    ROOT["zuraffa_ui (library package)<br/>pubspec.yaml · lib/ · test/"]
    EX["example/<br/>Flutter app · path dep on .."]
    PG["playground/<br/>Flutter web app · path dep on .."]
    CLI["cli/<br/>pure Dart package 'zuraffa'"]
    DOCS["docs/<br/>Astro + Starlight (npm)"]

    ROOT -->|"path: .."| EX
    ROOT -->|"path: .."| PG
    ROOT -->|"dart run build_runner"| GEN["generated output<br/>*.g.dart · strings*.g.dart"]
    GEN --> ROOT
    EX -->|"manual component harness"| DEV["developer"]
    PG -->|"embedded in docs site"| DOCS
    CLI -->|"installs engine components"| CONSUMER["downstream app source"]
```

The two app roots consume the library through a **path dependency** rather than a published version, which is what makes local iteration on the engine visible in both apps without a publish cycle. The `example` app is the manual component harness described in the contribution guide; the `playground` is the web build the documentation site embeds, and it is web-only by design.

Sources: [.metadata](.metadata#L1-L11), [pubspec.yaml](pubspec.yaml#L1-L16), [example/pubspec.yaml](example/pubspec.yaml#L11-L23), [playground/pubspec.yaml](playground/pubspec.yaml#L11-L23), [cli/pubspec.yaml](cli/pubspec.yaml#L1-L12), [CONTRIBUTING.md](CONTRIBUTING.md#L102-L105), [CONTRIBUTING.md](CONTRIBUTING.md#L137-L142)

| Root | Kind | Dart/Flutter | Extra toolchain | Bootstrap command |
| --- | --- | --- | --- | --- |
| `.` | library package | SDK `>=3.11.0 <4.0.0`, Flutter `>=3.47.0` | none | `flutter pub get` |
| `example/` | Flutter app | SDK `>=3.9.0 <4.0.0` | none | `flutter pub get` |
| `playground/` | Flutter web app | SDK `>=3.9.0 <4.0.0` | none | `flutter pub get` |
| `cli/` | pure Dart package | SDK `^3.7.0` | none | `dart pub get` |
| `docs/` | Astro/Starlight site | — | Node.js + npm | `npm install` |

Sources: [pubspec.yaml](pubspec.yaml#L14-L16), [example/pubspec.yaml](example/pubspec.yaml#L8-L9), [playground/pubspec.yaml](playground/pubspec.yaml#L8-L9), [cli/pubspec.yaml](cli/pubspec.yaml#L11-L12), [docs/package.json](docs/package.json#L1-L22)

## Prerequisites

The **Flutter/Dart floor is a hard constraint, not a suggestion**: the root package declares `sdk: ">=3.11.0 <4.0.0"` and `flutter: ">=3.47.0"`, and the committed `.metadata` records the stable channel at revision `78666c8dc57e9f7548ca9f8dd0740fbf0c658dc9`. CI installs `subosito/flutter-action` with `channel: "stable"` and `cache: true`, so the reference environment is *floating stable* — which has consequences for golden tests covered below. Beyond the SDK you need `python3`, because the local CI runner is a Bash wrapper that `exec`s an embedded Python program; without it the gate cannot start at all.

Two optional conveniences exist but are not required: `just` with `dashmon` drives the three run recipes, and `make` drives the playground build/deploy targets. Neither is referenced by CI, so a missing `just` or `dashmon` is a local ergonomics issue only.

Sources: [pubspec.yaml](pubspec.yaml#L14-L16), [.metadata](.metadata#L6-L8), [.github/workflows/flutter-test.yaml](.github/workflows/flutter-test.yaml#L36-L41), [scripts/local_ci.sh](scripts/local_ci.sh#L70-L70), [.justfile](.justfile#L1-L16), [Makefile](Makefile#L1-L11)

## Bootstrap Sequence

The order below mirrors what CI proves on every pull request, extended with the two roots CI does not touch (`example`, `docs`) and the code generation step that CI performs in a separate job. Run it once per clone; re-run only the codegen step after changing anything under `lib/src/theme` or `lib/src/i18n`.

```mermaid
flowchart TD
    A["flutter --version<br/>(assert >= 3.47.0)"] --> B["flutter pub get<br/>(root)"]
    B --> C["cd cli && dart pub get"]
    C --> D["cd playground && flutter pub get"]
    D --> E["cd example && flutter pub get"]
    E --> F["dart run build_runner build<br/>(theme + slang legacy)"]
    F --> G["flutter analyze"]
    G --> H["flutter test --concurrency=2"]
    H --> I["docs: npm install && npm start"]
    F -.->|"only if strings*.g.dart missing"| J["dart run slang"]
```

The CI job encodes the same spine — `flutter clean`, then `flutter pub get` in the root, `cli` and `playground`, then `flutter analyze`, `flutter test --concurrency=2 -r github --fail-fast`, and finally a `flutter pub downgrade` + `flutter analyze --no-fatal-infos --no-fatal-warnings` pass to prove the declared minimum dependencies still compile. **Do not copy the `flutter clean` step into your local routine**: the fleet rule forbids it because the caches it destroys take 20–30 minutes to rebuild, and the local gate deliberately skips that step rather than executing it.

Sources: [.github/workflows/flutter-test.yaml](.github/workflows/flutter-test.yaml#L43-L60), [test/scripts/local_ci_clean_step_test.dart](test/scripts/local_ci_clean_step_test.dart#L5-L12), [CONTRIBUTING.md](CONTRIBUTING.md#L162-L168)

## Code Generation: Two Builders and One Alias Map

Generation in this repository is split across **three mechanisms with different failure modes**, and knowing which one owns which file is the difference between a clean bootstrap and a confusing "Asset already exists" error. `build.yaml` registers `theme_extensions_builder` for `lib/src/theme/**.dart`, disables the default `slang_build_runner` builder, and enables `slang_build_runner:legacy` with a shared options anchor. The reason is explicit in the file: the default builder writes through build_runner's asset writer, which cannot overwrite the committed `strings*.g.dart` files on a fresh checkout.

| Mechanism | Command | Owns | Notes |
| --- | --- | --- | --- |
| `theme_extensions_builder` | `dart run build_runner build` | `lib/src/theme/**` → `*.g.theme.dart` | excluded from analysis |
| `slang_build_runner:legacy` | `dart run build_runner build` | `lib/src/i18n/strings.g.dart` | writes to disk directly |
| `slang` CLI | `dart run slang` | same strings files | needed when build_runner reports them `skipped` |
| alias generator | `dart run scripts/generate_zfa_aliases.dart` | `lib/src/identified/mapping/zfa_engine_aliases.dart` | run after any upstream merge |

The slang configuration is anchored on the disabled builder precisely so the `dart run slang` CLI reads its options from there: `base_locale: en`, input and output directory `lib/src/i18n`, `class_name: ShadLocalizationsData`, `enum_name: ShadLocale`, and `lazy: false` — the last because deferred locales emit a `.part.js` chunk per locale into every web app, and a tab opened before a deploy would then load the next build's chunk. Because the legacy builder writes outside build_runner's knowledge, a deleted `strings*.g.dart` is reported as `skipped` rather than regenerated; `dart run slang` is the recovery path.

Sources: [build.yaml](build.yaml#L1-L42), [CONTRIBUTING.md](CONTRIBUTING.md#L162-L168), [scripts/generate_zfa_aliases.dart](scripts/generate_zfa_aliases.dart#L1-L12), [analysis_options.yaml](analysis_options.yaml#L1-L15)

## Running the Apps

Three run recipes exist, all thin wrappers. The `example` app targets macOS by default (`d := "macos"`) through `dashmon`; the `playground` is pinned to Chrome with the comment "The playground runs on web only"; the docs site is a plain `npm start` in `docs/`. The `Makefile` covers the deploy side: a canvaskit web build with `--no-tree-shake-icons`, a `firebase deploy`, and a `dart pub publish` target.

```bash
# or: just example / just playground / just docs
cd example    && flutter run -d macos
cd playground && flutter run -d chrome
cd docs       && npm install && npm start
```

Sources: [.justfile](.justfile#L1-L16), [Makefile](Makefile#L1-L11), [docs/package.json](docs/package.json#L5-L11), [playground/lib/main.dart](playground/lib/main.dart#L12-L16)

One developer-specific seam is worth knowing when embedding the playground in a local docs server: `kParentOrigin` in the playground's `main.dart` defaults to `https://mariuti.com`, with a commented `http://localhost:4321` alternative marked "For Dev ONLY". Flip it when you need the docs site and the playground to exchange `postMessage` theme updates locally.

Sources: [playground/lib/main.dart](playground/lib/main.dart#L12-L16)

## Verifying Locally: The Gate That Cannot Drift

Because Actions is billing-blocked on the private forks — every run ends in roughly three seconds with zero steps executed — a red check carries no signal, and `scripts/local_ci.sh` exists to give "is CI green?" a real answer. Its design property is that it is **not a second copy of the workflow**: it parses `.github/workflows/*` at run time, selects the workflow whose triggers match the simulated event (default `pull_request`), and executes its jobs and steps in order. Edit the workflow and the local run changes with it.

| Flag | Effect |
| --- | --- |
| *(none)* | run every job of the `pull_request` workflow, in order |
| `--plan` / `--dry-run` | print every step that would run; execute nothing |
| `--list` | list workflows, triggers and jobs in the repo |
| `--job <id>` | run one job by id |
| `--event <name>` | simulate another trigger, e.g. `push` |
| `--workflow <path>` | pick a specific workflow file |
| `--keep-going` | do not stop at the first failure |
| `-v` / `--verbose` | echo each command before running it |
| `--strict` | count local-only failures as CI failures |
| `--allow-outside-clone` | run steps that would clone over an existing sibling checkout |

Sources: [scripts/local_ci.sh](scripts/local_ci.sh#L1-L57), [scripts/local_ci.sh](scripts/local_ci.sh#L2164-L2199), [AGENTS.md](AGENTS.md#L185-L205)

The runner is explicit about what it cannot reproduce, and prints those limits at startup instead of guessing: the host is macOS while CI is `ubuntu-latest` (identical step set, different platform, with `sudo apt-get install` mapped to a local presence probe); steps needing `${{ secrets.* }}`, `${{ inputs.* }}`, `${{ vars.* }}`, `${{ steps.* }}` or `${{ github.event.* }}` are **skipped with the reason printed**, never run against a guessed value; `uses:` actions are not executed, so toolchain setups degrade into a version assertion against the local tool while checkout/cache/artifact are noted as no-ops. Secrets are the one context you can supply for real, via `LOCAL_CI_SECRET_<NAME>=…` or `LOCAL_CI_SECRETS="<NAME>,…"`; names appear in the report, values are masked to `***` exactly as GitHub masks them.

Sources: [scripts/local_ci.sh](scripts/local_ci.sh#L26-L56), [AGENTS.md](AGENTS.md#L207-L246)

## Local Hygiene: What the Gate Protects and What It Skips

Running CI steps on a developer machine is not the same as running them on a throwaway runner, and the script compensates in three specific ways that you should understand before interpreting a result. First, steps that mutate the **gitignored `pubspec.lock`** — the `flutter pub downgrade` min-deps check — would leave the working tree poisoned, because git cannot restore an ignored file; every `pubspec.lock` and `analysis_options.yaml` is therefore snapshotted before the first step and restored at exit. Second, `flutter analyze` auto-upgrades an `analysis_options.yaml` lacking the build/platform excludes, which never fires on a fresh CI checkout but does rewrite local files — the same snapshot covers it. Third, a step failing on paths that exist only locally (gitignored or untracked) is reported as a **LOCAL-ONLY** failure rather than a CI failure; `--strict` counts it anyway.

Sources: [scripts/local_ci.sh](scripts/local_ci.sh#L1885-L1903), [test/scripts/local_ci_lockfile_test.dart](test/scripts/local_ci_lockfile_test.dart#L1-L20), [test/scripts/local_ci_analysis_options_test.dart](test/scripts/local_ci_analysis_options_test.dart#L1-L14), [AGENTS.md](AGENTS.md#L238-L243)

Two repository-level constraints complete the picture. `pubspec.lock` is gitignored for the library (per Dart's guidance that libraries should not commit it) even though a resolved copy exists locally, and `dependency_overrides` pins `platform: ^3.2.0` and `xml: 7.1.0` — the platform floor exists because 3.0.0 references `io.Platform.packageRoot`, removed from the Dart SDK, which would break every test whose import graph reaches `package:platform` after a downgrade. That override is dev-local by design: the solver ignores `dependency_overrides` in hosted packages, so consumers of the published package get no such floor.

Sources: [.gitignore](.gitignore#L24-L30), [pubspec.yaml](pubspec.yaml#L52-L63)

Test concurrency is capped at **2** by fleet rule, and there is no config-file knob for it: `flutter test` ignores `dart_test.yaml` entirely, so the flag must be passed every time. CI carries the same flag.

Sources: [AGENTS.md](AGENTS.md#L249-L269), [.github/workflows/flutter-test.yaml](.github/workflows/flutter-test.yaml#L54-L55)

## Golden Tests Are a Linux Artifact

If you add or alter a golden fixture, **do not regenerate goldens on macOS**. The UINode golden suite gates itself on `Platform.isLinux`, and the update workflow states the reason: macOS pixel-drifts roughly 0.2% on the engine's handle and shadow rendering, so comparisons run only on Linux. The sanctioned path is to dispatch the `Update goldens` workflow with the target branch; it regenerates the UINode suite plus every `test/src/components` suite on Linux and pushes the PNGs back. The workflow also documents why no suite may be excluded: CI's floating stable re-renders goldens on every SDK bump, and an exclusion only guarantees the next bump re-fails on the excluded suite.

Sources: [test/uinode/golden_test.dart](test/uinode/golden_test.dart#L1-L16), [.github/workflows/update-goldens.yaml](.github/workflows/update-goldens.yaml#L1-L56)

## Import Hygiene as a Local Precondition

The first job in the pull-request workflow is a grep gate over `lib/`, and it is cheap enough to run by hand before you commit. It rejects `material.dart` and `cupertino.dart` imports outside an explicit exemption list (`lib/src/app.dart`, `lib/src/identified/app/zuraffa_app.dart`, `lib/tdd`, and `lib/src/identified/components/zfa_dialog.dart`), and rejects any import of the package barrels `zuraffa_ui/zfa.dart` or `zuraffa_ui/zuraffa_ui.dart` from inside `lib/`. Commented matches are filtered out, so documentation examples that show a Material import do not trip it.

Sources: [.github/workflows/check-imports.yaml](.github/workflows/check-imports.yaml#L16-L58), [.github/workflows/flutter-test.yaml](.github/workflows/flutter-test.yaml#L21-L23)

## Troubleshooting

| Symptom | Cause | Resolution |
| --- | --- | --- |
| `Asset already exists` during build_runner | default slang builder cannot overwrite committed strings | `build.yaml` already selects the legacy builder; re-run `dart run build_runner build` |
| build_runner reports strings generation `skipped` | legacy builder writes outside build_runner's knowledge | `dart run slang` |
| Tests fail to load files importing `package:platform` | lockfile resolved `platform` 3.0.0 after a downgrade | restore `pubspec.lock`; the `dependency_overrides` floor prevents recurrence |
| `flutter analyze` dirties `playground/analysis_options.yaml` | analyze auto-upgrade on a file lacking build/platform excludes | the local gate snapshots and restores it; revert manually otherwise |
| Golden suite fails on macOS | goldens are Linux-rendered; ~0.2% drift | dispatch `Update goldens`; never commit macOS goldens |
| `./scripts/local_ci.sh` errors immediately | `python3` missing | install Python 3 — the runner `exec`s an embedded program |
| `--workflow <path>` crashes with `UnboundLocalError` | known defect, issue #37 | omit `--workflow`; the auto-pick selects the right workflow |
| `just example` fails | `dashmon` not installed | run `flutter run -d macos` in `example/` directly |
| Local gate red on paths CI never sees | gitignored/untracked local files | expected; re-run with `--strict` only if you want it counted |

Sources: [build.yaml](build.yaml#L14-L41), [CONTRIBUTING.md](CONTRIBUTING.md#L164-L168), [pubspec.yaml](pubspec.yaml#L52-L63), [test/scripts/local_ci_analysis_options_test.dart](test/scripts/local_ci_analysis_options_test.dart#L5-L14), [.github/workflows/update-goldens.yaml](.github/workflows/update-goldens.yaml#L3-L8), [scripts/local_ci.sh](scripts/local_ci.sh#L70-L70), [test/scripts/local_ci_lockfile_test.dart](test/scripts/local_ci_lockfile_test.dart#L46-L50), [.justfile](.justfile#L1-L5), [AGENTS.md](AGENTS.md#L238-L243)

## Where to Go Next

With the environment working, the catalog continues in two directions. If you want to understand *why* the workspace is split this way and how the fork lineage constrains it, read [Package Architecture and the Fork Lineage Model](11-package-architecture-and-the-fork-lineage-model) and [Three Public Libraries: Skin Barrel, Engine Barrel and UINode Surface](14-three-public-libraries-skin-barrel-engine-barrel-and-uinode-surface). If you want the engineering practices this page only touched operationally, continue with [Local CI Runner and Import Hygiene Gates](26-local-ci-runner-and-import-hygiene-gates), [TDD Lane, Verification and Mutation Testing](25-tdd-lane-verification-and-mutation-testing) and [Spec-Driven Development Workflow and Templates](24-spec-driven-development-workflow-and-templates). To see the environment in use, the fastest loop is [Trying the Bundled Example and Playground Apps](5-trying-the-bundled-example-and-playground-apps) followed by [Building Your First App with the Certified App Shell](4-building-your-first-app-with-the-certified-app-shell).