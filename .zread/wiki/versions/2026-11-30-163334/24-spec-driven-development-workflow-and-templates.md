This page documents the **spec-driven development (SDD) control plane** that governs how work enters, is refined, and is released in `zuraffa_ui`: the `.specify/` directory, the seven installed extensions, the six document templates, and the hook graph that turns a one-line feature description into a reviewed, test-first, released change. It is the map you read before touching `/speckit-*`; the mechanics of the red-green loop itself live in [TDD Lane, Verification and Mutation Testing](25-tdd-lane-verification-and-mutation-testing), and the agent-facing skill surface in [Agent Skills and Documentation Site](28-agent-skills-and-documentation-site).

## The Shape of the Control Plane

Spec Kit is a **template-and-hook engine**, not a build system. Nothing in `.specify/` compiles or executes product code; it stores markdown templates, a hook registry, and shell resolvers. The engine's contract is narrow and stable: a command loads a template, fills placeholders from the feature description, writes artifacts under `specs/<NNN>-<slug>/`, and then fires the hooks registered for that phase. Everything opinionated about *this* repository's process is expressed as data — YAML hook entries and extension manifests — rather than as edits to the core commands.

Three configuration files establish the runtime identity. `init-options.json` records that the project was initialized for the **kimi** integration with `sh` scripts, skills mode enabled, and **sequential** feature numbering. `integration.json` pins spec-kit `0.12.8` and the `kimi` invoke separator (`-`, so `speckit.git.commit` surfaces as `/speckit-git-commit`). `extensions.yml` lists the seven installed extensions and the full hook graph.

