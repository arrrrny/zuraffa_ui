# Chore Assessment: Split `slider.dart` (723 LOC) into cohesive ≤600-LOC part files

- **Slug**: slider-600-loc-split
- **Created**: 2026-12-25T10:44:15Z
- **Source**: pasted text — arrrrny/zuraffa_ui issue #311 ("refactor: split slider.dart (723 LOC) into cohesive <=600-LOC part files"), parent epic #286
- **Verdict**: in scope
- **Size**: small — one 723-LOC file split into a root + one part file; no API/behavior change; one manifest touch

## Report (verbatim or summarized)

Issue #311 asks for a **1-PR-sized split** to bring `lib/src/components/slider.dart` (723 LOC) under the ecosystem's strict **600-LOC ceiling** on hand-written `.dart` files. Rigid plan: (1) keep `slider.dart` as the single library root so zero public import paths, exported symbols, or API signatures change; (2) extract cohesive sibling `part`/`part of` files under `lib/src/components/slider/` (target 200–500 LOC per file, hard cap 600), grouping by single responsibility using the verified symbols — `ShadSliderInteraction` (line 10), `ShadSlider` (line 43), `_ShadSliderState` (line 260) — moving no unrelated behavior and not refactoring logic or renaming public types; (3) update mutation/inventory manifests atomically; (4) verify with the listed commands.

Verified symbols on `master` @ 0bb35c7b: `slider.dart` is 723 LOC — enum `ShadSliderInteraction` (10–37), `class ShadSlider extends StatefulWidget` (43–258), `class _ShadSliderState extends State<ShadSlider>` (260–723). It already carries `part '../presentation/controllers/slider_controller.dart';` (an existing part, 3 LOC, untouched). The split has not landed: no `lib/src/components/slider/` directory, no `Closes #311` commit, no open PR on `feat/issue-311`.

## Summary

A pure refactor: split `lib/src/components/slider.dart` (723 LOC) so no hand-written file exceeds the 600-LOC ceiling, using `part`/`part of` under `lib/src/components/slider/`, keeping `slider.dart` as the single library root. Zero public API, behavioral, or import-path changes. This is a chore (maintenance refactor), not a bug or feature.

## Constitution Check

`.specify/memory/constitution.md` is an **unfilled scaffold** (placeholder principals like `[PRINCIPLE_1_NAME]`), not a ratified constitution — no operative principle binds this chore. The binding rules are the fleet `AGENTS.md` (fleet hard rules: never merge by hand, work in a `/tmp` clone, bounded commands, TDD gate, skills sync) and this repo's `AGENTS.md` (fork sync policy, local CI via `scripts/local_ci.sh`, test concurrency cap 2, no generated-file edits). The approach honors all of them: `/tmp` clone, bounded commands, pure refactor with no logic change, no generated files touched, no merge by hand.

## Affected Paths

- `lib/src/components/slider.dart` (723 LOC → ~256 LOC) — library root; keeps imports, the existing `slider_controller.dart` part, the `ShadSliderInteraction` enum and the `ShadSlider` widget; drops the `_ShadSliderState` class into a part.
- `lib/src/components/slider/slider_state.dart` (new, ~465 LOC) — `part of '../slider.dart';` + the moved `_ShadSliderState` class (verbatim body, no logic change).
- `lib/src/presentation/controllers/slider_controller.dart` (existing part) — untouched.
- `mutation-scope.xml` — register the new part file; add its test slice to the sweep command so the manifest stays internally consistent (files ↔ mirror command) per the issue's acceptance ("so mutation inventory stays 100% covered"). `mutation-weights.txt` is not committed — skipped per "(if committed)".
- `coverage-floor.txt` (62) — coverage must stay ≥62% (pure refactor; unchanged, measured to confirm).

## Proposed Approach

**Preferred**: Two-part split that satisfies the acceptance's numeric target for *every* file named in it (including `slider.dart`):

- `lib/src/components/slider.dart` (root, ~256 LOC): imports + `part` directives + the `ShadSliderInteraction` enum + the `ShadSlider` widget (the cohesive public API). Stays the library root and the public entrypoint for these symbols.
- `lib/src/components/slider/slider_state.dart` (new, ~465 LOC): `part of '../slider.dart';` + the moved `_ShadSliderState` class body, verbatim.

Why this shape: `_ShadSliderState` is a single class — Dart cannot split one class declaration across part files without refactoring logic (forbidden by the issue), so the state must whole in one part. The total is 723 LOC; keeping `slider.dart` within the acceptance's 200–500 target leaves the root holding the cohesive public surface (enum + widget, ~250) and the implementation (~465) in one part. Any alternative that makes the root a thin library root (<200) would violate the acceptance's target for `slider.dart` itself; any two-part split of the state would refactor logic (forbidden). All files land in 200–500 and ≤600. Zero API/behavior/import-path change: parts share the library scope, and `slider.dart` remains the root the public imports resolve through.

**Alternatives** (rejected): (b) thin root + two parts — fails the acceptance's 200–500 target for `slider.dart`; (c) splitting the state class across parts — refactors logic, forbidden.

**Paths likely to change**:
- `lib/src/components/slider.dart` (edit: drop state class, add `part 'slider/slider_state.dart';`)
- `lib/src/components/slider/slider_state.dart` (new)
- `mutation-scope.xml` (register new file + mirror test slice)

**Verification to run** (issue's commands, with two documented toolchain adaptations):
- `wc -l lib/src/components/slider.dart lib/src/components/slider/*.dart` — all ≤600, in 200–500.
- Format: the issue's literal `flutter format` **does not exist** on Flutter 3.50.1 (exit 64, "Could not find a command named format"; the repo has no CI format gate). Working equivalent: `dart format --output=none --set-exit-if-changed .` (dart format 3.1.14 — the formatter `flutter format` wrapped). Documented in PR body, not silently swapped.
- `flutter analyze --fatal-infos` — clean.
- `dart run api_summary --check` — **red on pristine master before any change** (barrel-export gaps: `ShadButtonSize`/`ShadTheme`/`_*$Theme` types not exported from `zuraffa_ui.dart`; none slider-related; no CI invokes it). Post-change must show **zero new findings** from the split; the pre-existing failure is reported, not fixed (out of scope — barrel exports are a different concern).
- `flutter test --concurrency=2` — full suite green (run once before the final push per the brief's LOOP; slice `test/src/components/slider_test.dart` during work).
- Coverage: `zci coverage --floor-file coverage-floor.txt` (or lcov line rate) ≥ 62%.

## Risks & Considerations

- **API drift**: mitigated by `api_summary --check` pre/post diff (expect identical pre-existing findings, zero new), `flutter analyze`, and the full suite including `test/src/components/slider_test.dart`.
- **Mutation manifest**: `components/` is outside the manifest's documented six-tree scope (established #176) and the sweep command does not run `test/src/components`. Registering the new file requires the mirror test slice in the command or the scope is gapped (the gate fails closed per its own comment). Adding both is what the issue's acceptance demands; it grows the sweep to cover the new file without loosening any threshold. Documented in the PR body.
- **Coverage floor 62**: pure refactor, coverage unchanged; measured to confirm.
- **`flutter format` absent**: use `dart format` (same formatter); the literal issue command is reported as not exiting 0 on this toolchain (exit 64, command absent), with the working equivalent passing.

## Open Questions

- [NEEDS CLARIFICATION: none blocking] — the pre-existing `api_summary --check` red and the deliberate six-tree mutation scope are pre-existing/repo-design facts, not ambiguities in this chore; both are handled by reporting + the minimal acceptance-satisfying manifest update, not by expanding scope into unrelated fixes.
