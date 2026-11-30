In a continuous integration pipeline, a passing check is only valuable if it actually executes and remains synchronized with the repository's quality rules. Because GitHub Actions is billing-blocked on private forks—terminating workflow runs in roughly three seconds with zero executed steps—a red check on GitHub provides no actionable signal. This page documents the two complementary mechanisms that restore deterministic pre-merge verification: **`scripts/local_ci.sh`**, a zero-drift local workflow runner that parses `.github/workflows/*` at runtime, and **`.github/workflows/check-imports.yaml`**, the architectural import hygiene gate that enforces the package's layered boundary rules. Together, they protect the working tree from transient dependency mutations, prevent destructive cache wipes on shared developer hosts, and guarantee that no internal module bypasses the package's architectural boundaries.

Sources: [local_ci.sh](scripts/local_ci.sh#L1-L69), [AGENTS.md](AGENTS.md#L185-L205), [check-imports.yaml](.github/workflows/check-imports.yaml#L1-L32)

## Architectural Overview and Execution Flow
The local CI runner is designed around a single architectural principle: **the GitHub Actions workflow definition is the single source of truth**. Instead of maintaining a parallel set of shell commands that inevitably drifts from `.github/workflows/`, `scripts/local_ci.sh` acts as a thin Bash launcher that delegates to an embedded Python 3 interpreter. At runtime, the Python engine parses the repository's workflow YAML files, selects the workflow matching the simulated event (defaulting to `pull_request`), snapshots protected files in the working tree, executes jobs and steps in dependency order with local host adapters, and restores the working tree upon exit.

The diagram below illustrates the end-to-end control flow from local invocation or pull request trigger through workflow selection, step execution guards, and post-run tree restoration.

```mermaid
flowchart TD
    Dev([Developer / PR Event]) --> Launcher["scripts/local_ci.sh (Bash + Embedded Python 3)"]
    Launcher --> RootResolve["Resolve ROOT (LOCAL_CI_ROOT / git rev-parse)"]
    RootResolve --> PickWF["Select Workflow (.github/workflows/*)"]
    PickWorkflow --> Snapshot["Snapshot Protected Files (pubspec.lock, analysis_options.yaml)"]
    Snapshot --> CollectCtx["Build Context (github, runner, secrets, absent prefixes)"]

    CollectCtx --> JobCheckImports["Job: check-imports (Reusable Workflow Call -> SKIPPED locally)"]
    CollectCtx --> JobBuildRunner["Job: build-runner (Reusable Workflow Call -> SKIPPED locally)"]
    CollectCtx --> JobBuild["Job: build (Flutter test)"]

    JobBuild --> StepClean["Step: Clean (flutter clean -> FORBIDDEN/SKIPPED locally)"]
    StepClean --> StepInstall["Step: Install and analyze (flutter pub get, flutter analyze)"]
    StepInstall --> StepTest["Step: Test (flutter test --concurrency=2)"]
    StepTest --> StepDowngrade["Step: Downgrade dependencies (flutter pub downgrade, analyze)"]

    JobCheckImports -. "Runs standalone or in CI before build" .-> HygieneGate["Import Hygiene Gate (check-imports.yaml)"]
    HygieneGate --> CheckMat["Ban material.dart outside EXCLUDED_FILES"]
    HygieneGate --> CheckCup["Ban cupertino.dart outside EXCLUDED_FILES"]
    HygieneGate --> CheckBarrel["Ban package barrels (zfa.dart / zuraffa_ui.dart) in lib/"]

    StepDowngrade --> RestoreExit["atexit Hook: Restore Protected Files & Summary Report"]
```

When `./scripts/local_ci.sh` runs in this repository, it parses `.github/workflows/flutter-test.yaml`, which declares three jobs: `check-imports` (a reusable workflow call to `check-imports.yaml`), `build-runner` (a reusable workflow call to `build-runner.yml`), and `build` (named `Flutter test`, which depends on both via `needs:`). Because reusable workflow calls (`job.get("uses")`) cannot be expanded into local shell steps directly, the local runner prints a `SKIP` notice for those job definitions and proceeds to execute the `build` job's steps in order. Meanwhile, in remote CI or when testing the import gate directly, `check-imports.yaml` runs as a required prerequisite job; if it fails, the dependent `Flutter test` job is marked as **skipped** in the GitHub UI.

Sources: [local_ci.sh](scripts/local_ci.sh#L70-L108), [local_ci.sh](scripts/local_ci.sh#L1065-L1099), [flutter-test.yaml](.github/workflows/flutter-test.yaml#L14-L35), [check-imports.yaml](.github/workflows/check-imports.yaml#L6-L16)

## Command-Line Interface and Workflow Selection
The runner exposes a focused set of command-line flags that let developers inspect the execution plan, target specific jobs or trigger events, and control failure handling. Under the hood, root discovery prioritizes `LOCAL_CI_ROOT` (used by the test suite to sandbox executions), then falls back to `git rev-parse --show-toplevel`, and finally to the script's parent directory.

| Flag / Environment Variable | Purpose | Mechanism & Implementation Detail |
| :--- | :--- | :--- |
| *(none)* | Run the default gate | Selects workflow for `pull_request` and runs all jobs in `needs` topological order. |
| `--plan` / `--dry-run` | Print steps without executing | Skips file snapshots and prints expanded `run:` commands without spawning subprocesses. |
| `--list` | List repository workflows | Displays all `.yml`/`.yaml` files in `.github/workflows`, their triggers, and job IDs. |
| `--job <id>` | Run a single job by ID | Filters `doc["jobs"]` to the specified job identifier (e.g., `--job build`). |
| `--event <event>` | Simulate a specific trigger | Matches workflows whose `on:` block contains `<event>` (e.g., `--event push`). |
| `--keep-going` | Continue after step failure | Prevents immediate `sys.exit(1)` on an unsoftened step failure so subsequent jobs/steps run. |
| `-v` / `--verbose` | Echo executed commands | Prints the expanded shell command (`$ <body_expanded>`) and working directory before execution. |
| `--strict` | Treat local-only failures as CI failures | Disables `ci_absent_hits` filtering so failures in untracked/gitignored paths fail the gate. |
| `--allow-outside-clone` | Permit cloning over sibling checkouts | Overrides the guard that skips `git clone` steps targeting existing sibling directories outside `ROOT`. |
| `LOCAL_CI_ROOT` | Override repository root | Forces the runner's `ROOT` path instead of auto-detecting via `git rev-parse`. |
| `LOCAL_CI_SECRET_<NAME>` | Supply a secret value directly | Resolves `${{ secrets.<NAME> }}` and masks the value as `***` in all output logs. |
| `LOCAL_CI_SECRETS` | Read secrets from ambient env | Comma/space-separated list of environment variable names to resolve as GitHub secrets. |

Sources: [local_ci.sh](scripts/local_ci.sh#L14-L24), [local_ci.sh](scripts/local_ci.sh#L60-L69), [local_ci.sh](scripts/local_ci.sh#L388-L412), [local_ci.sh](scripts/local_ci.sh#L2164-L2198)

### Workflow Selection Heuristics
When multiple workflow files exist in `.github/workflows/`, `pick_workflow(files, event)` applies a deterministic filtering hierarchy to select the primary quality gate. First, it parses the `on:` trigger key of every workflow and retains those that trigger on the target event (default `pull_request`). Second, it filters out automation workflows whose filenames match `NON_GATE_NAME` (such as `claude`, `codex`, `copilot`, `coderabbit`, `review`, `label`, `release`, `publish`, `deploy`, `stale`, `sync`, `dependabot`, `docs`). Third, among the remaining candidates, it prioritizes workflows whose filenames match `PREFERRED_NAME` (such as `ci`, `test`, `check`, `build`, `lint`, `analyze`, `gate`, `pipeline`, `flutter`, `dart`). For this repository on `pull_request`, it selects `.github/workflows/flutter-test.yaml`. If no workflow triggers on the requested event, it falls back to the first workflow with any trigger and prints an explanatory note.

Sources: [local_ci.sh](scripts/local_ci.sh#L2104-L2148), [local_ci.sh](scripts/local_ci.sh#L2229-L2260)

## CI Fidelity, Host Adaptations and Safety Guards
A local runner is only trustworthy if it explicitly distinguishes between **repository failures** and **host environment differences**. `scripts/local_ci.sh` achieves this by never guessing values for unavailable GitHub contexts and by intercepting commands that are either Linux-specific, destructive to shared hosts, or dependent on external action runners. Every skipped or adapted step prints a clear explanation and is tallied in the final summary report under `skipped`, `advisory`, `checked/pinned`, `targets`, or `local_only`.

| Category | CI Behavior (`ubuntu-latest`) | Local Runner Behavior (`local_ci.sh`) | Design & Issue Context |
| :--- | :--- | :--- | :--- |
| **Platform & Linux Packages** | Runs `sudo apt-get install <pkg>` on Linux. | **SKIP** with local presence probe via `APT_EQUIVALENTS` (`shutil.which`). Unmapped packages emit an advisory warning. | Maps `libsqlite3-dev`, `libssl-dev`, `pkg-config`, `build-essential`, etc. to macOS equivalents (`sqlite3`, `openssl`, `cc`). |
| **Forbidden Cache Cleans** | Runs `flutter clean` on a disposable cloud VM. | **SKIPPED before execution** via `FORBIDDEN_CLEAN_RE`. Matches `flutter clean`, `dart/flutter pub cache clean` (with optional `sudo`, env prefixes, or flags). | Fleet hard rule (`#71`): protects shared dev machines from 20–30 min cache rebuilds and SPM iOS dependency deletion. |
| **Toolchain `uses:` Actions** | Installs exact SDK/runtime versions (e.g., `subosito/flutter-action`, `setup-dart`, `setup-node`). | **Version Assertion** via `TOOLCHAIN_ACTIONS`. Compares local tool `--version` against workflow pins; warns on mismatch. | Missing local tool causes a gate failure (`tool is NOT installed`), as CI would also fail. |
| **Rust Cross-Targets** | Installs target stdlibs via `rust-toolchain` (`rustup target add`). | **Toolchain Probe / Override / Skip**: uses a local `rustup` toolchain carrying the target via `RUSTUP_TOOLCHAIN`, or **SKIPs** if no local toolchain has the target. | Missing `cargo`/`rustc` entirely triggers `missing_toolchain` failure; missing target stdlib is a host fact (`SKIP`). |
| **Unresolvable Contexts** | Resolves `${{ secrets.* }}`, `${{ inputs.* }}`, `${{ steps.* }}`, `${{ needs.* }}`, `${{ github.event.* }}`. | **SKIP**s `run:` steps needing unresolved context; exports unresolved `env:` entries as empty string `""`. | Prevents literal `${{ ... }}` strings from poisoning subprocess envs under `set -u` while allowing real secret injection (`#708`). |
| **Destructive `git clone`** | Clones fresh repos into empty workspace sibling paths. | **SKIP**s if target directory exists outside `ROOT`, unless `--allow-outside-clone` is passed. | Prevents overwriting existing sibling checkouts or moving another branch's `HEAD`. |
| **Untracked / Gitignored Files** | Clean checkout contains only committed files. | Classifies failures naming only gitignored/untracked paths as **LOCAL-ONLY** (`ci_absent_hits`), unless `--strict` is passed. | Prevents local build artifacts (excluding `build/`, `.dart_tool/`, `node_modules/`) from falsely failing the gate. |
| **Reusable Workflow Jobs** | Executes called workflows (`uses: ./.github/workflows/...`). | **SKIP**s job-level `uses:` with a printed reason. | Reusable workflows are invoked separately or via their contained steps. |

Sources: [local_ci.sh](scripts/local_ci.sh#L26-L56), [local_ci.sh](scripts/local_ci.sh#L638-L691), [local_ci.sh](scripts/local_ci.sh#L1086-L1130), [local_ci.sh](scripts/local_ci.sh#L1258-L1362), [local_ci.sh](scripts/local_ci.sh#L1770-L1794), [AGENTS.md](AGENTS.md#L207-L244)

### Secret Handling and Output Masking
When a workflow step requires secrets (for instance, private pub registry credentials), an operator can supply them locally without modifying the workflow file. Setting `LOCAL_CI_SECRET_<NAME>=<value>` or listing ambient variable names in `LOCAL_CI_SECRETS="<NAME>,..."` populates `LOCAL_SECRETS` (with case-insensitive fallback matching GitHub's behavior). During execution, `stream_command` intercepts every stdout/stderr line emitted by the child process and replaces any occurrence of a supplied secret value with `***` before echoing to the terminal or capturing into the buffer. At the conclusion of the run, the summary reports which secret names were resolved for real (`SECRETS_REAL`) and which were blanked due to missing local values (`SECRETS_BLANKED`), never printing the values themselves.

Sources: [local_ci.sh](scripts/local_ci.sh#L374-L440), [local_ci.sh](scripts/local_ci.sh#L1743-L1767), [local_ci.sh](scripts/local_ci.sh#L2262-L2269)

## Working Tree Protection and Regression Tests
In remote CI, every job runs inside an ephemeral virtual machine that is discarded after the workflow completes. Locally, however, workflow steps execute directly in the developer's working tree. Two specific steps in `flutter-test.yaml` mutate files that persist after `local_ci.sh` exits: `flutter pub downgrade` rewrites the gitignored `pubspec.lock`, and `flutter analyze` automatically upgrades `analysis_options.yaml` files (both at the repository root and in subprojects like `playground/`) to add `build` and platform directory exclusions. If left un-restored, a downgraded lockfile or an auto-upgraded `analysis_options.yaml` poisons subsequent `flutter test` runs or gets accidentally staged in a commit.

### The Snapshot and Restore Contract (`#34`, `#38`, `#49`)
Before executing the first workflow step (unless in `--plan` mode), the runner walks the repository tree (pruning `.git`, `.dart_tool`, `build`, `node_modules`, `Pods`, and hidden directories) to locate all files matching `PROTECTED_NAMES = ("pubspec.lock", "analysis_options.yaml")`. It stores their exact byte contents in `protected_snapshot` and registers `_restore_protected` via `atexit`. 

Crucially, restoration happens **only when the entire run ends**, meaning later steps within the same workflow still observe any mid-run mutations (preserving exact CI semantics, such as `Downgrade dependencies` analyzing against the downgraded lockfile). When `_restore_protected` fires at exit, `restore_protected_files` compares the current filesystem against the snapshot and reports four counters:
- **`rewritten`**: Pre-existing files whose contents were mutated by a step and restored byte-for-byte.
- **`removed`**: New `pubspec.lock` or `analysis_options.yaml` files created by a step that did not exist prior to the run.
- **`recreated`**: Pre-existing protected files that a step deleted during execution.
- **`failed`**: Files that could not be restored due to OS errors (which prints a loud `WARNING` to stderr).

In addition, `pubspec.yaml` sets a `dependency_overrides` floor of `platform: ^3.2.0` because `platform 3.0.0` references `io.Platform.packageRoot` (removed from the Dart SDK), ensuring that `flutter pub downgrade` always resolves a version of `platform` that compiles on modern Dart SDKs.

Sources: [local_ci.sh](scripts/local_ci.sh#L1884-L1961), [local_ci.sh](scripts/local_ci.sh#L2286-L2308), [pubspec.yaml](pubspec.yaml#L52-L63)

### Regression Test Suite (`test/scripts/`)
The guarantees of `scripts/local_ci.sh` are protected by three dedicated Dart integration test files under `test/scripts/`. These tests spin up temporary sandbox directories with synthetic workflows (`LOCAL_CI_ROOT`) to verify behavioral correctness and pin the core protection wiring against accidental overwrites from upstream script rollouts.

| Test File | Target Issue(s) | Verification Scope |
| :--- | :--- | :--- |
| `test/scripts/local_ci_lockfile_test.dart` | `#34`, `#49` | Verifies that mutated, created, and deleted `pubspec.lock` files are restored/removed/recreated after a run; verifies mid-run visibility across steps; tests `flutter pub downgrade` resolves `platform >= 3.2.0`; pins exact source strings (`snapshot_protected_files(ROOT)`, `atexit.register(_restore_protected)`, `PROTECTED_NAMES`). |
| `test/scripts/local_ci_analysis_options_test.dart` | `#38` | Verifies that both root `analysis_options.yaml` and nested `playground/analysis_options.yaml` files mutated by `flutter analyze` auto-upgrade are restored on exit, and newly created `analysis_options.yaml` files are deleted. |
| `test/scripts/local_ci_clean_step_test.dart` | `#71` | Verifies that `flutter clean`, `dart pub cache clean`, `sudo flutter clean`, `flutter clean --verbose`, and `CI=true flutter clean` are skipped with `forbidden locally`, while a negative control (`git clean -fdx`) executes normally and is not suppressed. |

Sources: [local_ci_lockfile_test.dart](test/scripts/local_ci_lockfile_test.dart#L1-L32), [local_ci_lockfile_test.dart](test/scripts/local_ci_lockfile_test.dart#L144-L233), [local_ci_analysis_options_test.dart](test/scripts/local_ci_analysis_options_test.dart#L5-L14), [local_ci_clean_step_test.dart](test/scripts/local_ci_clean_step_test.dart#L5-L88)

## The Import Hygiene Gate (`check-imports.yaml`)
While `local_ci.sh` reproduces the execution of CI jobs on the local host, `.github/workflows/check-imports.yaml` enforces the static architectural boundaries of the codebase. Because `zuraffa_ui` is a repackaged Material-alternative design system built on `material_ui` and `cupertino_ui`, lower layers of `lib/` must remain completely decoupled from Flutter's built-in `material.dart` and `cupertino.dart` SDK barrels. Furthermore, internal code must never import the top-level package barrels (`package:zuraffa_ui/zfa.dart` or `package:zuraffa_ui/zuraffa_ui.dart`), which would create circular dependency paths; instead, internal modules must import granular source paths (`package:zuraffa_ui/src/...`).

### Prohibited Patterns and Exemptions
The gate executes three `grep` scans across `lib/` and exits with code `1` if any un-exempted violation is found:

1. **Prohibited `material.dart` imports**: Matches `import.*material\.dart` in `lib/`, excluding paths in `EXCLUDED_FILES`.
2. **Prohibited `cupertino.dart` imports**: Matches `import.*cupertino\.dart` in `lib/`, excluding paths in `EXCLUDED_FILES`.
3. **Prohibited package-barrel imports**: Matches `import.*zuraffa_ui/(zfa|zuraffa_ui)\.dart` across all of `lib/` with **no exemptions**.

To prevent false positives from documentation comments showing code examples, the script pipes `grep -n` output through `COMMENT_FILTER` (`grep -vE ":[0-9]+:[[:space:]]*(//|/\*|\*)"`), which strips lines where the match occurs inside a `//`, `///`, `/*`, or ` * ` block comment.

| Exempted Path (`EXCLUDED_FILES`) | Reason for Exemption |
| :--- | :--- |
| `lib/src/app.dart` | Raw engine app shell that wraps Flutter's root app widget. |
| `lib/src/identified/app/zuraffa_app.dart` | Certified app shell (`ZuraffaApp`) that wraps `MaterialApp` / `CupertinoApp` and `ScaffoldMessenger` at the top of the widget tree. |
| `lib/src/identified/components/zfa_dialog.dart` | Certified `ZfaDialog` component must mount Flutter's canonical `Dialog` widget so widget tests using `byType(Dialog)` resolve properly (`#43`). |
| `lib/tdd` | TDD acceptance subjects (excluded from the published package via `.pubignore`) that boot the app shell and drive Material feedback widgets (`Scaffold`, `SnackBar`). |

Sources: [check-imports.yaml](.github/workflows/check-imports.yaml#L16-L87), [PUBLISH.md](PUBLISH.md#L71-L76), [.pubignore](.pubignore#L15-L22), [.github/FORK_OWNED_FILES](.github/FORK_OWNED_FILES#L31-L31)

## Troubleshooting and Operational Playbook
When a check fails locally or in a pull request, use the following diagnostic matrix to isolate whether the failure originates from the import hygiene rules, the local runner's tree protection, or the CI job dependency graph.

| Symptom | Root Cause | Resolution & Verification Command |
| :--- | :--- | :--- |
| GitHub PR check `Flutter test` shows **skipped** | Prerequisite job `check-imports` (or `build-runner`) failed in `flutter-test.yaml` due to `needs:`. | Run `./scripts/local_ci.sh --job build` to verify the `build` steps, and inspect the `check-imports` job log for prohibited `material.dart`, `cupertino.dart`, or barrel imports. |
| `./scripts/local_ci.sh` fails at `Install and analyze` with `flutter: is NOT installed` | `subosito/flutter-action` is emulated via `assert_toolchain`, which requires `flutter` on local `PATH`. | Install Flutter stable on your machine so `flutter --version` succeeds. |
| Working tree has modified `playground/analysis_options.yaml` or `pubspec.lock` after running tests | Either `local_ci.sh` was replaced without the `#34`/`#38` snapshot block, or `flutter test` / `flutter analyze` was run directly outside `local_ci.sh`. | Run `flutter test test/scripts/` to verify the structural pins in `local_ci_lockfile_test.dart` and `local_ci_analysis_options_test.dart`. |
| Local step is **SKIPPED** with `is forbidden locally (fleet hard rule)` | The workflow contains a `flutter clean` or `dart pub cache clean` step (`#71`). | This is intentional: `local_ci.sh` skips cache-destroying commands on shared hosts because subsequent `flutter pub get` steps re-resolve pure-Dart packages cleanly. |
| Local step is **SKIPPED** with `needs GitHub context` | The step references `${{ secrets.* }}`, `${{ inputs.* }}`, `${{ vars.* }}`, or `${{ github.event.* }}`. | Supply required secrets via `LOCAL_CI_SECRET_<NAME>=... ./scripts/local_ci.sh` if applicable, or verify the step in remote CI. |

Sources: [flutter-test.yaml](.github/workflows/flutter-test.yaml#L25-L33), [local_ci.sh](scripts/local_ci.sh#L1295-L1309), [local_ci.sh](scripts/local_ci.sh#L1608-L1627), [local_ci_lockfile_test.dart](test/scripts/local_ci_lockfile_test.dart#L144-L180)

## Further Reading
To build a complete mental model of the engineering and architectural practices in `zuraffa_ui`, continue with the following pages in the catalog:
- **[Setting Up the Local Development Environment](10-setting-up-the-local-development-environment)**: Prerequisites for configuring Flutter, Python 3, and multi-package workspace resolution before running the local gate.
- **[Three Public Libraries: Skin Barrel, Engine Barrel and UINode Surface](14-three-public-libraries-skin-barrel-engine-barrel-and-uinode-surface)**: Deep dive into why `lib/zfa.dart` and `lib/zuraffa_ui.dart` are banned from internal `lib/` imports.
- **[TDD Lane, Verification and Mutation Testing](25-tdd-lane-verification-and-mutation-testing)**: How TDD acceptance subjects in `lib/tdd` and `test/tdd` interact with the `--concurrency=2` test step and import exemptions.
- **[Upstream Sync Policy and Fork-Owned File Protection](27-upstream-sync-policy-and-fork-owned-file-protection)**: How `.github/workflows/check-imports.yaml` is protected as a fork-owned file (`BARREL_IMPORTS` marker) during automated upstream merges.