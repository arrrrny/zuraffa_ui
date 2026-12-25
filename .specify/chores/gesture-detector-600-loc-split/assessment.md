# Chore Assessment: Split `gesture_detector.dart` (624 LOC) into cohesive ≤600-LOC part files

- **Slug**: gesture-detector-600-loc-split
- **Created**: 2026-12-25T19:20:00Z
- **Source**: pasted text — arrrrny/zuraffa_ui issue #320 ("refactor: split gesture_detector.dart (624 LOC) into cohesive <=600-LOC part files"), parent epic #286
- **Verdict**: in scope
- **Size**: small — one 624-LOC file split into a root + one part file; zero API/behavior change; one manifest touch

## Report (verbatim or summarized)

Issue #320 asks for a **1-PR-sized split** to bring `lib/src/utils/gesture_detector.dart` (**624 LOC**) under the ecosystem's strict **600-LOC ceiling** on hand-written `.dart` files. Rigid plan: (1) keep `gesture_detector.dart` as the single library root so **zero** public import paths, exported symbols, or API signatures change; (2) extract cohesive sibling `part`/`part of` files under `lib/src/utils/gesture_detector/` (target **200–500 LOC** per resulting file; hard cap **600 LOC**), grouping by single responsibility using the verified symbols; (3) update mutation/inventory manifests atomically; (4) verify with the listed commands.

Verified symbols on `master` (this checkout, pre-flight): `ShadHoverStrategies` (line 8), `ShadHoverStrategy` enum (line 55), `ShadGestureDetector` widget (line 78), `_ShadGestureDetectorState` (line 256). The file is 624 LOC and has **no existing `part` directives** — it is a single self-contained library. The split has not landed: no `lib/src/utils/gesture_detector/` directory, no `Closes #320` commit on `master`, no PR on `feat/issue-320` (pre-flight dedup, this run).

## Summary

A pure refactor: split `lib/src/utils/gesture_detector.dart` (624 LOC) so no hand-written file exceeds the 600-LOC ceiling, using `part`/`part of` under `lib/src/utils/gesture_detector/`, keeping `gesture_detector.dart` as the single library root. Zero public API, behavioral, or import-path changes. This is a chore (maintenance refactor), not a bug or feature.

## Constitution Check

`.specify/memory/constitution.md` is an **unfilled scaffold** (placeholder principals), not a ratified constitution — no operative principle binds this chore. The binding rules are the fleet `AGENTS.md` (fleet hard rules: never merge by hand, work in a `/tmp` clone keyed by the pool task id, bounded commands, TDD gate, skills sync) and this repo's `AGENTS.md` (fork sync policy vs `nank1ro/flutter-shadcn-ui`, local CI via `scripts/local_ci.sh`, test concurrency cap 2, no generated-file edits). The approach honors all of them: `/tmp` clone, bounded commands, pure refactor with no logic change, no generated files touched, no merge by hand.

## Affected Paths

