# Chore Assessment: split time_picker.dart into <=600-LOC part files

- **Slug**: time-picker-split
- **Created**: 2026-12-25T16:00:00Z
- **Source**: https://github.com/arrrrny/zuraffa_ui/issues/295 (verbatim body in the issue)
- **Verdict**: in scope
- **Size**: small

## Report (verbatim or summarized)

Issue #295 (label: chore, parent epic #286) requests a 1-PR split of
`lib/src/components/time_picker.dart` (1221 LOC on master at task start) into
cohesive sibling `part`/`part of` files under `lib/src/components/time_picker/`,
target 200–500 LOC per file, hard cap 600 LOC, with `time_picker.dart` kept as
the single library root so zero public import paths, exported symbols, or API
signatures change.

## Summary

A pure mechanical extraction of cohesive siblings out of one oversized file into
`part` files of the same library. No behavior is added, changed, or removed; the
only observable effects are file layout, LOC counts, and two manifest edits.

## Constitution Check

Repo rules that bind this chore (from the repo `AGENTS.md` / fleet rules):

- Code generation integrity: never edit generated `.zorphy.dart` / zuraffa output.
  The split touches only hand-written `lib/src/components/time_picker.dart` and
  new hand-written part files — no generated file is involved. OK.
- Test concurrency cap: every test run uses `--concurrency=2` / `-j 2`. OK.
- Work in a `/tmp` clone, never `~/Developer`: the work clone is
  `/var/tmp/issue-295-<task>`, pushed per green commit. OK.
- No unrelated refactors, no gate widening, no edits outside the brief's blast
  radius (this file + the new part files + `mutation-scope.xml` + the assessment
  record). OK.

## Affected Paths

- `lib/src/components/time_picker.dart` — the 1221-LOC library root; becomes the
  `part` aggregator, kept under the 600-LOC cap as the aggregator of its parts.
- `lib/src/components/time_picker/*.dart` (new) — the extracted sibling parts.
- `mutation-scope.xml` — register every new `.dart` file (it already lists
  specific hand-written files such as `components/date_picker/*`, `components/dialog/*`,
  `components/table/*`; `time_picker` is absent today).
- `.specify/chores/time-picker-split/assessment.md` — this record (local, per
  the chore workflow).

## Proposed Approach

**Preferred**: follow the issue's rigid implementation plan verbatim.

1. `time_picker.dart` stays the single library root (`library ...; part ...;` or
   plain `part` directives) so every existing import path and exported symbol is
   unchanged — `ShadDayPeriod`, `ShadTimeOfDay`, `ShadTimePickerVariant`,
   `ShadTimePicker`, `_ShadTimePickerState`, `ShadTimePickerField`,
   `_ShadTimePickerFieldState`, `ShadTimePickerTextEditingController` all keep
   their current visibility and signatures.
2. Group by single responsibility into 2–4 part files, each 200–500 LOC (hard cap
   600): e.g. value types + enums, the main picker state/view model, the field
   widget + its controller, and shared helpers/extensions — decided after reading
   the file's actual symbols, not before.
3. Move code with `git mv`-style exactness: copy the declarations verbatim into
   the parts, keep imports where the part needs them (parts share the root's
   imports in Dart only if the root re-exports/holds them — the plan must keep
   every `import` the moved code needs either in the root or in the part as the
   language requires; parts cannot have their own imports, so the root keeps the
   full import set and the parts use it).
4. Register the new files in `mutation-scope.xml` (specific `<file>` entries,
   matching the file's existing style and `#NNN:` comment convention).
5. Verify with the issue's exact command set: `wc -l`, `flutter format
   --output=none --set-exit-if-changed .`, `flutter analyze --fatal-infos`,
   `dart run api_summary --check`, `flutter test --concurrency=2`, plus the
   coverage floor (`coverage-floor.txt` = 62) via the repo's coverage gate.

**Alternatives** (optional):

- A single 600-LOC file: rejected — the issue asks for cohesive sibling part
  files, plural, 200–500 LOC target.
- Pure copy-paste without `part`: rejected — would duplicate declarations and
  break the single-library rule.

**Paths likely to change**:

- `lib/src/components/time_picker.dart` (rewrite as root)
- `lib/src/components/time_picker/` (new part files)
- `mutation-scope.xml` (manifest entries)

**Verification to run**:

- `wc -l lib/src/components/time_picker.dart lib/src/components/time_picker/*.dart` — every file ≤ 600 (target 200–500).
- `flutter format --output=none --set-exit-if-changed .` — passes.
- `flutter analyze --fatal-infos` — clean.
- `dart run api_summary --check` — passes (public API unchanged).
- `flutter test --concurrency=2` — green (the time_picker tests plus the full suite once before the final push).
- Coverage gate vs `coverage-floor.txt` (62) — not regressed.

## Risks & Considerations

- `part` files cannot carry their own `import`s: the root must retain the full
  import set so moved code compiles; a misplaced import moves a compile error,
  not behavior.
- Visibility: private symbols (`_ShadTimePickerState` etc.) must stay inside the
  same library — `part` keeps them private to the library, which is exactly why
  the root-plus-parts shape is used rather than separate libraries.
- Public API surface must not drift: `dart run api_summary --check` is the
  mechanical guard; a manual diff of exported names before/after is the backstop.
- Mutation inventory: new files must be in `mutation-scope.xml` or the sweep
  silently skips them (the gate fails closed below 100%, so an unregistered file
  would show as a gap).

## Open Questions

- none blocking; the issue body is unambiguous about the goal and the rigid plan.