# Chore Assessment: Split `textarea.dart` (782 LOC) into cohesive ≤600-LOC part files

- **Slug**: textarea-600-loc-split
- **Created**: 2026-12-25T18:25:00Z
- **Source**: pasted text — arrrrny/zuraffa_ui issue #307 ("refactor: split textarea.dart (782 LOC) into cohesive <=600-LOC part files"), parent epic #286; sibling of #311 (`slider-600-loc-split`, landed)
- **Verdict**: in scope
- **Size**: small — one 782-LOC file split into a root + two part files; no API/behavior change; two manifest touches

## Report (verbatim or summarized)

Issue #307 asks for a **1-PR-sized split** to bring `lib/src/components/textarea.dart` (**782 LOC**) under the ecosystem's strict **600-LOC ceiling** on hand-written `.dart` files. Rigid plan: (1) keep `textarea.dart` as the single library root so **zero** public import paths, exported symbols, or API signatures change; (2) extract cohesive sibling `part` / `part of` files under `lib/src/components/textarea/` (target **200–500 LOC** per resulting file; hard cap **600 LOC**), grouping by single responsibility using the verified symbols; (3) update mutation/inventory manifests atomically; (4) verify with the listed commands.

Verified symbols on `master` @ 21e0ab1e: `textarea.dart` is 782 LOC — `ShadTextarea` (line 26, doc 10, through 471), `_ShadTextareaState` (line 473, through 706), `ShadDefaultResizeGrip` (line 713, through 728), `ShadResizeGripPainter` (line 732, through 782). The split has not landed: no `lib/src/components/textarea/` directory, no `Closes #307` commit on `master`, no open PR on `feat/issue-307` (pre-flight dedup 2026-12-25).

## Summary

A pure refactor: split `lib/src/components/textarea.dart` (782 LOC) so no hand-written file exceeds the 600-LOC ceiling, using `part`/`part of` under `lib/src/components/textarea/`, keeping `textarea.dart` as the single library root. Zero public API, behavioral, or import-path changes. This is a chore (maintenance refactor), not a bug or feature.

## Constitution Check

`.specify/constitution.md` is an **empty scaffold** (no ratified principles) — no operative principle binds this chore. The binding rules are the fleet `AGENTS.md` (fleet hard rules: never merge by hand, work in a `/tmp` clone, bounded commands, TDD gate, skills sync) and this repo's `AGENTS.md` (fork sync policy, local CI via `scripts/local_ci.sh`, test concurrency cap 2, no generated-file edits). The approach honors all of them: `/tmp` clone, bounded commands, pure refactor with verbatim moves (no logic change), no generated files touched, no merge by hand, `--concurrency=2` on every test run.

## Affected Paths

- `lib/src/components/textarea.dart` (782 → ~475 LOC) — library root; keeps all imports, the two `part` directives, the `ShadTextarea` widget (public API); drops the state and grip classes into parts.
- `lib/src/components/textarea/textarea_state.dart` (new, ~236 LOC) — `part of '../textarea.dart';` + the moved `_ShadTextareaState` class, verbatim.
- `lib/src/components/textarea/textarea_resize_grip.dart` (new, ~77 LOC) — `part of '../textarea.dart';` + `ShadDefaultResizeGrip` + `ShadResizeGripPainter`, verbatim.
- `mutation-scope.xml` — register both new part files and note the #307 tree in the header; the existing sweep command already includes `test/src/components` (the mirror of both new files), so no command change is needed.
- `coverage-floor.txt` (62) — coverage must stay ≥62% (pure refactor; unchanged, measured to confirm).

## Proposed Approach

**Preferred**: Three-file split by single responsibility, mirroring the landed #311 slider split (root + one part):

- `lib/src/components/textarea.dart` (root, ~475 LOC): imports + `part` directives + the `ShadTextarea` widget — the cohesive public API and library root.
- `lib/src/components/textarea/textarea_state.dart` (new, ~236 LOC): the moved `_ShadTextareaState` class (private implementation), verbatim body.
- `lib/src/components/textarea/textarea_resize_grip.dart` (new, ~77 LOC): the moved `ShadDefaultResizeGrip` + `ShadResizeGripPainter` pair (one cohesive grip subsystem — the two verified symbols are adjacent at 713/732), verbatim body.

