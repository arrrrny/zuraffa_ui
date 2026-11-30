This page documents the operational contract that keeps `zuraffa_ui` a *fork* rather than a *divergence*: a scheduled merge job that pulls `nank1ro/flutter-shadcn-ui` into `master` daily, a machine-readable manifest that declares which files belong to the fork, and a set of preservation gates that fail the job rather than let upstream silently erase fork-owned code. The scope is the automation and its guarantees — the architectural *reason* the fork exists (the `Zfa*` certified layer, the anti-corruption boundary) is covered in [Package Architecture and the Fork Lineage Model](11-package-architecture-and-the-fork-lineage-model), and the local substitute for these CI gates is covered in [Local CI Runner and Import Hygiene Gates](26-local-ci-runner-and-import-hygiene-gates).

## First Principles: Why a Fork Needs a Sync Contract

A fork that tracks a fast-moving upstream faces a structural tension. The value of the fork is its own certified vocabulary — the `Zfa*` components, `ZuraffaApp`, the contract protocol — layered on top of an engine it does not own. The value of tracking upstream is receiving bug fixes and new components without hand-porting them. These two goals collide at exactly one point: the merge. If the merge is allowed to prefer upstream on conflict, or to proceed blindly when it applies cleanly, the fork's identity can be deleted by a well-meaning upstream commit that happens to touch a shared file.

The design response is to make the merge **mechanical by construction** and **auditable by artifact**. The engine keeps upstream `Shad*` spelling precisely so that upstream edits apply without semantic conflict, while the fork's own surface lives in a directory upstream never touches (`lib/src/identified/`). The sync job then treats "clean merge" as a hypothesis to be verified, not a success to be assumed. Every stage that could lose fork code is a gate that fails loudly and opens a tracked issue. Sources: [sync-upstream.yml](.github/workflows/sync-upstream.yml#L1-L34), [spec.md](specs/1099-zfa-components-zuraffaapp/spec.md#L55-L64)

The policy is stated normatively in the repository's agent guidance and is the authoritative reference for the workflow's behavior. Five rules govern it: never auto-resolve toward upstream; enumerate the fork surface in a manifest; keep the engine's upstream spelling and regenerate aliases after every merge; never rename engine symbols to `Zfa*`; and treat workflow files as fork-owned unless a `SYNC_PAT` credential is present. Sources: [AGENTS.md](AGENTS.md#L154-L183)

## The Sync Pipeline

The workflow runs on a daily cron at 03:00 UTC and on manual dispatch, with a concurrency group that serializes runs and never cancels an in-flight sync. It denies all permissions by default and grants only `contents: write` and `issues: write` to the single job — the minimum needed to push the merge and open tracking issues. The diagram below traces the decision flow from fetch through the four preservation gates to the final push.

```mermaid
flowchart TD
    A["Schedule 03:00 UTC / dispatch"] --> B["Checkout (fetch-depth 0)<br/>token = SYNC_PAT or github.token"]
    B --> C["Fetch upstream/main"]
    C --> D{"local == upstream?"}
    D -- "Yes" --> Z["No-op exit"]
    D -- "No" --> E["git merge --no-ff upstream/main"]
    E --> F{"Conflicts?"}
    F -- "Yes" --> G["Abort merge<br/>open/comment sync issue<br/>FAIL job"]
    F -- "No" --> H["Gate 1: sync_keep_fork_workflows.sh<br/>(skip if SYNC_PAT set)"]
    H --> I["Gate 2: verify FORK_OWNED_FILES<br/>paths + markers"]
    I --> J{"guard_state == pass?"}
    J -- "No" --> K["Open sync issue<br/>FAIL job"]
    J -- "Yes" --> L["Gate 3: regenerate aliases + CLI hashes<br/>commit if changed"]
    L --> M["Gate 4: git push origin master"]
    M --> N["Catch-all failure issue<br/>(unexpected paths only)"]
```

