# Accepted debt — arrrrny/zuraffa_ui#398 (follow-up to PR #374)

Recorded 2026-12-25 on `master` (HEAD `5e45e32f`), per the explicit either/or in
the issue: *"Either fix the two pre-existing reds here, or record the accepted
debt explicitly."*

Neither red can be fixed within the repository's hard rules, so both are
recorded as accepted debt with measured evidence. Issue #300 stays partially
open by design, per the issue's own closing line.

## 1. `flutter format --output=none --set-exit-if-changed .` — the command does not exist

Measured on master (Flutter 3.50.1 / Dart 3.14.0):

```
$ flutter format --output=none --set-exit-if-changed .
Could not find a command named "format".

Run 'flutter -h' (or 'flutter <command> -h') for available flutter commands and options.
EXIT=64
```

`flutter format` was removed in Flutter 3; the repo's own
`.github/workflows/ci.yaml:134-146` documents this and gates formatting with
`dart format` instead, excluding generated files. That authoritative gate is
green on the same commit:

```
$ git ls-files '*.dart' | grep -v '\.zorphy\.dart$' | xargs dart format --output=none --set-exit-if-changed
Formatted 743 files (0 changed) in 4.27 seconds.
EXIT=0
```

The only whole-tree format red is the GENERATED file, which must not be
hand-edited — it is regenerated, never patched (codegen integrity):

```
$ dart format --output=none --set-exit-if-changed packages/zuraffa_ast/lib/src/ast/ui_node.zorphy.dart
Changed packages/zuraffa_ast/lib/src/ast/ui_node.zorphy.dart
EXIT=1
```

Fixing this item would require hand-editing a `.zorphy.dart` file — forbidden by
codegen integrity (regeneration is a verified no-op and the generator owns the
formatting). Recorded as accepted debt; not fixable in a PR without violating
the generated-file rule.

## 2. `dart run api_summary --check` — exit 1 (pre-existing barrel gaps + generated leaks)

Measured on master:

```
$ dart run api_summary --check
...
EXIT=1
```

Two independent sections fail:

**(a) 5 primary-barrel violations** — types `zfa.dart` exports but
`zuraffa_ui.dart` does not: `ShadButtonSize`, `ShadButtonVariant`, `ShadTheme`,
`ShadThemeData`, `ShadToasterState`.

**(b) 43 non-public types leaking from `lib/src` into public signatures** —
almost all generated `_*Theme` mixins (e.g. `_$ShadAccordionTheme`,
`_$ShadThemeData`, `_$ShadCalendarParams`) plus `UiScreenLiveIssue`. These are
generated or internally owned; clearing them needs generated-code edits
(off-limits) or the blunt `--allow-non-public-types` opt-out (a gate weakening,
forbidden).

Even fixing (a) alone leaves (b) — the command still exits 1 — and fixing (b)
needs the off-limits generated edits or the gate-weakening opt-out. The issue
itself records "Fixing the barrels is unrelated to the split and out of scope,"
and the repo's own chore assessments (`.specify/chores/*/assessment.md`) record
the same pre-existing red. Recorded as accepted debt; not fixable within the
repo's rules.

## Why this is the recorded outcome

- Item 1: the literal command does not exist (exit 64); the repo's gate is
  green; the only whole-tree red is the generated file, off-limits.
- Item 2: exit 1 on two sections; fixing either section alone does not green it
  and the full fix needs generated edits or gate weakening.

Both match the repo's own recorded analysis: commit `6d6d1d22` for the format
gate, and the `.specify/chores/*/assessment.md` files for api_summary.

## Resolution by #360 (2026-12-26)

Item 2 was resolved by `arrrrny/zuraffa_ui#360`: switching the gate tool to
`zuraffa_ci` 1.5.9 (which carries `dart-lang/tools#3009` — it stops cascading
engine exports into sibling barrel gaps and understands the zorphy `_$*`
mixins) plus three in-repo surface fixes (the `ZfaToasterState` alias
re-export, de-leaking the private `_RegisteredOtp` from
`ShadInputOTPState.registeredOTPs`, and a narrow `show ShadTheme` barrel
export) makes the strict `api_summary --check` pass with no flag. The
accepted debt here is closed; the strict gate runs in CI with no opt-out.

## Ticking status

Both acceptance checkboxes stay **unticked** in #398 and in the PR body: the
commands do not pass, and ticking them would be a fabricated green. The debt
is recorded here, in the issue, and in the PR per the issue's explicit
either/or.
