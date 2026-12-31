# Bug Assessment: jsonValueEquals/jsonValueHash exponential blowup on diamond DAG / cyclic containers

- **Slug**: json-value-explosion
- **Created**: 2026-12-31T01:15:00Z
- **Source**: https://github.com/arrrrny/zuraffa_ui/issues/503 (pasted issue body)
- **Verdict**: valid
- **Severity**: high

## Report (verbatim or summarized)

Issue #503 (arrrrny/zuraffa_ui, label `bug`, `high`, `engine-audit`, `dos`):
`jsonValueEquals` and `jsonValueHash` in
`packages/zuraffa_ast/lib/src/ast/ui_wire_result.dart` (lines 149-232) rely
solely on `frame.depth > maxDepth` (64), like `isJsonSafe` but without an
identity `onPath` set or a visit budget. A diamond DAG (`m[k] = [prev, prev]`
repeated) or a cyclic container referencing itself at two keys traverses up to
`2^64` paths before hitting the depth bound, freezing the UI isolate.

## Symptom

Comparing or hashing a cyclic / diamond-shaped JSON value takes exponential
time (up to 2^depth) instead of linear/bounded time, hanging the isolate.

## Reproduction

Measured on the unfixed `master` (HEAD 3084a6ff) with the narrowed workspace
(the repo's root/example packages have a pre-existing path-vs-hosted
`zuraffa_ui_testing` resolution conflict unrelated to this change):

- Diamond DAG (`{'l': prev, 'r': prev}` per level, two structurally-equal
  distinct roots), `jsonValueEquals` / `jsonValueHash`, default depth 64:

  | depth | jsonValueEquals | jsonValueHash |
  |------|------------------|----------------|
  | 22   | 5475 ms          | 9725 ms        |
  | 24   | 22458 ms (~4.1x/+2) | 38754 ms (~4x/+2) |

  depth 26 did not finish inside the 110 s cap — the ~4x-per-+2 trend is the
  exponential blow-up the issue reports.
- Two-key self-cycle (`m['a']=m; m['b']=m` vs a distinct copy),
  `jsonValueHash` at default depth: did not terminate in 2m44s (killed) —
  ~2^64 paths.

The RED regression test (`test/ui_wire_result_test.dart`) fails to compile on
the unfixed tree (`No named parameter 'maxVisitedValues'`) and passes once the
fix lands.

## Suspected Code Paths

- `packages/zuraffa_ast/lib/src/ast/ui_wire_result.dart:149-176` —
  `jsonValueEquals`: iterative stack, depth-bound only, no `onPath`, no budget.
- `packages/zuraffa_ast/lib/src/ast/ui_wire_result.dart:184-232` —
  `jsonValueHash`: same, re-walks shared subvalues per path.
- Sibling reference: `lib/src/boundary/ui_screen_boundary_parser.dart`
  `_guardRawPayload` already uses `HashSet<Object>.identity()` `onPath` with
  leave-frames plus `maxVisitedValues`/`maxNodes` budgets — the pattern to
  mirror.

## Root Cause Hypothesis

Both functions bound only by `depth > maxDepth` and re-walk a shared subvalue
once per path instead of tracking containers currently on the path and counting
total visits. An acyclic diamond (shared subvalue) or a cycle re-enters
containers exponentially often before the depth cap trips. Confidence: high
(code read + measured 4x-per-+2 scaling).

## Proposed Remediation

Mirror the sibling guard in both functions:

1. `final onPath = HashSet<Object>.identity()` with enter/leave frames (a
   `_EqualityLeave` for the equality walk; a `_HashKind.leave` for the hash)
   so a container already on the current path is a cycle.
2. A `maxVisitedValues` budget (default `50000`, matching the sibling
   parser), counted per container pair; on breach return a bounded answer
   (`false` for equality, `0` for the hash, consistent with the existing
   depth-bound constant).
3. For a cycle in `jsonValueEquals`, return `identical(left, right)` (the
   file's documented "a cyclic value is equal only to itself"); the hash
   emits a constant for a cyclic sub-value.

Normal acyclic inputs keep byte-identical traversal and hash values (the
enter/leave frames and budget only fire on cycles/breach).

**Files likely to change**:
- `packages/zuraffa_ast/lib/src/ast/ui_wire_result.dart`
- `packages/zuraffa_ast/test/ui_wire_result_test.dart` (regression tests)

**Tests to add or update**: the RED regression file (cycle-by-identical,
diamond over budget bounded, small diamond under budget still equal,
diamond hash bounded), plus acyclic-shared / map-order / flat-array guards so
the normal path is provably unchanged.

## Risks & Considerations

- The budget can answer `false`/`0` for equal inputs that exceed
  `maxVisitedValues` — a documented, deliberate DoS bound (the existing
  depth bound already answers `false` for deep inputs). Default 50000 matches
  the sibling parser; callers may raise it.
- Hash values for acyclic in-budget inputs must not change (they feed
  `hashCode` in `ui_contract_patch_frame.dart` / `ui_intent_template.dart`);
  the refactor keeps the normal-path combining order identical.

## Open Questions

- [NEEDS CLARIFICATION: none — the issue body carries the mechanism, fix and
  verify; this assessment records the measured reproduction.]