# Chore Assessment: [TDD6] Pin calendar test to fixed date + add leap-year boundary test

- **Slug**: calendar-test-determinism
- **Created**: 2026-12-31T00:00:00Z
- **Source**: pasted text — arrrrny/zuraffa_ui issue #536 (https://github.com/arrrrny/zuraffa_ui/issues/536)
- **Verdict**: in scope
- **Size**: small

## Report (verbatim or summarized)

Issue #536: `test/src/components/calendar_test.dart:26` depends on the host
wall clock (`DateTime.now()`), so the "renders single variant correctly" test
flakes across month-length boundaries (28/29/30/31 days) and year rollovers.
Remediation: pin `final initialMonth = DateTime(2026, 6);` and assert the exact
header `'June 2026'`, and add `testWidgets('renders 29 days for leap-year
February 2024')`. Verify: `flutter test test/src/components/calendar_test.dart`,
and after the fix `grep` returns `0` for `DateTime.now()` across all `test/`
files. Non-goal: do not change `ShadCalendar` production defaults.

## Summary

A test-isolation chore: remove the wall-clock dependency from one calendar
widget test and add a leap-year boundary test, so the suite no longer flakes and
the Feb-2024/29-day boundary is locked in. Not a bug (the calendar renders
fine; the *test* is nondeterministic) and not a feature (no new capability).

## Constitution Check

No `.specify/constitution.md` exists in this checkout, so no project-specific
principles bind. Fleet rules that apply: TDD gate (RED test committed before
the change), test concurrency cap 2, and the `/tmp`-clone rule. The change is
test-only, so the "never edit generated code" and production-default non-goals
are respected by construction.

## Affected Paths

- `test/src/components/calendar_test.dart:26-38` — the wall-clock `DateTime.now()` in the first `ShadCalendar` test; pinned to `DateTime(2026, 6)` with an exact `'June 2026'` header assertion.
- `test/src/components/calendar_test.dart` (new test) — `renders 29 days for leap-year February 2024`, rendering `ShadCalendar(initialMonth: DateTime(2024, 2))` and asserting 29 day cells.

## Proposed Approach

**Preferred**: Edit only `test/src/components/calendar_test.dart`. In the first
test, replace the `DateTime.now()` derivation with the pinned
`DateTime(2026, 6)` and assert the header text `'June 2026'`. Add a new
`testWidgets` that pumps `ShadCalendar(initialMonth: DateTime(2024, 2))` and
asserts the rendered grid holds 29 day buttons (29 for Feb 2024, a leap year).
Commit the new/changed test as the RED commit first (it fails on the unfixed
tree where applicable), then apply the pinning change. No production code is
touched, honoring the issue's non-goal. Verify with
`flutter test test/src/components/calendar_test.dart`, a touched-path
`dart format` check, package-wide `dart analyze --fatal-warnings`, and a repo
`grep` proving zero remaining `DateTime.now()` in `test/`.

**Alternatives** (optional):
- Freeze the clock with `fake_async`/`Ticker` mocking instead of pinning a date —
  rejected: the issue explicitly asks for a fixed `DateTime(2026, 6)` pin, and
  a pinned date is simpler and fully deterministic.

**Paths likely to change**:
- `test/src/components/calendar_test.dart`

**Verification to run**:
- `flutter test test/src/components/calendar_test.dart` (green, incl. the new leap-year test)
- `dart format --output=none --set-exit-if-changed test/src/components/calendar_test.dart`
- `dart analyze --fatal-warnings` (package-wide)
- `grep -rn "DateTime.now()" test/` → no matches (0)

## Risks & Considerations

- The leap-year test must count day cells robustly (the grid also renders
  outside-month days when `showOutsideDays` defaults true), so the assertion
  should count February-2024 day buttons (1–29) and not total grid cells.
- Pinning June 2026 keeps the first test deterministic without altering what it
  covers (header + navigation buttons + weekday row).

## Open Questions

- None material. Whether the pre-fix tree already renders 29 days for Feb 2024
  is verified by running the new test before the fix; if it passes there, the
  leap-year test is a boundary lock rather than a regression, and the RED commit
  carries the pin change plus the new test with its observed output recorded.
