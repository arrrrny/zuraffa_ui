# Bug Assessment: E16 remainder — non-RFC-6901 array pointers and double `patch.apply()` per live frame

- **Slug**: rfc6901-pointers-single-apply
- **Created**: 2026-12-31T00:00:00Z
- **Source**: pasted text — arrrrny/zuraffa_ui issue #515, narrowed by the 2026-12-30 overlap comment (oracle-whole round 13)
- **Verdict**: valid
- **Severity**: low

## Report (verbatim/normalized)

Issue #515 title: "[E16] Non-RFC-6901 array pointers (`$path[$i]`, `'//key'`), missing `UiActionDispatcher.dispose()`, and double `patch.apply()` per live frame".

The 2026-12-30 comment (oracle-whole bundle for zuraffa_ui, round 13 @ ca6dfc45) narrows the issue to the **uncovered remainder of E16**:
- non-RFC-6901 array pointers — `$path[$i]` at `ui_screen_boundary_parser.dart:298` and `ui_action_template.dart:236,255,329`;
- double `patch.apply()` per live frame at `live_ui_node_builders.dart:272,307`.

`UiActionDispatcher.dispose()` and the `local:` namespace are tracked in **#488** (now CLOSED with both delivered) — out of scope for this task.

## Symptom

Trust-boundary violation/JSON-pointer paths are built with bracket notation (`/root/children[1]/contractId`, `/lines[0]/sku`) instead of RFC 6901 (`/root/children/1/contractId`, `/lines/0/sku`), so reported paths do not resolve as JSON pointers. Independently, the live frame controller invokes `patch.apply()` twice per frame — once to compute the validation copy, once inside `ZfaStore.patch` (which re-applies via `patchRaw`) — while committing the re-applied result instead of the validated one.

## Reproduction

1. Pointers: parse/guard a document with a duplicate `contractId` under `children[1]`; the violation path reads `/root/children[1]/contractId` (bracket), not `/root/children/1/contractId` (RFC 6901). Same for a list element in the action-template guard/interpolate (`/lines[0]/sku`).
2. Double apply: drive one patch frame through `LiveUiScreenRenderer` with a counting `ZorphyPatch`; `apply` is invoked twice (validation + store commit) instead of once.

## Suspected Code Paths

- `packages/zuraffa_ast/lib/src/boundary/ui_screen_boundary_parser.dart:298` (raw-guard list path), `:367` (`children[$i]`), `:389` (`items[$i]`) — bracket-notation violation paths.
- `packages/zuraffa_ast/lib/src/dispatch/ui_action_template.dart:261` (guard list path), `:335` (interpolate list path) — bracket-notation violation paths. Map-key paths (:236/:320) already use `escapePointerToken` (RFC 6901 `~0`/`~1`); the bracket form is the remaining non-RFC-6901 site.
- `lib/src/widgets/live_ui/live_ui_node_builders.dart:316` (manual `patch.apply` for validation) and `:351` (`store.patch(descriptor, id, patch)` re-applies via `ZfaStore.patch`→`patchRaw`, committing the re-applied result instead of the validated `next`).

## Root Cause Hypothesis

High confidence. The path builders concatenate a list index in bracket notation (`$path[$i]`, `$path/children[$i]`) rather than appending `/<i>`, producing non-RFC-6901 pointers. The live controller applies the patch to compute `next`, validates it, then calls `store.patch` with the original patch, which applies it a second time (`ZfaStore.patch`→`_indexes.patchRaw`→`patch.apply`) and stores that result — so the validated document is discarded and `apply` runs twice. `ZfaStore.upsert(descriptor, entity)` stores the entity directly with no re-apply (zaffa_store.dart:187-195), so committing the already-computed, validated `next` via `upsert` applies the patch exactly once.

## Proposed Remediation

**Preferred**:
1. Standardize the five list-path builders to RFC 6901 (`$path/$i`, `$path/children/$i`, `$path/items/$i`); map-key paths already escape via `escapePointerToken` and need no change.
2. In `_LiveUiFrameController.apply`, keep the single `patch.apply` (line 316), validate `next`, and commit it with `store.upsert(UiScreenDocument.descriptor, next)` (the same path `doResync` uses at line 304) instead of `store.patch(descriptor, screenId, patch)`; keep the principal-key check and validate-before-commit ordering. This makes `apply` run once and commits the validated document.

**Alternatives**: add a store `applyAndReturn`/`commitValue` method — broader surface change, not minimal. Reordering to commit-then-validate breaks fail-closed. Rejected.

**Files likely to change**:
- `packages/zuraffa_ast/lib/src/boundary/ui_screen_boundary_parser.dart` (3 sites)
- `packages/zuraffa_ast/lib/src/dispatch/ui_action_template.dart` (2 sites)
- `lib/src/widgets/live_ui/live_ui_node_builders.dart` (1 site: commit via upsert)
- tests: `test/boundary/ui_screen_boundary_parser_test.dart`, `packages/zuraffa_ast/test/action_template_test.dart`, new `test/live_ui/live_ui_single_apply_test.dart`
- `.specify/bugs/rfc6901-pointers-single-apply/assessment.md` (this artifact)

**Tests to add/update**:
- Parser: duplicate-`contractId` path is `/root/children/1/contractId` (RFC 6901), not `[1]`; raw-guard list violation uses `/i`; map key with `/` escapes to `~1` (not `//key`).
- Template: list-element path is `/lines/0/sku`, not `[0]`; map-key path escapes `/` to `~1`.
- Live: one frame with a counting patch invokes `apply` exactly once and commits the patched document.

## Risks & Considerations

- Changing path text updates existing assertions that encoded the buggy bracket form (parser test lines 108/128/473/482/605/606; template test line 179) — those expectations move to the RFC 6901 form as part of the behavior change (corrected, not weakened).
- Committing via `upsert` instead of `patch` must preserve the store key (document principal key == screenId, asserted before commit) and the reactivity notification — `doResync` already relies on `upsert` for the same document, so this is the established full-document commit path.
- The v8 codemod `lib/src/migration/ui_v8_codemod/migration_nodes_leaf.dart` also builds `$path[$i]` but is not named by the issue and is not the trust boundary → out of scope (do not expand).

## Open Questions

- [NEEDS CLARIFICATION: none blocking — the 2026-12-30 comment resolves the scope split vs #488.]
- Whether any consumer depends on the bracket-notation path text; the issue explicitly requests RFC 6901, so the corrected form is intended.