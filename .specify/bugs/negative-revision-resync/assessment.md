# Bug Assessment: Negative first-frame revision corrupts cursor and drops gap frames during in-flight resync

- **Slug**: negative-revision-resync
- **Created**: 2026-12-31T00:00:00Z
- **Source**: GitHub issue arrrrny/zuraffa_ui#507 (pasted via the pool task brief)
- **Verdict**: valid
- **Severity**: high

## Report (verbatim or summarized)

Issue #507 — "[E8] Negative first-frame revision corrupts cursor and overlapping gap frames during in-flight resync are silently dropped".

Subsystem: `lib/src/widgets/live_ui` (Frame Controller). Evidence paths:
`lib/src/widgets/live_ui/live_ui_node_builders.dart:154-206,259-265`;
`packages/zuraffa_ast/lib/src/ast/ui_screen_live_patch_frame.dart:67`.

Mechanism: a negative first-frame `revision` bypasses `frame.revision > 1`
(`live_ui_node_builders.dart:177`) and sets `_revision = -5`; and
`UiScreenLivePatchFrame.decode` fails to reject `rawRevision < 0`. During
`requestResync` (`:195-206`), newer gap frames at `N+k` hit
`if (_resyncInFlight != null) return;` and are dropped without scheduling a
follow-up resync.

## Symptom

A first live frame carrying a negative revision (e.g. `-5`) is applied and
recorded as the current revision instead of being rejected, so the controller
believes it is behind by a negative amount. Later, while a resync triggered by a
gap is in flight, any newer gap frame that arrives is dropped by the
`_resyncInFlight != null` early return and no follow-up resync is scheduled, so
the controller silently stalls behind the sender.

## Reproduction

1. Drive the live frame controller with a first `UiScreenLivePatchFrame` at
   revision `-5` (or a wire frame with `rawRevision < 0`), then send a gap frame
   while a resync is in flight.
2. Expected: the negative frame is rejected as corrupt (reported, not applied)
   and `_revision` stays unset/valid; gap frames arriving during an in-flight
   resync are caught up by a follow-up resync once the resync completes.
3. Actual (current code): the negative frame is applied and `_revision` becomes
   `-5` (the `:177` guard misses it); the gap frame arriving during the resync
   is dropped with no follow-up, leaving the cursor behind the sender.

([NEEDS CLARIFICATION: the exact host/timeline interleaving in a live link is
pinned by the controller unit harness once it is written; the frame order —
negative first frame, then a gap during an in-flight resync — is the
reproduction the issue describes and is what the regression test exercises.])

## Suspected Code Paths

- `lib/src/widgets/live_ui/live_ui_node_builders.dart:144-193` — `onFrame`: the
  first-frame guard at `:177` is `frame.revision > 1`, which a negative
  revision fails, so it falls through to `apply(...)` and sets `_revision` to
  the negative value; there is no `revision < 0` rejection.
- `lib/src/widgets/live_ui/live_ui_node_builders.dart:195-206` — `requestResync`:
  the `if (_resyncInFlight != null) return;` early return drops a frame that
  would start a resync while one is in flight, with no follow-up scheduled.
- `packages/zuraffa_ast/lib/src/ast/ui_screen_live_patch_frame.dart:64-77` —
  `decode`: accepts any int `rawRevision` including negatives (no
  `rawRevision < 0` rejection).

## Root Cause Hypothesis

High confidence. (a) `onFrame`'s first-frame guard is `frame.revision > 1` at
`:177`; a negative revision is not `> 1`, so the first frame is applied as a
normal delta and `_revision` is set to the negative value instead of being
rejected. (b) `UiScreenLivePatchFrame.decode` does not validate
`rawRevision >= 0`. (c) `requestResync` drops any frame that would start a
resync while one is in flight and never schedules the follow-up that would
catch up to the frames that arrived during the resync. Three distinct gaps, all
converging on the same silent-corruption/stall symptom.

## Proposed Remediation

**Preferred**: reject `revision < 0` in both `UiScreenLivePatchFrame.decode`
(throw `FormatException`) and `_LiveUiFrameController.onFrame` (report via
`UiScreenLiveIssueKind.corruptFrame` and return). Track the highest revision of
frames dropped while a resync is in flight (`_maxSeenRevision`) and, when the
in-flight resync completes, start a follow-up resync when
`_maxSeenRevision > _revision`.

**Alternatives**: (a) in `requestResync`, when `_resyncInFlight != null`, defer
the frame to a pending queue drained on completion — equivalent behavior, more
state; (b) after a resync completes, unconditionally resync when the sender's
last known revision is unknown — would resync spuriously; not preferred.

**Files likely to change**:
- `packages/zuraffa_ast/lib/src/ast/ui_screen_live_patch_frame.dart` (decode guard)
- `lib/src/widgets/live_ui/live_ui_node_builders.dart` (onFrame guard + `_maxSeenRevision` + follow-up resync)

**Tests to add or update**:
- `packages/zuraffa_ast`: `UiScreenLivePatchFrame.decode` rejects a wire frame
  with a negative revision (throws `FormatException`).
- live_ui controller harness: a negative first frame is rejected and does not
  become `_revision`; gap frames arriving during an in-flight resync are caught
  up by a follow-up resync (the §4 failing test is the reproduction).

## Risks & Considerations

- Making `decode` throw for negative revisions rejects wire frames from any
  sender that emits negative revisions — but revisions are monotonic counters
  that start at 0/1, so a negative revision is always corrupt. Low risk.
- The follow-up resync costs one host `resync()` call in the gap-during-resync
  case, which is exactly the case that currently stalls. Bounded.
- Changing a private method (`doResync`) to take the revision it applies rather
  than a whole frame is contained to the fix; the frame's `patch` is not read
  by `doResync`.

## Open Questions

- None blocking. The follow-up resync reuses the host `resync()` callback, whose
  snapshot is authoritative regardless of the trigger revision.