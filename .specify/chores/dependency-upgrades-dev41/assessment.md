# Chore Assessment: take the dependency upgrades held at 8.0.0-dev.41

- **Slug**: dependency-upgrades-dev41
- **Created**: 2026-12-16
- **Source**: https://github.com/arrrrny/zuraffa_ui/issues/189 (pasted text)
- **Verdict**: in scope
- **Size**: small

## Report (summarized)

`8.0.0-dev.41` shipped without the upgrades `flutter pub outdated` reported at the
release commit `efa1803a`. The issue splits them into three groups:

- **Direct dependencies** (a constraint edit away): `flutter_svg` 2.3.2 -> 2.6.0,
  `lucide_icons_flutter` 3.1.25 -> 4.0.5 (major: weights moved to separate
  libraries), `slang` 4.19.2 -> 4.19.4, `two_dimensional_scrollables`
  0.5.6 -> 0.5.9, `vector_graphics` 1.2.6 -> 1.3.2.
- **Dev dependencies**: `theme_extensions_builder` 7.5.1 -> 7.5.2 (constraint),
  `build_runner` 2.16.2 -> 2.17.1 (latest only).
- **Transitive**: explicitly "not this repo's constraint to widen" (`code_assets`,
  `http`, `jni`, `xml`, `build`, `build_config`, `built_collection`, `test_api`, …).

## Summary

The declared constraints are aligned with the versions a fresh resolve already
picks, so every resolvable upgrade in the issue is guaranteed from now on
instead of depending on a machine's stale lockfile. `build_runner` 2.17.1 is
deferred: it needs `build` 5, which `slang_build_runner` pins below.

## Constitution Check

- Dependency-bump rule (repo `AGENTS.md`): align declared constraints to what
  actually resolved, and keep the publish unblocked. Honored.
- Never hand-edit generated code: no generated file is touched (a build_runner
  run reproduces only pre-existing zorphy formatting drift, reverted).
- `zuraffa`/`zorphy` family pins (`^3.9.1`, `^8.0.0-dev.40`): untouched.

## Affected Paths

- `pubspec.yaml` — the six constraints named by the issue (five direct, one dev).

## Proposed Approach

**Preferred**: raise the floor of each named constraint to the resolved version
(`flutter_svg >=2.6.0 <3.0.0`, `lucide_icons_flutter >=4.0.5 <5.0.0`,
`slang ^4.19.4`, `two_dimensional_scrollables >=0.5.9 <1.0.0`,
`vector_graphics >=1.3.2 <2.0.0`, `theme_extensions_builder ^7.5.2`), re-resolve,
and let the existing test slice prove nothing regressed.

**Paths likely to change**: `pubspec.yaml` only.

**Verification to run**:
- `flutter pub get` + `flutter pub outdated` (only latest-only rows remain)
- `flutter analyze` (package code clean; `playground/` is unresolved locally)
- `flutter test --concurrency=2` on every test file importing the upgraded
  packages plus `test/src/i18n`
- `flutter pub downgrade` + `flutter analyze lib test` (the CI min-deps gate)

## Risks & Considerations

- `lucide_icons_flutter` 4.x is a major: the repo imports only
  `lucide_icons.dart` (regular weight), which 4.x keeps backward compatible;
  analyzer and tests confirm no code change is needed.
- Raising floors narrows what consumers and the min-deps job can resolve; the
  downgrade gate was run to confirm the new minimums still analyze.
- `build_runner` 2.17.1 stays out of reach until `slang_build_runner` allows
  `build` 5.

## Open Questions

- None blocking. The build_runner deferral is the issue's own "wider migration"
  line, documented in the PR body.
