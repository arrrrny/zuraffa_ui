# Chore Assessment: document UiScreenRenderer's ShadTheme host requirement

- **Slug**: renderer-shadtheme-host-contract
- **Created**: 2026-12-17
- **Source**: https://github.com/arrrrny/zuraffa_ui/issues/204
- **Verdict**: in scope
- **Size**: small

## Report (summarized)

`UiScreenRenderer`'s class doc names only `Directionality` and `MediaQuery` as
host-provided ancestors, implying a `MaterialApp` is a sufficient host. It is
not: the node builders emit Shad widgets (`buildCardNode` builds `ShadCard` at
`lib/src/widgets/layout/layout_node_builders.dart:124`), and Shad components
read their styling through `ShadTheme.of(context)`
(`lib/src/theme/theme.dart:17`), which throws when no `ShadTheme` ancestor is
installed. The issue reproduces the throw under a plain `MaterialApp` and
offers two fixes: document the requirement, or make the card builder fall back
to a default `ShadThemeData`.

## Summary

Correct the documented host contract so it matches what the renderer actually
emits. The issue is a documentation defect (labels: `chore`): the renderer's
design statement is that it "installs no ambient widgets of its own", and the
repository already treats the `ShadTheme` ancestor as the host's job
(`SlicePreviewHost` installs one at
`lib/src/slice_preview/slice_preview_host.dart:108`; the widget tests pump the
renderer inside `ShadApp` at `test/widgets/layout_nodes_test.dart:68`;
`ZuraffaApp` wraps `ShadApp`, which provides the theme).

## Constitution Check

- Misfire rule (repo `AGENTS.md`): the misfire is a host-contract/documentation
  gap, not a zuraffa codegen defect; it is fixed here in the repo that owns the
  doc.
- Never hand-edit generated code: no generated file is touched.
- Pool owns the PR: the branch is pushed and the PR left open for the pool's
  review/fixes/merge chain.

## Affected Paths

- `lib/src/widgets/ui_screen_renderer.dart` — class doc comment only.

## Proposed Approach

**Preferred**: document the full host contract in `UiScreenRenderer`'s class
doc: `Directionality`, `ShadTheme` (provided by `ShadApp`/`ZuraffaApp`, not by
a plain `MaterialApp`) and, for text scaling, `MediaQuery`, naming the exact
errors thrown when each is missing.

**Rejected alternative**: a `ShadTheme` fallback inside `buildCardNode`. It
would fix exactly one node while every other Shad-based node (button, input,
select, …) still asserts `debugCheckHasShadTheme`, and it contradicts the
renderer's stated "installs no ambient widgets of its own" contract. A partial
fallback hidden behind a complete-looking doc is worse than an honest contract.

**Paths likely to change**: `lib/src/widgets/ui_screen_renderer.dart` only.

**Verification to run**:
- `dart format --output=none --set-exit-if-changed lib/src/widgets/ui_screen_renderer.dart`
- `flutter analyze lib/src/widgets/ui_screen_renderer.dart`
- `flutter test --concurrency=2 test/widgets/layout_nodes_test.dart`
  (the renderer slice that exercises `ZfaCardNode` under `ShadApp`)

## Risks & Considerations

- The doc is the only artifact, so the risk is drift: if a later change makes
  the renderer install a default theme, this paragraph must be updated with it.
  The wording points at the ShadTheme source (`ShadApp`/`ZuraffaApp`) so the
  reader can find the real contract.
- No public API signature changes: `api.txt` is untouched.

## Open Questions

- None blocking. The issue explicitly permits the documentation route.
