# Bug Assessment: workspace-root `.pubignore` hides member archives

- **Slug**: workspace-pubignore-members
- **Created**: 2026-12-17
- **Source**: https://github.com/arrrrny/zuraffa_ui/issues/211
- **Verdict**: valid
- **Severity**: high

## Report (verbatim or summarized)

`dart pub publish` for the workspace members `packages/zuraffa_ast` and
`packages/zuraffa_ui_testing` fails with:

```
The pubspec is hidden, probably by .gitignore or pubignore.
You must have a LICENSE file in the root directory.
Please add a README.md / CHANGELOG.md ...
```

even though the member's `pubspec.yaml`, `LICENSE`, `README.md` and
`CHANGELOG.md` exist, are tracked, and are not gitignored. The packed archive
is `<1 KB` — empty. Root cause per the report: the workspace-root `.pubignore`
excludes the whole `packages` directory (line 22), and pub applies that
workspace-root ignore file to member archives too. A `.pubignore` inside the
member does not override it. The temporary workaround for 8.0.0-dev.47 was to
comment the line, publish the members, and restore the file.

## Symptom

`dart pub publish --dry-run` run inside a publishable workspace member packs an
empty archive and reports the member's pubspec as hidden, instead of packing
the member's own files. Expected: the member's archive contains its `lib/`,
`pubspec.yaml`, `LICENSE`, `README.md` and `CHANGELOG.md`.

## Reproduction

1. `flutter pub get` at the workspace root.
2. `cd packages/zuraffa_ast && dart pub publish --dry-run`.
3. Observe `Total compressed archive size: <1 KB.` plus the two errors above.

The same command reports `0 warnings` and a 93 KB archive when line 22 of the
root `.pubignore` is removed. `zuraffa_ui_testing` behaves identically
(10 KB, 0 warnings, 1 hint with the line removed).

## Suspected Code Paths

- `.pubignore:20-22` — the comment plus the `packages` rule that matches every
  member's directory.
- `packages/*/pubspec.yaml` — the members' own metadata, which pub never reads
  because the walk is pruned at `packages/`.

## Root Cause Hypothesis

High confidence. `Package.listFiles` (`lib/src/package.dart` in
dart-lang/pub) resolves the git repo root and walks from there down to the
published package directory, reading `.pubignore` (else `.gitignore`) for every
directory on the way (`Ignore.listFiles`). For a member, the root's `packages`
rule matches the `packages/` ancestor before the walk reaches the member, and
the walk returns an empty result. Gitignore semantics forbid re-including a
path below an excluded directory, so no ignore file inside the member can
override it.

## Proposed Remediation

**Preferred**: drop the `packages` rule from the root `.pubignore` (and update
the stale comment). The members then publish in place, and the root archive
carries them, which also keeps the published root pubspec's `workspace:`
entries resolvable for consumers (a member excluded from the archive leaves a
dangling entry that breaks `dart pub deps` downstream —
dart-lang/pub#4981).

**Alternatives**:
- Relocate the members under a dot-directory (e.g. `.members/`) so the
  root-only `.*` basic rule excludes them from the root archive while the
  member walk (whose `beneath` is not the root) is unaffected. Preserves the
  lean root archive, but renames paths across CI/docs/pubspecs and leaves the
  dangling `workspace:` entry in the published root.
- Make the repo root a non-publishing workspace container and move
  `zuraffa_ui` itself into `packages/`. Canonical monorepo layout, but a
  repo-wide path move.

**Files likely to change**:
- `.pubignore`
- `PUBLISH.md`
- `test/scripts/workflow_hardening_test.dart`

**Tests to add or update**:
- A guard in the `package metadata` group asserting that no root `.pubignore`
  rule matches a publishable workspace member (evaluated through
  `git check-ignore`, git being the reference implementation of the format).

## Risks & Considerations

- The root `zuraffa_ui` archive grows by the members' sources (93 KB + 10 KB
  compressed at the tested versions); the members ship twice on pub.dev.
- The published member pubspecs keep `resolution: workspace` (pub does not
  rewrite the file); verified inert for a dependency resolved by path.
- `playground` is also a workspace member excluded from the root archive; the
  same dangling-entry issue applies to it and is out of this issue's scope.

## Open Questions

- None: the root cause is stated in the report and confirmed by the source.
