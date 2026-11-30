The TDD lane is the engineering-practice layer of this repository's spec-kit setup: a four-command extension (`setup`, `plan`, `run`, `verify`) that turns a specification's acceptance criteria into a **test list**, drives each behavior through a recorded red → green → refactor loop, and then audits the result from cold context — including **mutation testing** to prove the tests would actually catch a bug. In zuraffa-wired projects the loop is not LLM-improvised: every command dispatches to a deterministic external engine, `zfa`, and the LLM's role narrows to interpreting verdicts and fixing honest stops. This page explains the architecture of that lane, the evidence artifacts it produces, how verification and mutation gates work, and the operational realities of running it in this repository.

## The Lane in the Spec-Kit Lifecycle

The extension positions itself between specification and implementation. Spec-kit produces a good specification and then hands it to an agent that writes code and tests together — which is exactly where the guarantee leaks, because tests written alongside the code they check tend to pass while proving very little. The lane closes that gap **with evidence rather than trust**: a test only counts if it was seen failing, for the right reason, before the code that satisfies it.

```mermaid
flowchart LR
    A["/speckit.tdd.setup<br/>(once per repo)"] --> B["spec-kit: specify → plan → tasks"]
    B --> C["/speckit.tdd.plan<br/>hook: after_tasks (optional)"]
    C --> D["/speckit.tdd.run<br/>hook: before_implement (MANDATORY)"]
    D --> E["/speckit.implement<br/>(remaining non-behavior work)"]
    E --> F["/speckit.tdd.verify<br/>hook: after_implement (optional)"]
    F --> G{"gate verdict"}
    G -->|pass| H["feature done"]
    G -->|fail| I["remediation tasks → back to run"]
```

Three hooks place the commands at the right moment: `plan` after `/speckit.tasks` and `verify` after `/speckit.implement` are optional and can be declined, but `run` before `/speckit.implement` is **not optional on purpose** — spec-kit only waits for a hook whose optional flag is false, and an optional pre-hook would print its offer while `/speckit.implement` writes the whole feature in the same run, which is the exact failure the hook exists to prevent.

