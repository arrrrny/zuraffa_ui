The `cli/` directory holds a **separate, unpublished Dart package named `zuraffa`** whose stated purpose is to install `zuraffa_ui` engine components directly into a consumer's source tree, removing the runtime dependency on the package itself. This page documents what actually exists in the repository today: a package skeleton, a **content-addressed manifest** of every engine source file, and the automation that keeps that manifest honest across upstream merges. It deliberately separates *implemented mechanism* from *intended behaviour*, because the executable surface is still a stub and the manifest is the only working artefact.

Sources: [pubspec.yaml](cli/pubspec.yaml#L1-L19), [README.md](cli/README.md#L1-L5), [zuraffa.dart](cli/bin/zuraffa.dart#L1-L6)

## Architectural Position: A Private Satellite Package

The CLI is not part of the published distribution. `PUBLISH.md` classifies it explicitly as a **private package with its own `0.0.0` timeline**, and `.pubignore` excludes the whole `cli` directory from the `zuraffa_ui` archive, so consumers never resolve it transitively. The package declares **zero runtime dependencies** — the `dependencies:` block is commented out — which is the structural precondition for a copy-in installer: a tool that generates source into a user's project must not itself drag in the library it is vendoring. Its only dev dependencies are `test` and `very_good_analysis`, and it targets SDK `^3.7.0`, independent of the root package's constraints.

Sources: [PUBLISH.md](PUBLISH.md#L9-L12), [.pubignore](PUBLISH.md#L1-L1), [pubspec.yaml](cli/pubspec.yaml#L1-L19)

```mermaid
graph TD
    subgraph Published["Published to pub.dev"]
        ROOT["zuraffa_ui<br/>skin barrel + engine barrel"]
    end
    subgraph Private["Private, never published"]
        CLI["cli/ — package `zuraffa` v0.0.0<br/>no runtime dependencies"]
        HASH["cli/hashes.json<br/>296 SHA-1 entries"]
        BIN["bin/zuraffa.dart<br/>stub entrypoint"]
        LIB["lib/zuraffa.dart<br/>empty library"]
    end
    ROOT -->|"source of truth for"| HASH
    CLI --> BIN
    CLI --> LIB
    CLI --> HASH
    PUBIGNORE[".pubignore excludes `cli`"] -.-> ROOT
```

The diagram encodes the essential asymmetry: the manifest is *derived from* the published package's `lib/` tree, while the executable that would consume it is inert.

Sources: [.pubignore](cli/pubspec.yaml#L1-L19), [zuraffa.dart](cli/bin/zuraffa.dart#L1-L6), [zuraffa.dart](cli/lib/zuraffa.dart#L1-L2)

## The Executable Is a Scaffold, Not an Installer

Reading the entrypoint is unambiguous: `main` accepts `List<String> arguments` and prints the literal string `Hello world:`. It parses nothing, dispatches nothing, and ignores `arguments` entirely. The library file `cli/lib/zuraffa.dart` is **empty** — two blank lines, no `library;` directive, no exports. The `CHANGELOG.md` records only `0.0.0 — Initial version`, and the README is a two-sentence restatement of the package description. There is therefore no `add` subcommand, no dependency resolution, no import rewriting, and no file emission to document; any such description would be speculation rather than archaeology.

Sources: [zuraffa.dart](cli/bin/zuraffa.dart#L1-L6), [zuraffa.dart](cli/lib/zuraffa.dart#L1-L2), [CHANGELOG.md](cli/CHANGELOG.md#L1-L4), [README.md](cli/README.md#L1-L5)

The absence of behaviour is itself informative, because it isolates the one component that *is* complete: the hash manifest. Everything the installer will eventually need in order to decide *which* files to copy, and to detect *when* a consumer's vendored copy has drifted, already exists and is machine-maintained.

## `hashes.json`: A Content-Addressed Map of the Engine

`cli/hashes.json` is a flat JSON object mapping **296 paths to 40-character hexadecimal SHA-1 digests** — exactly one entry per `.dart` file under the root `lib/` directory, verified by matching the entry count against `find lib -type f -name "*.dart"`. Keys are **library-relative**, not repository-relative: the three public libraries appear as `zfa.dart`, `zuraffa_ui.dart` and `uinode.dart` at the top level, followed by subtrees such as `src/identified/components/`, `src/raw_components/`, `src/theme/components/`, `src/utils/extensions/` and `src/components/`. The ordering is not lexicographic — it reflects filesystem traversal order from `find`, which is why `uinode.dart` precedes `zfa.dart` and the `tdd/` subjects appear in the second position.

Sources: [hashes.json](cli/hashes.json#L1-L22), [hashes.json](cli/hashes.json#L294-L298)

| Key shape | Example | Count role | What it identifies |
|---|---|---|---|
| Library root | `zfa.dart`, `zuraffa_ui.dart`, `uinode.dart` | 3 | The three public import surfaces |
| Certified layer | `src/identified/components/zfa_button.dart` | 6 components + app, contract, theme, mapping | Fork-owned `Zfa*` surface |
| Raw primitives | `src/raw_components/portal.dart`, `focusable.dart`, `keyboard_toolbar.dart` | 3 | Dependency-free widgets with no engine imports |
| Engine components | `src/components/*.dart` | largest group | Upstream `Shad*` widgets |
| Theme layer | `src/theme/components/*.dart` (+ `.g.theme.dart`) | large | Generated and hand-written theme data |
| Utilities | `src/utils/**` | extensions, clipboard, providers | Shared helpers |
| TDD subjects | `tdd/shadapp-missing-scaffoldmessenger/a*_subject.dart` | 4 | Local, unpublished scaffolding |

Sources: [hashes.json](cli/hashes.json#L9-L22), [hashes.json](cli/hashes.json#L2-L6)

Two properties make this manifest the right primitive for an installer. First, the digests are produced by `git hash-object`, so they are **Git blob hashes** rather than ad-hoc digests — the same identity Git itself uses, which makes verification reproducible on any machine with Git and comparable against object databases. Second, the manifest covers the *entire* engine, including the `lib/tdd` subjects that `.pubignore` strips from the published archive; the installer therefore describes the repository tree, not the pub.dev artefact.

Sources: [generate_hashes.sh](.github/scripts/generate_hashes.sh#L12-L25), [.pubignore](PUBLISH.md#L1-L1)

## Generation: The Shell Script Contract

`.github/scripts/generate_hashes.sh` is the sole producer of the manifest, and its contract is small enough to state completely. It runs under `set -e`, ensures `cli/` exists, seeds `output="{}"`, then iterates every `*.dart` file found under `lib`. For each file it strips the `lib/` prefix to form the relative key, computes `git hash-object "$file"`, and merges the pair into the JSON document through `jq` with `--arg path` and `--arg sha`. The finished object is written to `cli/hashes.json`. The script is idempotent by construction: identical inputs produce a byte-identical file, which is precisely what allows CI to detect drift by diffing.

Sources: [generate_hashes.sh](.github/scripts/generate_hashes.sh#L1-L26)

Because the script derives keys from the filesystem rather than a curated list, **adding a file to `lib/` automatically extends the manifest**, and deleting one removes it. No hand-editing is required or expected — a property reinforced by the fact that the companion generated artefact, the Zfa brand map, carries an explicit `GENERATED FILE — do not edit by hand` marker in the fork-owned list.

Sources: [generate_hashes.sh](.github/scripts/generate_hashes.sh#L12-L22), [FORK_OWNED_FILES](.github/FORK_OWNED_FILES#L1-L1)

## Automation: Two Workflows, One Parked

The manifest is refreshed by two distinct mechanisms with very different operational status.

```mermaid
graph LR
    A["push to master"] --> B["sync-upstream.yml"]
    B --> C{"fork-owned<br/>guardrail"}
    C -->|"pass"| D["generate_zfa_aliases.dart"]
    D --> E["generate_hashes.sh"]
    E --> F{"git diff<br/>hashes.json"}
    F -->|"changed"| G["commit + push<br/>to master"]
    F -->|"clean"| H["no commit"]
    I["push to main"] --> J["update-hashes.yaml<br/>PARKED"]
    J --> K["needs BOT_TOKEN<br/>403s without it"]
```

Sources: [sync-upstream.yml](.github/workflows/sync-upstream.yml#L284-L300), [update-hashes.yaml](.github/workflows/update-hashes.yaml#L1-L36)

The **live path** is the daily upstream sync. After a clean merge and a passing fork-owned-file guardrail, the job regenerates the Zfa brand map, runs the hash script, and compares `lib/src/identified/mapping/zfa_engine_aliases.dart` and `cli/hashes.json` against the merged tree. If the diff is non-empty it commits both artefacts with a message naming the upstream commit; if clean, it emits `changed=false` and skips the commit. A push to `master` follows only when both the merge and the guardrail succeeded.

Sources: [sync-upstream.yml](.github/workflows/sync-upstream.yml#L284-L305)

The **parked path** is `update-hashes.yaml`. Its own header comment states the reason: the repository's default branch is `master`, but the trigger targets `main`, and the job authenticates with a `BOT_TOKEN` secret that does not yet exist — without it the push 403s and every `master` push goes red. The comment prescribes the current manual fallback: run `.github/scripts/generate_hashes.sh` by hand. Note the internal inconsistency worth flagging: the trigger says `main` while the push step targets `master`, so even with the secret the workflow as written would not fire on the default branch.

Sources: [update-hashes.yaml](.github/workflows/update-hashes.yaml#L3-L11), [update-hashes.yaml](.github/workflows/update-hashes.yaml#L27-L33)

## Why Copy-In Is Architecturally Coherent Here

The installer's premise — vendor engine source instead of depending on the package — is unusually well supported by two existing constraints. First, the **import-hygiene gate** in `check-imports.yaml` forbids `material.dart`, `cupertino.dart` and package-barrel imports anywhere under `lib/`, with a narrow exclusion list; the engine is therefore written against `package:flutter/widgets.dart` and granular `package:zuraffa_ui/src/...` paths. That granular style is what makes per-file extraction mechanically feasible, since each file's dependencies are explicit paths rather than barrel re-exports. Second, the **raw component layer** — `portal.dart`, `focusable.dart`, `keyboard_toolbar.dart` — is the minimal dependency-free substrate, and the `Zfa*` certified components are thin wrappers over `Shad*` widgets with a typed contract protocol. A copy-in strategy can thus target either the raw primitives or the certified wrappers, and the manifest already distinguishes them by path.

Sources: [check-imports.yaml](.github/workflows/check-imports.yaml#L49-L58), [button.dart](lib/src/components/button.dart#L1-L13), [zfa_button.dart](lib/src/identified/components/zfa_button.dart#L1-L11), [portal.dart](lib/src/raw_components/portal.dart#L1-L2)

The residual engineering problem is visible in the source but unimplemented in the tool: engine files import each other through absolute `package:zuraffa_ui/src/...` URIs, so a naive copy into a consumer project would not compile without either rewriting those URIs to relative paths or retaining a shim package. Documenting a solution would be speculation; documenting the constraint is not.

Sources: [button.dart](lib/src/components/button.dart#L4-L13), [zfa_card.dart](lib/src/identified/components/zfa_card.dart#L1-L5)

## Current State and Reading Path

| Aspect | Status | Evidence |
|---|---|---|
| Package identity | `zuraffa` v0.0.0, private, unpublished | `PUBLISH.md`, `cli/pubspec.yaml` |
| Runtime dependencies | None declared | commented `dependencies:` block |
| Entrypoint behaviour | Stub printing `Hello world:` | `bin/zuraffa.dart` |
| Library surface | Empty file | `lib/zuraffa.dart` |
| Manifest | Complete: 296 entries, Git blob SHA-1 | `cli/hashes.json` |
| Generator | Working, idempotent, `jq`-based | `.github/scripts/generate_hashes.sh` |
| Automated refresh | Live via upstream sync; standalone workflow parked | two workflow files |

Sources: [pubspec.yaml](cli/pubspec.yaml#L1-L19), [zuraffa.dart](cli/bin/zuraffa.dart#L3-L5), [hashes.json](cli/hashes.json#L1-L2), [update-hashes.yaml](.github/workflows/update-hashes.yaml#L3-L7)

To understand the substrate this tool operates on, read [Three Public Libraries: Skin Barrel, Engine Barrel and UINode Surface](14-three-public-libraries-skin-barrel-engine-barrel-and-uinode-surface) for the three manifest roots, then [The Identified Layer: Certified Components and the Contract Protocol](12-the-identified-layer-certified-components-and-the-contract-protocol) for the fork-owned files the installer would most plausibly target. [The Zfa Brand Map and Alias Code Generation](13-the-zfa-brand-map-and-alias-code-generation) covers the sibling generated artefact refreshed in the same CI step, and [Upstream Sync Policy and Fork-Owned File Protection](27-upstream-sync-policy-and-fork-owned-file-protection) explains the guardrail that gates manifest regeneration.