The `--no-ff` flag is load-bearing rather than stylistic. It always produces a merge commit with two parents, which is what allows the workflow-file guard to *amend* the merge in place instead of rewriting a fast-forward chain of upstream commits — a fast-forward would push upstream's own workflow commits, which the job token cannot push. Sources: [sync-upstream.yml](.github/workflows/sync-upstream.yml#L36-L121)

## Gate Zero: Never Auto-Resolve a Conflict

The merge step runs with `set +e` so a non-zero exit is captured rather than aborting the job immediately. On conflict the job records the conflicted paths (`git diff --name-only --diff-filter=U`), aborts the merge to leave the tree clean, and emits the list as a step output. A subsequent step files a `sync`-labelled issue containing the conflicted files, both commit SHAs, and an eight-step manual resolution procedure, then a final step fails the job with an `::error::` annotation.

Two details make this gate robust. First, conflicted paths are passed to the issue script through the environment (`CONFLICTED_FILES`) rather than interpolated into the JavaScript template literal, because a path containing a backtick or `${` would otherwise break out of the literal — a small but real injection surface. Second, the issue step deduplicates: if an open issue titled with "merge conflicts" already exists, it comments on that issue instead of opening a new one each day. Sources: [sync-upstream.yml](.github/workflows/sync-upstream.yml#L97-L190)

The resolution procedure the issue prescribes is itself a mini-policy: branch from `upstream/main` as `sync/fork-sync-resolution`, merge the fork in, resolve each conflict in favor of the fork plus the upstream change, regenerate the brand map, verify with `flutter analyze` and the identified test suite, and open a PR that references the issue. The next scheduled sync is then a no-op. Sources: [sync-upstream.yml](.github/workflows/sync-upstream.yml#L147-L164)

## The Fork-Owned Manifest

`.github/FORK_OWNED_FILES` is the machine-readable definition of the fork's architectural surface. Each non-comment line is a `<path> :: <survival marker>` pair: after a clean merge the job checks that the path still exists *and* still contains the marker string. A miss on either dimension means the merge silently dropped fork-owned code. The manifest is explicitly documented as the list to update when a fork-owned piece is intentionally retired, which keeps it from rotting into a stale allowlist. Sources: [FORK_OWNED_FILES](.github/FORK_OWNED_FILES#L1-L14)

The entries cluster into four architectural concerns, which the table below maps to the invariant each one protects.

| Concern | Representative entries | Invariant protected |
|---|---|---|
| Package identity | `pubspec.yaml :: name: zuraffa_ui`, `README.md`, `PUBLISH.md` | The fork publishes under its own name and version timeline |
| Public barrels | `lib/zfa.dart`, `lib/zuraffa_ui.dart` | The engine barrel and the certified barrel both survive |
| Certified layer | `lib/src/identified/app/zuraffa_app.dart`, `components/zfa_*.dart`, `contract/skin_contract_kit.dart`, `theme/zfa_theme.dart` | The `Zfa*` vocabulary and contract protocol cannot be dropped |
| Derived + gate tooling | `mapping/zfa_engine_aliases.dart`, `scripts/generate_zfa_aliases.dart`, `zfa_alias_coverage_test.dart`, `barrel_surface_test.dart`, `check-imports.yaml` | The alias pipeline and import-hygiene gate stay wired |

Sources: [FORK_OWNED_FILES](.github/FORK_OWNED_FILES#L16-L31)

## Gate One: Fork-Owned File Verification

The verification step reads the manifest line by line, skipping blanks and `#` comments, splitting each entry on `::` into a path and a marker. It accumulates two failure classes separately — `MISSING` for absent files and `MARKER_MISSING` for files whose content no longer contains the marker (including malformed entries) — and emits both as step outputs before setting `guard_state`. When either array is non-empty, a `github-script` step opens a `sync`-labelled issue listing the missing files and the files whose markers are gone, and a final step fails the job. The marker check is deliberately a fixed-string `grep -q -F`, so a marker containing regex metacharacters is matched literally. Sources: [sync-upstream.yml](.github/workflows/sync-upstream.yml#L202-L281)

The choice of a *marker* rather than a bare path check is the subtle part. A path-only check would pass if upstream replaced `zfa_button.dart` with an empty stub; the marker (`class ZfaButton`) forces the file to still declare the certified symbol. The manifest therefore encodes not just "this file is ours" but "this file still means what it meant." Sources: [FORK_OWNED_FILES](.github/FORK_OWNED_FILES#L21-L27)

## Gate Two: The Workflow-File Guard

The workflow-file guard exists because of a concrete failure mode recorded as issue #54. A GitHub App job token (`github.token`) is not permitted to create or update `.github/workflows/**`, and GitHub evaluates that restriction on *every commit in the pushed range*. A clean upstream merge that bumps an action version inside a workflow file therefore becomes unpushable — the whole sync dies with "refusing to allow a GitHub App to create or update workflow … without `workflows` permission." Without a workaround, the sync would only succeed on days when upstream happened to touch no workflow file. Sources: [sync_keep_fork_workflows.sh](.github/scripts/sync_keep_fork_workflows.sh#L1-L20), [AGENTS.md](AGENTS.md#L173-L183)

`.github/scripts/sync_keep_fork_workflows.sh` resolves this by restoring the fork's own workflow copies *into the merge commit* when `SYNC_PAT` is absent. The script's logic is a sequence of total cases: it exits early as a no-op if `SYNC_PAT` is set or if the merge touches no workflow path; otherwise it checks out `.github/workflows` from the pre-merge `BASE_SHA`, removes any workflow files upstream newly introduced (which do not exist at BASE), verifies the diff against BASE is empty, and amends the merge commit with `--amend --no-edit`. The amend is required, not cosmetic — leaving the fork's files as a follow-up commit would still push the merge commit carrying upstream's workflow edits, and GitHub rejects the push on that commit alone. Sources: [sync_keep_fork_workflows.sh](.github/scripts/sync_keep_fork_workflows.sh#L32-L122)

The script maintains three invariants, all covered by a Node test suite: HEAD stays a merge commit with both parents; `git diff BASE_SHA..HEAD -- .github/workflows` is empty so no pushed commit carries a workflow change; and everything outside `.github/workflows/**` keeps upstream's content. The trade-off is explicit in the header: because the fork pins every action by SHA and lets Dependabot manage those bumps, skipping upstream's CI edits by default loses nothing that is not already covered. Setting `SYNC_PAT` (a token with the `workflow` scope) makes the guard a no-op and re-applies upstream's CI edits. Sources: [sync_keep_fork_workflows.sh](.github/scripts/sync_keep_fork_workflows.sh#L22-L31), [dependabot.yml](.github/dependabot.yml#L1-L10)

The behavioral contract is pinned by four tests that build a throwaway repository shaped like the sync working tree (a fork `master`, an `upstream` branch, a `--no-ff` merge) and assert the outcomes: without `SYNC_PAT` the fork workflows survive and upstream's workflow edits are dropped while non-workflow edits land; with `SYNC_PAT` the guard is a no-op; a merge touching no workflow file is left byte-identical; and a deleted upstream workflow is restored from the fork. These tests run in a dedicated workflow triggered on changes to `.github/scripts/**` or the sync workflow itself. Sources: [sync_keep_fork_workflows.test.js](.github/scripts/sync_keep_fork_workflows.test.js#L100-L181), [scripts-test.yml](.github/workflows/scripts-test.yml#L1-L28)

## Gate Three: Derived-Artifact Regeneration

A clean merge is not yet trustworthy: upstream may have added an engine name that the fork's generated brand map does not yet alias. The regeneration step runs `dart scripts/generate_zfa_aliases.dart` and `bash .github/scripts/generate_hashes.sh`, then checks whether `lib/src/identified/mapping/zfa_engine_aliases.dart` or `cli/hashes.json` changed. If they did, it commits them on top of the merge with a message naming the upstream SHA; if not, it reports the artefacts already match. The push step then fires only when the merge is clean *and* the guard passed. Sources: [sync-upstream.yml](.github/workflows/sync-upstream.yml#L283-L313)

The generator walks the same export graph as the coverage test — following relative `export` and `part` directives from `lib/zfa.dart` — and emits one `Zfa*` alias per public `Shad*` declaration, skipping names already identified elsewhere (the certified wrappers and the `ShadTheme` alias seam) and recording un-aliaseable `Shad*` extensions in a header comment. The coverage test independently re-walks that graph and fails on missing, stale, or malformed aliases, including a guard against the mid-name rewrite bug class (`ShadShadows` → `ZfaZfaows`). This closes the loop: upstream additions propagate into the certified vocabulary automatically, and drift is caught by a test rather than by a consumer. Sources: [generate_zfa_aliases.dart](scripts/generate_zfa_aliases.dart#L1-L49), [zfa_alias_coverage_test.dart](test/identified/zfa_alias_coverage_test.dart#L69-L145)

## Failure Handling and the Catch-All

Every failure path is designed to leave a durable, deduplicated record rather than a silent red X. The conflict path and the guardrail-miss path each open their own `sync`-labelled issue. A final catch-all step fires on `failure()` only when the failure was *not* a conflict and *not* a guardrail miss — that is, an unexpected path such as a push rejection or a setup error — and it too deduplicates by commenting on an existing open catch-all issue. The net effect is that a maintainer always has exactly one open issue per failure class, with the run URL and a short triage checklist. Sources: [sync-upstream.yml](.github/workflows/sync-upstream.yml#L315-L361)

## Operational Consequences

Two consequences of the default configuration deserve emphasis because they are easy to miss. First, a `github.token` push does not trigger other workflows, so with the default job token the merged tree lands on `master` *unverified* — the `flutter-test` suite that would validate it does not run, and the suite must be re-run by hand. Setting `SYNC_PAT` restores both the ability to push workflow files and the downstream test trigger. Second, the sync is intentionally conservative: it would rather fail and open an issue than apply a merge it cannot prove safe, which is the correct bias for a fork whose entire value is a stable certified surface. Sources: [sync-upstream.yml](.github/workflows/sync-upstream.yml#L31-L34), [sync-upstream.yml](.github/workflows/sync-upstream.yml#L63-L68)

| Configuration | Workflow files | Downstream CI trigger | Failure mode |
|---|---|---|---|
| Default (`github.token`) | Fork copies kept; upstream CI edits skipped | Not triggered — suite must be re-run manually | Sync still succeeds; verification is manual |
| `SYNC_PAT` set (workflow scope) | Upstream CI edits applied as-is | Triggered — merged tree verified by full suite | Guard is a no-op; upstream bumps land |

Sources: [sync-upstream.yml](.github/workflows/sync-upstream.yml#L18-L34), [sync_keep_fork_workflows.sh](.github/scripts/sync_keep_fork_workflows.sh#L51-L64)

## Where to Go Next

For the architectural rationale behind the two-track codebase this policy protects, read [Package Architecture and the Fork Lineage Model](11-package-architecture-and-the-fork-lineage-model). For the certified layer whose survival the manifest guards, read [The Identified Layer: Certified Components and the Contract Protocol](12-the-identified-layer-certified-components-and-the-contract-protocol). For the alias pipeline that Gate Three regenerates, read [The Zfa Brand Map and Alias Code Generation](13-the-zfa-brand-map-and-alias-code-generation). To run the equivalent gates on your own machine before pushing, read [Local CI Runner and Import Hygiene Gates](26-local-ci-runner-and-import-hygiene-gates).