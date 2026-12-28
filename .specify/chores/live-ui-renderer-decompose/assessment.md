# Chore Assessment: decompose LiveUiScreenRenderer into cohesive live_ui modules

- **Slug**: live-ui-renderer-decompose
- **Created**: 2026-12-28T05:40:00Z
- **Source**: https://github.com/arrrrny/zuraffa_ui/issues/432 (chore, labels: chore; public repo; Depends on arrrrny/zuraffa_ui#430)
- **Verdict**: in scope
- **Size**: medium

## Report (summarized)

Issue #432 asks to decompose `lib/src/widgets/live_ui_screen_renderer.dart` (624 LOC on
master `f00273c9` as quoted by the issue) into cohesive ≤400-LOC modules under
`lib/src/widgets/live_ui/`, keeping the top-level `live_ui_screen_renderer.dart` as the
public entry/re-export so zero callers break.

**Current state (verified in the clone at `origin/master`, HEAD `ed19a33b`):** #430 has
already merged (PR #433, commit `ed19a33b`, "fix(xray): wire ZfaXrayElementActionHandler
and live element capture into LiveUiScreenRenderer"). It split the 624-LOC file into:

- `lib/src/widgets/live_ui_screen_renderer.dart` — 162 LOC (public API: `UiScreenLiveIssueKind`,
  `UiScreenLiveIssue`, the `LiveUiScreenRenderer` widget with constructor/fields/`createState`,
  plus `part` of the state file).
- `lib/src/widgets/live_ui_screen_renderer/live_ui_screen_renderer_state.dart` — 488 LOC
  (the `_LiveUiScreenRendererState`: store/link attachment, the patch frame protocol
  (`_onPatch`/`_requestResync`/`_resync`/`_apply`/`_report`), the cached `UiRenderContext`,
  the X-Ray capture/action wiring (`_captureXrayTree`/`_xrayCaptureResolverFor`/`_isNodeVisible`
  with the document-scoped binding resolver from #429), and `build`).

So the work is a **further** decomposition of the 488-LOC state (plus a tidy of the entry)
into the blueprint's four modules under `lib/src/widgets/live_ui/`. #430/#429 behavior
(the local: binding resolution during X-Ray capture, and the `ZfaXrayElementActionHandler`)
must be preserved exactly.

## Summary

Move the live renderer's implementation into cohesive `lib/src/widgets/live_ui/` modules
(renderer shell, node dispatch, binding resolver, action bridge) with the top-level file
as a re-export entry. This is a chore (pure restructuring, no behavior change), not a bug
or feature.

## Constitution Check

- Repo `AGENTS.md` fleet rules: English-only responses; never merge a PR by hand (the pool
  owns the merge — this task opens the PR and stops); work in a `/tmp` clone keyed by the
  pool task id; push after every green commit; request credentials from the pool, never
  guess; bounded commands on this shared host. All honored.
- ZURAFFA MISFIRE RULE: not triggered — this is a refactor with no expected misfire; any
  test/compile failure will be reported with evidence and worked around if real.
- Never hand-edit generated code: no `.zorphy.dart`/generator output touched.
- The public API must not drift (`dart run zuraffa_ci:api_summary --check` green) — the
  re-export entry keeps the same public symbols.

## Affected Paths

- `lib/src/widgets/live_ui_screen_renderer.dart` — becomes the public re-export entry (≤400).
- `lib/src/widgets/live_ui/live_ui_screen_renderer.dart` — NEW: widget shell, constructor,
  tree-root composition (≤350 target).
- `lib/src/widgets/live_ui/live_ui_node_builders.dart` — NEW: live tree-root composition +
  AST dispatch entry (≤400).
- `lib/src/widgets/live_ui/live_ui_binding_resolver.dart` — NEW: the cached document-scoped
  binding resolver and its `local:`/host dispatch + deterministic disposal (≤350).
- `lib/src/widgets/live_ui/live_ui_action_bridge.dart` — NEW: the live frame/stream protocol
  controller and the X-Ray probe/element-capture + action-handler wiring (≤300).
- `lib/src/widgets/live_ui_screen_renderer/live_ui_screen_renderer_state.dart` — DELETED
  (its content moves into the modules above; nothing imports it directly — verified).
- `test/widgets/live_ui_screen_renderer_test.dart`, `test/live_ui/live_ui_patch_morphing_test.dart`
  — unchanged (they exercise the public entry and must stay green).

## Proposed Approach

**Preferred**: A behavior-preserving decomposition into four cohesive modules under
`lib/src/widgets/live_ui/`, with the top-level file reduced to a re-export. The 488-LOC
state is split by responsibility:

- the public API + the State's shell (`build`, `_renderContext`, lifecycle orchestration,
  shared `_context`) stay in `live_ui/live_ui_screen_renderer.dart`;
- the frame/stream protocol controller (store/link attach/detach, `_onPatch`,
  `_requestResync`, `_resync`, `_apply`, `_report`, revision/generation bookkeeping) moves
  to a focused helper;
- the X-Ray capture/action-handler wiring (probe install/uninstall, `_captureXrayTree`,
  `_isNodeVisible`) and the cached document-scoped binding resolver with its `local:`/host
  dispatch move to the binding-resolver and action-bridge modules.

The State keeps its private `_State` convention (same library as the widget, so Dart's
private-State rule holds); the helpers are private and receive the State or explicit
collaborators. The public surface (`LiveUiScreenRenderer`, `UiScreenLiveIssue`,
`UiScreenLiveIssueKind`) is unchanged and re-exported from the top-level entry.

**Alternatives**: (a) leave the 488-LOC state in place and only add thin modules — rejected,
it does not decompose and leaves a >400-LOC file; (b) split by `part` files of one library
— viable but the helpers would not be independently importable modules, so private helper
classes with explicit collaboration are used instead.

**Paths likely to change**: the four new `lib/src/widgets/live_ui/*.dart` files, the
top-level `lib/src/widgets/live_ui_screen_renderer.dart` (re-export), deletion of the old
part file, and the PR body/issue checklist. No test or public-API changes.

**Verification to run**:

- `wc -l` on every file under `lib/src/widgets/live_ui/` and the entry — all ≤400.
- `dart run zuraffa_ci:api_summary --check` — zero public API drift (green).
- `dart format --output=none --set-exit-if-changed` on touched paths; `flutter analyze` on
  touched paths — clean.
- Sliced tests first (`test/widgets/live_ui_screen_renderer_test.dart`,
  `test/live_ui/live_ui_patch_morphing_test.dart`) — green before (baseline: 30/30) and
  after; then the full `flutter test --concurrency=2` once before the final push.

## Risks & Considerations

- **Behavioral regression** in the frame protocol (revision/generation/resync/principal-key
  checks) and the #429 `local:` capture resolution / #430 action handler — mitigated by
  moving code verbatim into helpers and relying on the existing slice + full suite.
- **Public API drift** if a symbol is dropped or the re-export misses one — guarded by
  `api_summary --check` and the barrel export test.
- The blueprint's per-module caps are upper bounds; the binding reality is that the live
  path's node dispatch is shared (`UiRenderContext.render → registry.build`), so the
  node-builders module holds the live root-composition/dispatch entry rather than a
  duplicate of the shared builders.

## Open Questions

- None blocking. The exact split of the frame protocol vs. the action bridge is a judgment
  call; both stay ≤ their caps and the code is verbatim-moved, so behavior is unchanged.