Sources: [README.md](.specify/extensions/tdd/README.md#L9-L22), [extension.yml](.specify/extensions/tdd/extension.yml#L35-L54)

| Command | Engine dispatch (zuraffa-wired) | Writes |
| --- | --- | --- |
| `/speckit.tdd.setup` | Proves each command by running it; records zfa as the engine | `.specify/memory/tdd-profile.md`, constitution principle |
| `/speckit.tdd.plan` | `zfa tdd plan <feature>` — deterministic derivation | `tdd/test-list.md`, `tdd/cycle-log.md` seed, reordered `tasks.md` |
| `/speckit.tdd.run` | `zfa tdd run <feature> --timeout 25` | tests, subjects, `tdd/cycle-log.md`, ticked tasks |
| `/speckit.tdd.verify` | `zfa tdd verify --feature <feature>` | `tdd/verification.md`, remediation tasks in `tasks.md` |

Sources: [README.md](.specify/extensions/tdd/README.md#L45-L52), [speckit.tdd.plan.md](.specify/extensions/tdd/commands/speckit.tdd.plan.md#L39-L53), [speckit.tdd.run.md](.specify/extensions/tdd/commands/speckit.tdd.run.md#L35-L42), [speckit.tdd.verify.md](.specify/extensions/tdd/commands/speckit.tdd.verify.md#L31-L35)

Every command begins with the same **engine detection** step — `zfa --version` plus a `.zfa.json` marker check — and splits into two paths. When zfa is present (`ZFA_OK`), derivation and looping are deterministic: *the LLM never re-derives what zfa already derives*. When zfa is missing, a documented LLM-guided fallback exists, but the contract is explicit: never use the fallback when zfa is available, because the deterministic loop's evidence is the only kind verify accepts without penalty. The `plan` command even encodes zfa's exit codes as a triage table — exit 1 means derivation stopped honestly at a gap (report it verbatim, do not paper over it), exit 2 a spec grammar error, exit 3 template version drift.

Sources: [speckit.tdd.plan.md](.specify/extensions/tdd/commands/speckit.tdd.plan.md#L17-L27), [speckit.tdd.plan.md](.specify/extensions/tdd/commands/speckit.tdd.plan.md#L45-L53), [speckit.tdd.run.md](.specify/extensions/tdd/commands/speckit.tdd.run.md#L84-L93)

## The Stack Profile: Commands Proven Before They Are Trusted

The loop is language agnostic because it never assumes an ecosystem — it reads exact commands from one file, `.specify/memory/tdd-profile.md`, written once per repository by `/speckit.tdd.setup`. The profile's core rule is **prove before writing**: a profile entry is a command that has been executed successfully in this repository, with its real output observed. This matters because a wrong profile is worse than a missing one — a single-test command that silently runs nothing turns every red into a false green, the worst failure mode the whole discipline has.

Sources: [tdd-stack-profile.md](.specify/extensions/tdd/templates/tdd-stack-profile.md#L1-L9), [speckit.tdd.setup.md](.specify/extensions/tdd/commands/speckit.tdd.setup.md#L27-L31)

This repository's detected profile records the Dart/Flutter stack with zfa as the engine. Note that raw `flutter`/`dart` commands appear only as what zfa itself invokes under the hood:

| Profile key | Recorded value |
| --- | --- |
| runner / suite | `flutter test` |
| single test | `flutter test {file} --plain-name "{name}"` |
| mutation | `dart run mutation_test` |
| acceptance | `flutter test {file}` (widget tests run under `flutter test`; `dart test` cannot run them) |
| approval | `flutter test (matchesGoldenFile)` |
| test glob | `test/**/*_test.dart` |
| exemplars | unit: `test/src/components/button_test.dart` · acceptance: `test/identified/barrel_surface_test.dart` |
| verified / baseline | `[single, file, suite, acceptance, mutation]`, suite green, 71 s |

Sources: [tdd-profile.md](.specify/memory/tdd-profile.md#L1-L33)

Detection follows a fixed order — manifests, then scripts (what CI actually runs), then CI config, then the existing test layout and its helpers, then the lock file for tools, and finally running each candidate command. The profile must name one **exemplar test file per test kind** the stack can run, because a unit exemplar says nothing about how an acceptance test is written when the two use different runners — and the outer loop is exactly the layer that must integrate correctly. The setup command also proposes a constitution principle (TDD is non-negotiable; a green suite without recorded red history is unproven work) and applies it only with user approval.

Sources: [tdd-stack-profile.md](.specify/extensions/tdd/templates/tdd-stack-profile.md#L33-L65), [speckit.tdd.setup.md](.specify/extensions/tdd/commands/speckit.tdd.setup.md#L78-L87)

## Anatomy of the Evidence Chain

A feature's TDD state lives in a `tdd/` directory inside the feature folder. The **test list is the plan** and the **cycle log is the evidence** — separate on purpose: a list without a log is a wish, and a log without a list is a diary. In this repository the bug workflow's lane for `shadapp-missing-scaffoldmessenger` shows the full artifact set, including machine state files the engine adds:

```text
.specify/bugs/shadapp-missing-scaffoldmessenger/
├── spec.md                     (issue-derived spec; **Type**: acceptance markers)
└── tdd/
    ├── test-list.md            the plan: behaviors, traces, routing provenance
    ├── cycle-log.md            append-only, hash-chained red/green evidence
    ├── run-state.json          per-behavior state machine (A1..A4)
    ├── artifacts.json          behavior → test/subject path + gen fingerprints
    ├── journal.json            phase/gate journal with receipt references
    ├── traceability.md         spec-hash-bound AC → behavior mapping
    └── verification.md         the audit report with gate verdict
.zfa/receipts/                  proof.v1 receipts (machine-local, untracked)
```

Sources: [tdd-test-list-template.md](.specify/extensions/tdd/templates/tdd-test-list-template.md#L12-L25), [test-list.md](.specify/bugs/shadapp-missing-scaffoldmessenger/tdd/test-list.md#L1-L12)

The **test list** assigns stable behavior ids — `A1, A2, …` for outer-loop acceptance behaviors (one per acceptance criterion), `U1, U2, …` for inner-loop unit behaviors — each traced to the criterion it serves, with a state (`PENDING → RED → GREEN → DONE`). Ids are never reused or renumbered because the cycle log references them. This lane's list routes all four behaviors to the acceptance lane via declared `**Type**: acceptance` markers in `spec.md`, with per-behavior routing provenance recorded so the decision is auditable rather than heuristic.

Sources: [tdd-test-list-template.md](.specify/extensions/tdd/templates/tdd-test-list-template.md#L67-L95), [test-list.md](.specify/bugs/shadapp-missing-scaffoldmessenger/tdd/test-list.md#L30-L37), [spec.md](.specify/bugs/shadapp-missing-scaffoldmessenger/spec.md#L41-L47)

The **cycle log** is append-only and hash-chained: every entry carries `prev-hash` and `hash` fields, so tampering with a past entry breaks the chain. Each cycle records the four facts an audit cannot reconstruct afterwards — the command that produced the red, the verbatim failure output, what made it green, and what the refactor changed. A real red entry shows the shape: `classification: assertionFailure`, the exact `flutter test … --plain-name` command, exit 1, and the decisive failure line (`Expected: not <Instance of 'UnimplementedError'>`) — red *for the right reason*, because the behavior is missing.

Sources: [tdd-test-list-template.md](.specify/extensions/tdd/templates/tdd-test-list-template.md#L161-L169), [cycle-log.md](.specify/bugs/shadapp-missing-scaffoldmessenger/tdd/cycle-log.md#L28-L92)

Underneath the tests sits a **subject/test pair** convention. Each behavior gets a scenario runner under `lib/tdd/<slug>/aN_subject.dart` and an acceptance test under `test/tdd/<slug>/aN_test.dart` that imports the subject through `package:zuraffa_ui/tdd/...`. Subjects carry a `// zfa:tdd: A1:hand` marker when a hand step preceded the first red certification, and both files carry `// ignore_for_file: depend_on_referenced_packages` because subjects import `flutter_test`, a dev dependency. The subject is where the scenario is mounted; the test asserts the observable outcome outside any guard.

Sources: [a1_subject.dart](lib/tdd/shadapp-missing-scaffoldmessenger/a1_subject.dart#L1-L33), [a1_test.dart](test/tdd/shadapp-missing-scaffoldmessenger/a1_test.dart#L1-L27)

Finally, the **receipts**: every engine action (`tdd_plan`, `tdd_gen`, `tdd_verify-red`, `tdd_make`) writes a `proof.v1` JSON receipt to `.zfa/receipts/` recording the command, target behavior, generator version, and a sha256 + byte count for every file it touched. Receipts are machine-local and intentionally uncommitted, while the committed artifacts (`artifacts.json` with per-behavior gen fingerprints, `journal.json` with phase/gate states, `traceability.md` bound to a `spec-hash`) form the durable, verifiable chain.

Sources: [2026-09-17T23-51-34.505962Z-tdd_verify-red-A2.json](.zfa/receipts/2026-09-17T23-51-34.505962Z-tdd_verify-red-A2.json#L1-L22), [artifacts.json](.specify/bugs/shadapp-missing-scaffoldmessenger/tdd/artifacts.json#L1), [journal.json](.specify/bugs/shadapp-missing-scaffoldmessenger/tdd/journal.json#L1-L30), [traceability.md](.specify/bugs/shadapp-missing-scaffoldmessenger/tdd/traceability.md#L1-L12)

## Driving the Loop: gen → verify-red → make → run

`zfa tdd run` drives each behavior through a deterministic per-behavior pipeline. The LLM's role is narrow: fix the code when zfa stops at an honest RED, handle escape hatches, and **re-dispatch — never continue by hand past a gate**.

```mermaid
flowchart TD
    S["behavior from test-list"] --> G["zfa tdd gen AN<br/>(generate test + subject)"]
    G --> V["zfa tdd verify-red AN<br/>(certify the red)"]
    V -->|classification=compile-error| FX1["LLM fixes compile error<br/>(assertions untouched)"]
    FX1 --> V
    V -->|certified red| M["zfa tdd make AN<br/>(smallest green)"]
    M -->|generation-error / not-certified-red| FX2["LLM implements minimal change"]
    FX2 --> M
    M --> R["refactor while green"]
    R -->|not-green / runner-error| FX3["LLM inspects + fixes"]
    FX3 --> R
    R --> D["done → run-state.json = green<br/>tasks.md ticked"]
```

Sources: [speckit.tdd.run.md](.specify/extensions/tdd/commands/speckit.tdd.run.md#L44-L76)

The loop's discipline is double-loop TDD: the outer loop (hours) picks acceptance behaviors from `spec.md` and keeps their tests red until the feature works end to end; the inner loop (minutes) drives unit behaviors from `plan.md` through red → smallest green → refactor → commit. A **valid red** fails because the behavior is missing — an assertion failure, a deliberate "not implemented" stub signal, or (only where the language requires the symbol to exist) a compile error followed by a re-run that records the assertion failure. A test that passes on first run triggers the **deliberate mutant** check: break the implementation in the smallest way that should violate the behavior, confirm the test now fails, restore exactly — if the test still passes with the mutant in place, the test is worthless and must be rewritten.

Sources: [tdd-loop-playbook.md](.specify/extensions/tdd/templates/tdd-loop-playbook.md#L19-L47), [tdd-loop-playbook.md](.specify/extensions/tdd/templates/tdd-loop-playbook.md#L94-L126)

Green is achieved by the smallest sufficient transformation — obvious implementation, fake-it-then-generalize, or triangulation — and "make it run, then make it right" is a legitimate state for exactly one cycle. Refactoring happens only on a green suite; if a refactor needs a test changed to stay green, it is a behavior change and needs its own list item and its own red. This repository's handoff records the escape hatches that matter in practice: `--re-certify` re-binds a behavior's red after subject edits (fixing `subject-drift` refusals), `--born-green` lets `make` proceed over a guard-only red, and `--timeout` must be raised (10+ minutes) because `make`'s internal target-test deadline defaults to 2 minutes and buckles under machine load.

Sources: [tdd-loop-playbook.md](.specify/extensions/tdd/templates/tdd-loop-playbook.md#L128-L152), [handoffs/2026-09-18-pr14-scaffoldmessenger-tdd-ci.md](handoffs/2026-09-18-pr14-scaffoldmessenger-tdd-ci.md#L40-L46)

## Verification: The Cold-Context Audit

`/speckit.tdd.verify` audits the feature's discipline and test strength **from cold context** — the auditor re-reads every file rather than trusting memory, because the gaps it hunts are exactly the ones the author's context fills in automatically. The audit answers five questions in order, and a failure in an earlier question makes the later ones less meaningful: Did the tests come first? Do they assert behavior? Would they catch a bug? Is every requirement covered? Are the tests worth keeping?

Sources: [tdd-test-quality-rubric.md](.specify/extensions/tdd/templates/tdd-test-quality-rubric.md#L9-L29)

Trust comes from **three independent evidence sources** whose agreement is the verdict; disagreement is itself a finding, and when the cycle log claims a red that git history contradicts, history wins:

| Source | Answers | Can be wrong because |
| --- | --- | --- |
| `tdd/cycle-log.md` | What the loop claims happened, with red output | It is self-reported |
| Git history for the feature branch | What order test and source files actually changed | Squashed or amended commits lose the order |
| The test and source files as they stand | What the tests actually assert today | It cannot show what came first |

Sources: [tdd-test-quality-rubric.md](.specify/extensions/tdd/templates/tdd-test-quality-rubric.md#L31-L44)

Test-first evidence is classified per behavior — `PROVEN` (red recorded *and* history corroborates the order), `LIKELY` (red recorded but history cannot corroborate), `TEST_AFTER`, `NO_TEST`, or `NOT_APPLICABLE` for characterization baselines. The smell rubric then grades every new or changed test file against a fixed-severity catalogue: HIGH smells (assertion-free, tautological, vacuous, self-approving snapshot, always-skipped) mean the test proves nothing; MED smells (implementation-coupled, non-deterministic, magic values) mean decay. The audit also verifies the diff did not weaken *existing* tests — removed or loosened assertions, skips, narrowed filters — reported with `file:line` and before/after as the highest-signal findings.

Sources: [tdd-test-quality-rubric.md](.specify/extensions/tdd/templates/tdd-test-quality-rubric.md#L46-L56), [tdd-test-quality-rubric.md](.specify/extensions/tdd/templates/tdd-test-quality-rubric.md#L70-L78), [tdd-test-quality-rubric.md](.specify/extensions/tdd/templates/tdd-test-quality-rubric.md#L96-L119)

The verdict **fails closed** — missing evidence is never "pass by default": `PASS` requires every behavior PROVEN/LIKELY, no HIGH smells, end-to-end coverage of every criterion, and mutation survivors triaged; `PASS_WITH_GAPS` lists weak evidence individually; `FAIL` follows from any HIGH smell, any TEST_AFTER/NO_TEST behavior, or any surviving mutant inside a DONE behavior; `BLOCKED` means the audit could not run at all.

Sources: [tdd-test-quality-rubric.md](.specify/extensions/tdd/templates/tdd-test-quality-rubric.md#L189-L199)

The engine's own gate verdicts translate directly into action: `passed` (exit 0) proves the discipline; `preflight_red` means verify correctly refuses to audit a red suite — send the user back to `/speckit.tdd.run`; a survived mutant (exit 1) appends one remediation task per survivor ("strengthen `<test>` to kill `<mutant>`") unless `--no-tasks` is passed; exit 2/3 is grammar or contract drift to be reported verbatim. Remediation loops back through `/speckit.tdd.run` and is capped at three passes. The repository's own sync audit demonstrates the cold-context ideal in prose: an **independence disclosure** states the audit was executed by a different session than the one that performed the merge, with fresh red reproduction rather than copied evidence.

Sources: [speckit.tdd.verify.md](.specify/extensions/tdd/commands/speckit.tdd.verify.md#L37-L67), [verification.md](tdd/verification.md#L18-L22)

## Mutation Testing: Measuring That Tests Bite

Coverage says a line ran; **mutation testing says a change to that line would have been caught** — the only mechanical answer to "are these tests real", and the thing that catches tautologies and vacuous assertions that read fine. This repository carries `mutation_test: ^1.8.1` as a dev dependency, and the profile records `mutation: 'dart run mutation_test'`. The gate is driven by `zfa tdd verify --feature <slug> --runner flutter`, which scopes the run to the feature's TDD subjects (a whole-repo run is a CI job, not an audit step) and executes each behavior's test file as a preflight before mutating.

Sources: [pubspec.yaml](pubspec.yaml#L46), [tdd-profile.md](.specify/memory/tdd-profile.md#L14-L31), [tdd-test-quality-rubric.md](.specify/extensions/tdd/templates/tdd-test-quality-rubric.md#L137-L150)

```mermaid
flowchart LR
    A["zfa tdd verify --runner flutter"] --> B["preflight: suite green?<br/>(per-behavior test files)"]
    B -->|red| C["gate: preflight_red<br/>(refuses to audit)"]
    B -->|green| D["dart run mutation_test<br/>(scoped to subjects)"]
    D --> E["restore subjects<br/>(never tests)"]
    E --> F{"survivors?"}
    F -->|0| G["gate: pass<br/>score + killed/survived/timed_out"]
    F -->|n| H["gate: fail<br/>remediation tasks per survivor"]
```

The worked example's verification report shows a complete gate pass: **killed 8 / survived 0 / timed_out 0**, mutation score `1.0000`, 373 seconds, `restoration_verified: true` over the four subject files (restoration scope is subjects only, never tests), and a mutation report path under `.dart_tool/zfa/tdd-verify-report/`. The report also binds evidence cryptographically — a `spec_hash` plus a per-behavior `subject_hash` — so a spec edited after planning, or a subject edited after certification, is detectable drift rather than silent staleness.

Sources: [verification.md](.specify/bugs/shadapp-missing-scaffoldmessenger/tdd/verification.md#L5-L13), [verification.md](.specify/bugs/shadapp-missing-scaffoldmessenger/tdd/verification.md#L35-L60), [traceability.md](.specify/bugs/shadapp-missing-scaffoldmessenger/tdd/traceability.md#L3-L12)

Where no mutation tool exists — or as a supplement on the highest-risk behaviors — the rubric prescribes **deliberate mutants**: make one small change that should violate the behavior, run the test (it must fail), restore exactly, re-run the suite, and record the mutant. The repository's upstream-sync audit is the canonical example, and it also shows that an *invalid* mutant is discarded rather than counted:

| Mutant | Change | Killer | Result |
| --- | --- | --- | --- |
| A | Replace the `name: zuraffa_ui` survival marker in `pubspec.yaml` | Fork-owned marker guard (`FORK_OWNED_GUARD=FAIL`) | KILLED |
| B1 | Delete a header comment line from the alias map | — (no behavioral change; invalid mutant, discarded) | INVALID |
| B2 | Delete `typedef ZfaState = ShadState;` from the generated alias map | `zfa_alias_coverage_test.dart` fails | KILLED |

Sources: [verification.md](tdd/verification.md#L65-L79)

## Worked Example: The ScaffoldMessenger Lane

The lane's full lifecycle is preserved in the `shadapp-missing-scaffoldmessenger` bug workflow, driven by zfa v6.3.0. A GitHub issue ("ZuraffaApp provides no ScaffoldMessenger") was fetched into `.specify/bugs/`, specified with four acceptance criteria (each scenario marked `**Type**: acceptance`), planned into behaviors A1–A4, and driven behavior-by-behavior: `gen` produced the subject/test pairs, `verify-red` certified each red (the earliest receipts even record the profile-format failure that motivated the machine-readable `single:` key), `make` produced the green, and the run-state file tracks each behavior's state. The engine's own run journal honestly records the phase-2 refactor dead-end (`result=runner-error stopped_at=A1:refactor`) rather than papering over it — while `run-state.json` shows A1/A3/A4 green and A2 pending, and the final `verification.md` shows the gate passing with mutation 1.0000.

Sources: [handoffs/2026-09-18-pr14-scaffoldmessenger-tdd-ci.md](handoffs/2026-09-18-pr14-scaffoldmessenger-tdd-ci.md#L7-L19), [run-state.json](.specify/bugs/shadapp-missing-scaffoldmessenger/tdd/run-state.json#L1-L10), [04-engine-receipt.json](.specify/bugs/shadapp-missing-scaffoldmessenger/tdd/04-engine-receipt.json#L1-L20), [cycle-log.md](.specify/bugs/shadapp-missing-scaffoldmessenger/tdd/cycle-log.md#L5-L26)

Two publishing-hygiene facts make the lane safe to keep in-tree. First, `.pubignore` (which replaces `.gitignore` for `dart pub publish`) excludes both `lib/tdd` and `test/tdd`, so consumers never resolve test-runner code and pana sees no test-only import under `lib/`. Second, the TDD lane is exempted in the import-hygiene gate's `EXCLUDED_FILES` because subjects legitimately import `material.dart`/`flutter_test` — the mechanics of that gate are covered in [Local CI Runner and Import Hygiene Gates](26-local-ci-runner-and-import-hygiene-gates). On CI, the lane's tests simply run as part of the ordinary suite (`flutter test --concurrency=2 -r github --fail-fast` over the whole `test/` tree).

Sources: [.pubignore](.pubignore#L15-L21), [handoffs/2026-09-18-pr14-scaffoldmessenger-tdd-ci.md](handoffs/2026-09-18-pr14-scaffoldmessenger-tdd-ci.md#L52-L53), [flutter-test.yaml](.github/workflows/flutter-test.yaml#L53-L55)

## Troubleshooting and Operational Realities

The handoff record is unusually candid about what breaks, and each entry has a defined fix:

| Symptom | Cause | Fix |
| --- | --- | --- |
| `verify-red`/`make` stop: "no `single` command template found" | Profile used the legacy frontmatter shape, unterminated | Add a machine-readable `single:` key (or `- Single test:` bullet) to `tdd-profile.md` |
| `make` outcome `runner-error` under load | Internal target-test deadline defaults to 2 min | Pass `--timeout 10` or more to `make`/`verify-red` |
| Acceptance-lane `make` refuses guard-only tests (`VACUOUS-GREEN`) | Guard assertions alone prove nothing | Hand-delta: keep the guard-red certification, write real assertions outside the guard in `test/tdd/<slug>/aN_test.dart` |
| Widget-lane `gen` refused | Behaviors booting a ZuraffaApp shell need the package itself | Route the scenario as `**Type**: acceptance` instead of `widget` |
| `verify` → `gate: not_assessed` ("Could not find package mutation_test") | Mutation tool not installed | `dart pub add dev:mutation_test`, then `zfa tdd verify --runner flutter` |
| `make` refuses with `subject-drift` | Subject edited after certification | `zfa tdd verify-red AN --re-certify`, then `make AN --born-green` |
| `run` stops at `A1:refactor` with `runner-error` | `zfa build` hard-fails on this repo's `build.yaml` (no zorphy builder) — upstream zfa#1709 | Wait for upstream; behaviors themselves are green in `run-state.json` |
| Reds on 6 `ShadSheet` expandable goldens locally | Known local baseline drift (0.17–0.25%); ubuntu CI passes | Do not chase; zfa tolerates them as pre-existing |

Sources: [handoffs/2026-09-18-pr14-scaffoldmessenger-tdd-ci.md](handoffs/2026-09-18-pr14-scaffoldmessenger-tdd-ci.md#L40-L52)

Two structural notes complete the picture. The `zfa` binary itself is **not vendored in this repository** — it is an external engine (v6.3.0 at the time of the worked example) invoked from the developer's PATH, which is why every command doc re-checks for it before dispatching. And the machine-local `.zfa/` receipts directory is intentionally untracked; whether to gitignore it is a standing decision recorded in the handoff. For the broader workflow this lane sits inside — spec templates, task ordering, and the bug/chore pipelines that consume it — see [Spec-Driven Development Workflow and Templates](24-spec-driven-development-workflow-and-templates); for the agent-skill wrappers that expose these commands to coding agents, see [Agent Skills and Documentation Site](28-agent-skills-and-documentation-site).