# Chore Assessment: take the dependency upgrades held at 8.0.0-dev.47

- **Slug**: dependency-upgrades-dev47
- **Created**: 2026-12-17
- **Source**: https://github.com/arrrrny/zuraffa_ui/issues/212 (host `github.com` — allowlisted, read through `gh issue view`)
- **Verdict**: in scope
- **Size**: small

## Report (summarized)

`8.0.0-dev.47` shipped without the upgrades the pre-release survey
(`dart pub outdated`, fleet publish task c78b2c06) reported. The issue lists 26
packages with `current -> available` and marks each **Resolvable** (a constraint
edit away) or **Latest-only** (a real migration or a transitive pin). It also
records that `xml` is intentionally overridden fleet-wide, so its `Latest` row is
policy, not drift.

## Summary

Raise the declared floors of the direct dependencies whose upgrades a fresh
resolve already picks, so the resolution is guaranteed by `pubspec.yaml`
instead of by a machine's stale lockfile, and record a per-package disposition
for everything the resolver still holds. No package source changes: the bumped
majors are `material_ui`/`cupertino_ui` migrations, and this workspace already
consumes `material_ui`.

## Constitution Check

`.specify/memory/constitution.md` is the unfilled template (no ratified
principles), so the binding rules are the repo `AGENTS.md`:

- **Dependency-bump rule** — align DECLARED constraints to what resolved, and
  track what is still held in a chore issue. This chore is that issue; honored.
- **Never hand-edit generated code** — no generated file is touched.
- **Fleet `xml` override** (`xml: 7.1.0` at the workspace root) is policy and is
  kept as-is.

## Affected Paths

- `example/pubspec.yaml` — `awesome_flutter_extensions`, `google_fonts`, `disco`
- `playground/pubspec.yaml` — `go_router`, `awesome_flutter_extensions`
- No `lib/` path: `flutter analyze --fatal-infos` is clean after the bump.

## Proposed Approach

**Preferred**: set each named constraint to the resolvable version
(`awesome_flutter_extensions: ^3.0.0`, `disco: ^2.0.0`,
`go_router: ^18.2.1`, `google_fonts: ^9.0.0`), re-resolve, and let the analyzer
prove the apps still compile. Decide the latest-only rows per package from the
resolver's own data (holder package + required version), never by widening a
fleet pin.

**Paths likely to change**:
- `example/pubspec.yaml`, `playground/pubspec.yaml`
- `.specify/chores/dependency-upgrades-dev47/assessment.md` (this file)

**Verification to run**:
- `flutter pub get` + `flutter pub outdated` (only latest-only rows remain)
- `flutter analyze --fatal-infos` (the repo gate; clean at root)
- `flutter pub downgrade` + analyze the touched apps (the CI min-deps gate)
- `example/` and `playground/` have no test directories; the full suite is the
  merge gate's job.

## Risks & Considerations

- `go_router` 16 -> 18 and `google_fonts` 6 -> 9 are majors. Both changelogs say
  the break is the `material_ui`/`cupertino_ui` migration, which this workspace
  already uses; `google_fonts` is only referenced in a comment. `go_router`'s
  playground usage (GoRouter, GoRoute, `state.uri.queryParameters`) is unchanged
  in the 17/18 API.
- `awesome_flutter_extensions` 3.0.0 requires `material_ui ^1.11.1`, already
  declared in both apps.
- A raised floor can break `flutter pub downgrade` if a lower bound conflicts
  with the lowest resolution; the downgrade gate above is the check.

## Open Questions

- None.