- `lib/src/utils/gesture_detector.dart` (624 → ~257 LOC) — library root; keeps imports, gains one `part` directive, and keeps the cohesive public surface: `ShadHoverStrategies`, `ShadHoverStrategy`, `ShadGestureDetector`.
- `lib/src/utils/gesture_detector/gesture_detector_state.dart` (new, ~369 LOC) — `part of '../gesture_detector.dart';` + the moved `_ShadGestureDetectorState` class, verbatim body, no logic change.
- `mutation-scope.xml` — register the new part file; add its mirror test slice (`test/src/utils`) to the sweep command so the manifest stays internally consistent (files ↔ mirror command) per the issue's acceptance ("so mutation inventory stays 100% covered"). `mutation-weights.txt` is NOT committed — skipped per "(if committed)".
- `coverage-floor.txt` (62) — coverage must stay ≥62% (pure refactor; unchanged, measured to confirm).
- `.specify/chores/gesture-detector-600-loc-split/assessment.md` — this assessment (repo convention: the landed #311 PR committed its assessment in the same commit).

## Proposed Approach

**Preferred**: two-part split that satisfies the acceptance's numeric target for *every* file named in it (including `gesture_detector.dart`):

- `lib/src/utils/gesture_detector.dart` (root, ~257 LOC): imports + blank + `part 'gesture_detector/gesture_detector_state.dart';` + blank + `ShadHoverStrategies` + `ShadHoverStrategy` + `ShadGestureDetector` (the cohesive public API). Stays the library root and the public entrypoint for these symbols.
- `lib/src/utils/gesture_detector/gesture_detector_state.dart` (new, ~369 LOC): `part of '../gesture_detector.dart';` + the moved `_ShadGestureDetectorState` class, verbatim.

Why this shape: `_ShadGestureDetectorState` is a single class — Dart cannot split one class declaration across part files without refactoring logic (forbidden by the issue), so the state must whole in one part. The total is 624 LOC; the root keeps the cohesive public surface (~257) and the implementation (~369) in one part. All files land in 200–500 and ≤600. Zero API/behavior/import-path change: parts share the library scope, and `gesture_detector.dart` remains the root the public imports resolve through.

**Alternatives** (rejected): (b) thin root + two parts — fails the acceptance's 200–500 target for `gesture_detector.dart` itself and/or splits the state class (logic refactor, forbidden); (c) splitting the state class across parts — refactors logic, forbidden.

**Paths likely to change**:
- `lib/src/utils/gesture_detector.dart` (edit: drop the state class, add one `part` directive after the imports)
- `lib/src/utils/gesture_detector/gesture_detector_state.dart` (new: `part of` + moved class, verbatim)
- `mutation-scope.xml` (register new file + mirror test slice `test/src/utils` in the sweep command)
- `.specify/chores/gesture-detector-600-loc-split/assessment.md` (this assessment, per repo convention)

**Verification to run** (issue's commands, with the documented #311 toolchain adaptations):
- `wc -l lib/src/utils/gesture_detector.dart lib/src/utils/gesture_detector/*.dart` — all ≤600, in 200–500.
- Format: the issue's literal `flutter format --output=none --set-exit-if-changed .` **does not exist** on Flutter 3.50.1 (exit 64, "Could not find a command named format"; established by the landed #311, commit 5c337009). Working equivalent: `dart format --output=none --set-exit-if-changed .` (dart format 3.14.0 — the formatter `flutter format` wrapped). Documented in PR body, not silently swapped.
- `flutter analyze --fatal-infos` — clean.
- `dart run api_summary --check` — **red on pristine master before any change** (measured: exit 1, pre-existing barrel-export gaps — `ShadButtonSize`/`ShadTheme`/`_*$Theme` types not exported from `zuraffa_ui.dart`; none gesture-related; no CI invokes it). Post-change must show **zero new findings** from the split; the pre-existing failure is reported, not fixed (out of scope — barrel exports are a different concern).
- `flutter test --concurrency=2` — full suite green (run once before the final push per the brief's LOOP; slice `test/src/components/item_test.dart` + `test/src/utils` during work).
- Coverage: `zci coverage --floor-file coverage-floor.txt` (or lcov line rate) ≥ 62%.

## Risks & Considerations

- **API drift**: mitigated by `api_summary` pre/post diff (expect identical pre-existing findings, zero new), `flutter analyze`, and the full suite including `test/src/components/item_test.dart` (the only test naming `ShadGestureDetector`).
- **Mutation manifest**: `lib/src/utils/` is currently outside every sweep command's trees (the commands cover `test/ast … test/src/components` and full-tree dirs, not `test/src/utils`). Registering the new file requires the mirror slice `test/src/utils` in the first (mirror) command or the scope reads gapped (the gate fails closed per its own comment). Adding it — without loosening any threshold — is what the issue's acceptance demands, matching the #311 precedent (commit 5c337009 added `test/src/components` for the slider tree). The new state class is also exercised by `test/src/components/item_test.dart`, already in every command.
- **`flutter format` absent**: use `dart format` (same formatter); the literal issue command is reported as not exiting 0 on this toolchain (exit 64, command absent), with the working equivalent passing.
- **Coverage floor 62**: pure refactor, coverage unchanged; measured to confirm.
- **Fork sync**: the branch is a fork-side change; it does not touch upstream-tracked paths in a way the sync cares about, and `.github/FORK_OWNED_FILES` is not modified.

## Open Questions

- [NEEDS CLARIFICATION: none blocking] — the pre-existing `api_summary --check` red and the deliberate manifest scope are pre-existing/repo-design facts, not ambiguities in this chore; both are handled by reporting + the minimal acceptance-satisfying manifest update, not by expanding scope into unrelated fixes.
