#!/usr/bin/env bash
#
# Push the upstream-sync merge to the fork's master without losing the race
# against a concurrent merge.
#
# The daily sync job can spend hours in the runner queue, and master may
# advance while it waits (a PR merged in that window). A plain
# `git push origin master` is then rejected as a non-fast-forward and the
# whole run fails:
#
#   ! [rejected] master -> master (non-fast-forward)
#
# (issue #202, run 49964804303). This script merges the new tip into the sync
# merge before every attempt and retries a bounded number of times, so a
# concurrent merge lands beside the sync instead of failing it.
#
# It never rewrites history: the sync merge commit stays an ancestor, the new
# tip is merged in as a second parent. A conflicting merge aborts the run with
# nothing pushed, so a human resolves it per the fork upstream sync policy in
# AGENTS.md.
#
# Invariants (all covered by the node test beside it):
#   - a pushed sync always fast-forwards master;
#   - a master that advanced cleanly is preserved, not discarded;
#   - a conflicting advanced master is neither pushed nor left mid-merge;
#   - derived artefacts regenerated after the merge are committed before push.
#
# Exit codes: 0 pushed; 1 push or regeneration failed; 3 the advanced tip
# conflicted with the sync merge (nothing pushed, merge aborted). The workflow
# routes 3 to the same sync-conflict issue step as an upstream merge conflict.

set -euo pipefail

TARGET_REF="${TARGET_REF:-master}"
PUSH_ATTEMPTS="${PUSH_ATTEMPTS:-3}"
PUSH_RETRY_SLEEP="${PUSH_RETRY_SLEEP:-10}"
# Optional command that regenerates derived artefacts (the Zfa brand map, the
# CLI hashes) after a race-merge moved HEAD: the workflow generated them from
# the pre-merge tree, so a concurrent commit touching lib/** can leave them
# stale in the pushed tree. Its delta, if any, is committed on top of the merge.
POST_MERGE_CMD="${POST_MERGE_CMD:-}"
EXIT_CONFLICT=3

regenerate_after_merge() {
  local before="$1"
  # Only a merge that actually moved HEAD can invalidate the artefacts.
  if [ "$(git rev-parse HEAD)" = "$before" ] || [ -z "$POST_MERGE_CMD" ]; then
    return 0
  fi
  # A subshell keeps an `exit` in the hook from terminating this script before
  # the error annotation below.
  if ! ( eval "$POST_MERGE_CMD" ); then
    echo "::error::regenerating the derived artefacts after the race-merge failed; nothing pushed." >&2
    exit 1
  fi
  if [ -n "$(git status --porcelain)" ]; then
    git add -A
    git commit --quiet -m "chore: regenerate derived artefacts after merging the advanced ${TARGET_REF}"
  fi
}

for ((attempt = 1; attempt <= PUSH_ATTEMPTS; attempt++)); do
  # The explicit refspec is what guarantees refs/remotes/origin/<ref> is the
  # fetched tip even in a checkout whose remote refspec was trimmed.
  git fetch --quiet origin "+refs/heads/${TARGET_REF}:refs/remotes/origin/${TARGET_REF}"
  before="$(git rev-parse HEAD)"
  if ! git merge --no-edit "origin/${TARGET_REF}"; then
    conflicted="$(git diff --name-only --diff-filter=U | sort || true)"
    git merge --abort || true
    # The workflow reads these to open its sync-conflict issue; a standalone
    # run has no GITHUB_OUTPUT and just gets the error below.
    if [ -n "${GITHUB_OUTPUT:-}" ]; then
      {
        echo "conflicts<<SYNC_PUSH_CONFLICTS_EOF"
        printf '%s\n' "$conflicted"
        echo "SYNC_PUSH_CONFLICTS_EOF"
        echo "target_tip=$(git rev-parse "origin/${TARGET_REF}")"
      } >> "$GITHUB_OUTPUT"
    fi
    echo "::error::${TARGET_REF} advanced while the sync was running and merging it conflicted; resolve manually (AGENTS.md, fork upstream sync policy)." >&2
    exit "$EXIT_CONFLICT"
  fi
  regenerate_after_merge "$before"
  if git push origin "${TARGET_REF}"; then
    exit 0
  fi
  if [ "$attempt" -lt "$PUSH_ATTEMPTS" ]; then
    echo "::warning::push to ${TARGET_REF} was rejected; retrying (${attempt}/${PUSH_ATTEMPTS})" >&2
    sleep "$PUSH_RETRY_SLEEP"
  fi
done

echo "::error::could not push the upstream sync to ${TARGET_REF} after ${PUSH_ATTEMPTS} attempts." >&2
exit 1