Why this shape: a Dart class cannot be split across part files without refactoring logic (forbidden by the issue), so each top-level declaration stays whole. Grouping {widget} / {state} / {grip pair} keeps every declaration whole and each group single-responsibility. All files land ≤600 (hard cap). The root and the state part land in the 200–500 target band; the grip part is intrinsically ~77 LOC — the grip subsystem is small by nature, so it sits below the 200 soft target with the hard cap met and no padding or logic move to inflate it. That deviation is named in the PR body rather than hidden.

**Alternatives** (rejected): (a) thin root (<200) + parts — fails the target for the root itself; (b) root = widget + grip (~552) with one state part — root exceeds the 500 target and leaves the grip un-extracted; (c) splitting the state class across parts — refactors logic, forbidden.

**Paths likely to change**:
- `lib/src/components/textarea.dart` (edit: drop state + grip classes, add two `part` directives)
- `lib/src/components/textarea/textarea_state.dart` (new)
- `lib/src/components/textarea/textarea_resize_grip.dart` (new)
- `.specify/chores/textarea-600-loc-split/assessment.md` (this artifact, per repo convention — the #311 assessment was committed)
- `mutation-scope.xml` (register both new files)

**Verification to run** (issue's commands, with documented toolchain adaptations per the #311 precedent):
- `wc -l lib/src/components/textarea.dart lib/src/components/textarea/*.dart` — all ≤600.
- Format: the issue's literal `flutter format` **does not exist** on Flutter 3.50.1 (exit 64, "Could not find a command named format"; the repo has no CI format gate). Working equivalent: `dart format --output=none --set-exit-if-changed .` (same formatter). Documented in PR body, not silently swapped.
- `flutter analyze --fatal-infos` — clean (whole repo).
- `dart run api_summary --check` — expected **red on pristine master** (barrel-export gaps, pre-existing, not slider/textarea-related; no CI invokes it). Post-change must show **zero new findings**; the pre-existing failure is reported, not fixed (out of scope).
- `flutter test --concurrency=2` — full suite green (run once before the final push per the brief's LOOP; slice `test/src/components/textarea_test.dart` during work). Pure refactor: coverage unchanged; measured via `flutter test --coverage` lcov line rate ≥ `coverage-floor.txt` (62).
- Slice TDD evidence: the textarea test slice is green on pristine master (pre-refactor) and green after — the suite proves no behavior change; there are no new behaviors, so no new failing-then-passing test is applicable (refactor, not behavior addition).

## Risks & Considerations

- **API drift**: mitigated by keeping all imports in the root (parts inherit the library's imports, so no unused-import or missing-import lint), `api_summary --check` pre/post diff (expect identical pre-existing findings, zero new), `flutter analyze`, and the full suite including `test/src/components/textarea_test.dart`.
- **Part-file mechanics**: parts must not carry their own imports/exports (only `part of`); the root keeps the full import block, which the analyzer resolves library-wide — no unused-import warnings expected.
- **Mutation manifest**: `lib/src/components/textarea/` must be registered in `mutation-scope.xml` or the sweep's file list gaps (the gate fails closed on a missing/stale report). The sweep command already includes `test/src/components`, so the mirror test slice is covered.
- **Coverage floor 62**: pure refactor, coverage unchanged; measured to confirm.
- **`flutter format` absent**: use `dart format` (same formatter); the literal issue command is reported as not exiting 0 on this toolchain (exit 64, command absent), with the working equivalent passing.

## Open Questions

- [NEEDS CLARIFICATION: none blocking] — the pre-existing `api_summary --check` red and the small grip part (below the 200 soft target, under the 600 hard cap) are pre-existing/repo-design facts, not ambiguities in this chore; both are handled by reporting + the minimal acceptance-satisfying change, not by expanding scope.