Sources: [init-options.json](.specify/init-options.json#L1-L9), [integration.json](.specify/integration.json#L1-L15), [extensions.yml](.specify/extensions.yml#L1-L10)

The pipeline below is the *effective* order after hooks are applied. Solid arrows are core spec-kit commands; dotted arrows are the mandatory gates that can halt the run.

```mermaid
flowchart TD
    A["/speckit.specify"] --> B["/speckit.clarify"]
    B --> C["/speckit.plan"]
    C --> D["/speckit.tasks"]
    D --> E["/speckit.tdd.plan"]
    E --> F["/speckit.tdd.run · MANDATORY"]
    F --> G["/speckit.implement"]
    G --> H["/speckit.tdd.verify"]
    H --> I["/speckit.analyze"]
    I --> J["forklift pool PR"]

    A -. "before: git.feature (mandatory)<br/>after: git.commit" .-> A
    D -. "after: git.commit + tdd.plan" .-> D
    F -. "gym.gate (optional)" .-> F
    G -. "before: git.commit + gym.gate<br/>after: git.commit + tdd.verify" .-> G
```

The single non-negotiable edge is `tdd.run` at `before_implement`: its `optional` flag is `false`, and the extension manifest explains why in a comment — spec-kit only *waits* for a hook whose optional flag is false, and an optional pre-hook merely prints an offer while `/speckit.implement` writes the whole feature in the same run. That is the exact failure the hook exists to prevent.

Sources: [extensions.yml](.specify/extensions.yml#L45-L57), [extension.yml](.specify/extensions/tdd/extension.yml#L41-L49)

## Repository Layout and Artifact Ownership

The `.specify/` tree separates *engine state* (what is installed, which integration, which branch conventions) from *authoring inputs* (templates) and *per-feature outputs* (which live outside `.specify/`, under `specs/`). This split matters operationally: `.specify/` is reproducible from the manifests, while `specs/` is the durable project record.

```text
.specify/
├── init-options.json          # integration=kimi, sh, sequential numbering, skills mode
├── integration.json           # speckit 0.12.8, kimi manifest binding
├── extensions.yml             # 7 extensions + the full before_/after_ hook graph
├── extensions/                # one directory per extension: extension.yml + commands/
│   ├── bug/  chore/  gh-triage/  git/  gym/  spec-stats/  tdd/
├── integrations/              # per-integration file manifests with sha256 pins
├── memory/
│   ├── constitution.md        # project principles (currently unfilled template)
│   └── tdd-profile.md         # detected test stack + verified commands
├── scripts/bash/              # check-prerequisites, create-new-feature, setup-plan, setup-tasks
├── templates/                 # spec, plan, tasks, checklist, constitution
└── workflows/                 # workflow-registry.json + speckit/workflow.yml

specs/<NNN>-<slug>/            # the feature record (outside .specify/)
├── spec.md  plan.md  tasks.md
├── research.md  data-model.md  contracts/  quickstart.md
├── checklists/requirements.md
└── tdd/  test-list.md  cycle-log.md  verification.md
```

Sources: [workflow-registry.json](.specify/workflows/workflow-registry.json#L1-L13), [spec-template.md](.specify/templates/spec-template.md#L1-L10), [tdd-test-list-template.md](.specify/extensions/tdd/templates/tdd-test-list-template.md#L12-L25)

Three features exist today — `1099-zfa-components-zuraffaapp`, `1100-uinode-system`, `1101-app-shell-router-rows` — and each carries the full artifact set, which is the evidence that the template chain is actually followed rather than merely installed.

Sources: [spec.md](specs/1099-zfa-components-zuraffaapp/spec.md#L1-L15), [quickstart.md](specs/1100-uinode-system/quickstart.md#L1-L10), [plan.md](specs/1101-app-shell-router-rows/plan.md#L117-L133)

## The Six Templates

Templates are the *contract* between a human's intent and the artifact a reviewer reads. Each one is deliberately placeholder-driven, with HTML comments marking `ACTION REQUIRED` regions so an agent knows exactly which spans must be replaced rather than copied.

| Template | Produces | Mandatory sections | Distinctive constraint |
|---|---|---|---|
| `spec-template.md` | `spec.md` | User Scenarios, Requirements, Success Criteria | Prioritized, independently testable stories; `[NEEDS CLARIFICATION]` allowed |
| `plan-template.md` | `plan.md` | Technical Context, Constitution Check, Project Structure | Constitution gate must pass *before* Phase 0 and be re-checked after Phase 1 |
| `tasks-template.md` | `tasks.md` | Setup, Foundational, per-story phases, Polish | `[P]` = parallel-safe; exact file paths in every task |
| `checklist-template.md` | `checklists/*.md` | Numbered `CHK###` items by category | Sequential numbering for reference |
| `constitution-template.md` | `memory/constitution.md` | Core Principles, Governance | Versioned + ratified + last-amended footer |
| `tdd-test-list-template.md` | `tdd/test-list.md`, `cycle-log.md` | Frontmatter, behavior tables, cycle log | List is rewritable; log is **append-only** |

Sources: [spec-template.md](.specify/templates/spec-template.md#L11-L24), [plan-template.md](.specify/templates/plan-template.md#L39-L43), [tasks-template.md](.specify/templates/tasks-template.md#L16-L27), [checklist-template.md](.specify/templates/checklist-template.md#L23-L33), [constitution-template.md](.specify/templates/constitution-template.md#L43-L50)

The tasks template encodes the **MVP-first** delivery model structurally: Phase 1 is setup, Phase 2 is *blocking* foundational work, then one phase per user story in priority order, each ending in a checkpoint asserting independent testability. The template's own guidance is explicit that no user story work may begin until Phase 2 completes.

Sources: [tasks-template.md](.specify/templates/tasks-template.md#L58-L73), [tasks-template.md](.specify/templates/tasks-template.md#L213-L229)

## The Constitution Gate and the TDD Stack Profile

Two files in `memory/` do the normative work. `constitution.md` is the authority that `/speckit.analyze` treats as non-negotiable — conflicts are automatically CRITICAL and require adjusting the spec, plan, or tasks rather than reinterpreting the constitution. In this repository the file is still the **unfilled template**: every principle is a `[PLACEHOLDER]`. The practical consequence is documented in the 1101 plan, which records that no repo-specific gates exist and instead binds the work to fleet-level rules (fix-once at package level, test concurrency = 2, fork surface preserved, PR through the forklift pool).

Sources: [constitution.md](.specify/memory/constitution.md#L1-L10), [SKILL.md](.agents/skills/speckit-analyze/SKILL.md#L59-L63), [plan.md](specs/1101-app-shell-router-rows/plan.md#L50-L61)

`tdd-profile.md` is the machine-readable answer to "what commands does the loop run here?". It is *detected*, not authored: it records `detected_at: afc9569`, ecosystem `dart`, and a verified command set. The `verified` list is the important field — only `[single, file, suite, acceptance, mutation]` are confirmed, and `coverage`, `property`, `contract`, and `watch` are explicitly `null`, meaning a behavior of those kinds cannot be planned until the tool exists.

| Profile field | Value |
|---|---|
| runner / suite | `flutter test` / `flutter test` |
| single | `flutter test {file} --plain-name "{name}"` |
| mutation | `dart run mutation_test` |
| test_glob | `test/**/*_test.dart` |
| exemplar (unit) | `test/src/components/button_test.dart` |
| exemplar (acceptance) | `test/identified/barrel_surface_test.dart` |
| verified | single, file, suite, acceptance, mutation |
| suite_baseline | green (71 s) |

Sources: [tdd-profile.md](.specify/memory/tdd-profile.md#L1-L32)

## The Seven Extensions

Extensions are the unit of process composition. Each is a directory with an `extension.yml` manifest declaring `provides.commands` and `hooks`, plus a `commands/` folder of prompt files. The set installed here spans the whole lifecycle rather than a single phase.

| Extension | Version | Role | Notable requirement |
|---|---|---|---|
| `git` | 1.0.0 | Branch creation, numbering, validation, auto-commit | `speckit_version >= 0.2.0` |
| `tdd` | 1.1.2 | Red-green-refactor loop, test lists, mutation audit | `>= 0.11.9` (first to *invoke* mandatory hooks) |
| `bug` | 1.1.0 | Assess → issue → fix → test → PR, per-bug reports | consumes all four `tdd` commands |
| `chore` | 1.0.0 | Maintenance work through the same workflow | constitution-aware |
| `gh-triage` | 1.1.1 | Classify issues and **delegate** to bug/chore/specify | requires `gh` + `jq` |
| `gym` | 1.0.0 | Operator warmup, graded exercises, gate | `before_implement` gate hook |
| `spec-stats` | 1.2.0 | Portfolio dashboard + open/not-green/reconcile/runs views | requires `node` |

Sources: [extension.yml](.specify/extensions/git/extension.yml#L1-L16), [extension.yml](.specify/extensions/tdd/extension.yml#L1-L18), [extension.yml](.specify/extensions/bug/extension.yml#L1-L23), [extension.yml](.specify/extensions/chore/extension.yml#L1-L18), [extension.yml](.specify/extensions/gh-triage/extension.yml#L1-L20), [extension.yml](.specify/extensions/gym/extension.yml#L1-L16), [extension.yml](.specify/extensions/spec-stats/extension.yml#L1-L19)

`gh-triage` is architecturally the most interesting: it never stores work itself. Its manifest states the routing rule as a hard constraint — bugs go to `bug.fetch` under `.specify/bugs/`, chores to `chore.fetch` under `.specify/chores/`, and only genuine features reach `speckit.specify` and `specs/`. That single rule is what keeps `specs/` a feature record rather than a dumping ground.

Sources: [extension.yml](.specify/extensions/gh-triage/extension.yml#L3-L8), [extension.yml](.specify/extensions/gh-triage/extension.yml#L21-L40)

## The Hook Graph

Hooks are declared twice — once in the extension manifest (the capability) and once in `.specify/extensions.yml` (the installation decision). The second file is authoritative at runtime, which is why opting out of the TDD loop is a one-line `enabled: false` edit rather than an uninstall. Every entry carries `extension`, `command`, `enabled`, `optional`, `priority`, `prompt`, `description`, and `condition`; commands are invoked with dots replaced by hyphens.

| Phase | Hook | Optional | Effect |
|---|---|---|---|
| `before_constitution` | `git.initialize` | **no** | Repository must exist first |
| `before_specify` | `git.feature` | **no** | Branch created before any prose |
| `after_specify` | `git.commit` | yes | Checkpoint the spec |
| `before_plan` / `after_plan` | `git.commit` | yes | Checkpoint around planning |
| `after_tasks` | `git.commit`, then `tdd.plan` | yes | Commit, then derive the test list |
| `before_implement` | `git.commit`, `gym.gate`, `tdd.run` | **tdd.run: no** | Blocks implementation until behaviors are RED |
| `after_implement` | `git.commit`, `tdd.verify` | yes | Commit, then audit test strength |
| `before/after_analyze` | `git.commit` | yes | Checkpoint the read-only analysis |

Sources: [extensions.yml](.specify/extensions.yml#L11-L57), [extensions.yml](.specify/extensions.yml#L76-L93), [SKILL.md](.agents/skills/speckit-specify/SKILL.md#L19-L52)

The `after_tasks` ordering is load-bearing: `git.commit` runs at `priority: 10` and `tdd.plan` also at `priority: 10`, but the TDD hook *rewrites* `tasks.md` — reordering it so every behavior has a failing test before its implementation. Committing first means the reorder is a separate, reviewable diff. The 1101 `tasks.md` shows the result: behavior tasks are marked `⚙` and physically precede their implementation tasks.

Sources: [extensions.yml](.specify/extensions.yml#L12-L29), [tasks.md](specs/1101-app-shell-router-rows/tasks.md#L6-L12), [tasks.md](specs/1101-app-shell-router-rows/tasks.md#L30-L47)

## Resolution, Numbering, and Branch Mechanics

Commands never guess where a feature lives. `check-prerequisites.sh` is the single resolver: it emits `FEATURE_DIR` and `AVAILABLE_DOCS` as JSON, validates that `plan.md` exists (and `tasks.md` when `--require-tasks` is passed), and in `--paths-only` mode performs pure resolution with `--no-persist` to avoid the `feature.json` write side effect. The resolution order is `SPECIFY_FEATURE_DIRECTORY`, then `.specify/feature.json`, and an error if neither is set — the TDD template generalizes this to "any path may live outside `specs/`".

Sources: [check-prerequisites.sh](.specify/scripts/bash/check-prerequisites.sh#L1-L20), [check-prerequisites.sh](.specify/scripts/bash/check-prerequisites.sh#L81-L138), [tdd-test-list-template.md](.specify/extensions/tdd/templates/tdd-test-list-template.md#L27-L35)

Numbering is sequential by configuration, and `create-new-feature.sh` implements the scan: it walks `specs/*`, matches `^[0-9]{3,}-`, explicitly **excludes** timestamp-shaped directories (`^[0-9]{8}-[0-9]{6}-`), and takes the maximum. Branch naming is derived from the description with stop-word filtering, a 3-word default cap extended to 4 when exactly four meaningful words survive, and a POSIX-safe acronym check (the comment notes `grep -w` is used instead of bash 4+ `^^` because macOS ships bash 3.2).

Sources: [create-new-feature.sh](.specify/scripts/bash/create-new-feature.sh#L93-L114), [create-new-feature.sh](.specify/scripts/bash/create-new-feature.sh#L136-L183), [git-config.yml](.specify/extensions/git/git-config.yml#L4-L15)

## Worked Example: Feature 1101 End to End

Feature 1101 is the cleanest illustration because every artifact is present and the chain is auditable. The `spec.md` opens with a **Context** section that names three consumer-visible defects and states the dependency rule ("a defect in a shared package is fixed in the package, once"), then defines four user stories — three at P1 — each with an *Independent Test* and numbered Given/When/Then acceptance scenarios. The requirements are grouped under headings (`Router-capable shell`, `Rows for self-painting surfaces`) with stable `FR-###` identifiers that later artifacts cite verbatim.

Sources: [spec.md](specs/1101-app-shell-router-rows/spec.md#L11-L30), [spec.md](specs/1101-app-shell-router-rows/spec.md#L34-L62), [spec.md](specs/1101-app-shell-router-rows/spec.md#L164-L199)

The quality gate runs immediately after generation. `/speckit-specify` writes `checklists/requirements.md` from the checklist structure and iterates up to three times; 1101's record shows **Iteration 1 — all 16 items pass**, followed by a "Deliberate decisions" block that a reviewer can challenge. Two of those decisions are worth internalizing as house style: terms stay **descriptive, not named** (the spec says "certified app shell" and "row primitive", never `ZuraffaApp` or `ShadItem`, so the plan stays free to choose the surface), and **assumptions carry the load-bearing decisions** rather than leaving silent gaps.

Sources: [SKILL.md](.agents/skills/speckit-specify/SKILL.md#L143-L200), [requirements.md](specs/1101-app-shell-router-rows/checklists/requirements.md#L36-L57)

Planning then runs Phase 0 and Phase 1. The 1101 plan's **Constitution Check** is a five-row table mapping each fleet rule to its evidence, and its research file records five numbered findings (R1–R5) in which R2 is explicitly labelled the *decisive constraint*: `RouterConfig` carries only four fields and `Navigator.observers` is final, so the shell cannot inject its route observer on the router path. The plan records the rejected alternative (wrapping the consumer's delegate) with the reason, which is exactly what the template's Complexity Tracking table is for.

Sources: [plan.md](specs/1101-app-shell-router-rows/plan.md#L50-L61), [research.md](specs/1101-app-shell-router-rows/research.md#L27-L55), [plan.md](specs/1101-app-shell-router-rows/plan.md#L159-L165)

The TDD artifacts close the loop. `tdd/test-list.md` assigns stable behavior ids `A1`–`A12` (outer/acceptance) and `U1`–`U2` (inner/unit), each traced to an `FR-###`, plus a characterization section (`C1`–`C2`) for existing green tests and an explicit **Loop order**. `tdd/cycle-log.md` is append-only evidence. `tdd/verification.md` delivers a **PASS** verdict with a test-first evidence audit, a test-smell section, mutation reasoning, and a criterion-to-evidence table.

Sources: [test-list.md](specs/1101-app-shell-router-rows/tdd/test-list.md#L7-L22), [test-list.md](specs/1101-app-shell-router-rows/tdd/test-list.md#L35-L56), [verification.md](specs/1101-app-shell-router-rows/tdd/verification.md#L1-L23), [tdd-test-list-template.md](.specify/extensions/tdd/templates/tdd-test-list-template.md#L78-L95)

## Authoring a Feature: Operator Checklist

Run the commands in order and do not skip the gates — each one exists because a specific failure mode was observed.

1. `/speckit.specify "<description>"` — the `before_specify` hook creates the branch first; the command creates `specs/<NNN>-<slug>/spec.md` and `checklists/requirements.md`, then persists the resolved directory to `.specify/feature.json`.
2. `/speckit.clarify` — up to five targeted questions, encoded back into the spec. The skill warns that skipping it increases downstream rework risk.
3. `/speckit.plan` — fills Technical Context, runs the Constitution Check, then Phase 0 `research.md` and Phase 1 `data-model.md` / `contracts/` / `quickstart.md`, re-checking the constitution after design.
4. `/speckit.tasks` — generates the story-grouped `tasks.md`; the `after_tasks` hook commits and then offers `tdd.plan`.
5. `/speckit.tdd.plan` — derives `tdd/test-list.md` and makes test tasks mandatory and correctly ordered.
6. `/speckit.tdd.run` — **mandatory**; drives each behavior red → green → refactor and ticks `tasks.md` as it goes.
7. `/speckit.implement` — now covers only the non-behavior work.
8. `/speckit.tdd.verify` → `/speckit.analyze` → PR through the forklift pool.

Sources: [SKILL.md](.agents/skills/speckit-specify/SKILL.md#L79-L110), [SKILL.md](.agents/skills/speckit-clarify/SKILL.md#L55-L70), [SKILL.md](.agents/skills/speckit-plan/SKILL.md#L55-L67), [SKILL.md](.agents/skills/speckit-tasks/SKILL.md#L65-L87), [extension.yml](.specify/extensions/tdd/extension.yml#L20-L54)

Two operational cautions. First, the bundled `workflows/speckit/workflow.yml` describes a *generic* specify → plan → tasks → implement cycle with review gates and an advisory `any:` integration list — it is a compatibility hint, not the authoritative order for this repo; `.specify/extensions.yml` is. Second, the git extension's `git-config.yml` ships `auto_commit.default: false` with every per-command entry disabled, so the auto-commit hooks you see registered in `extensions.yml` are the *offers* the agent surfaces, not unattended commits.

Sources: [workflow.yml](.specify/workflows/speckit/workflow.yml#L9-L28), [git-config.yml](.specify/extensions/git/git-config.yml#L27-L43), [SKILL.md](.agents/skills/speckit-plan/SKILL.md#L69-L102)

## Where to Go Next

The TDD hook is the spine of this workflow, and its loop, evidence rules, and mutation audit are documented in [TDD Lane, Verification and Mutation Testing](25-tdd-lane-verification-and-mutation-testing). The gates that protect the repository from bad merges — `scripts/local_ci.sh`, import hygiene, and analysis options — are covered in [Local CI Runner and Import Hygiene Gates](26-local-ci-runner-and-import-hygiene-gates), while the fork-boundary rules that the constitution check defers to are in [Upstream Sync Policy and Fork-Owned File Protection](27-upstream-sync-policy-and-fork-owned-file-protection). For the skill files that expose these commands to agents, see [Agent Skills and Documentation Site](28-agent-skills-and-documentation-site), and for the architecture the specs describe, start from [Package Architecture and the Fork Lineage Model](11-package-architecture-and-the-fork-lineage-model).