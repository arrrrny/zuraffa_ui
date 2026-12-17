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
#   - a conflicting advanced master is neither pushed nor left mid-merge.

set -euo pipefail

TARGET_REF="${TARGET_REF:-master}"
PUSH_ATTEMPTS="${PUSH_ATTEMPTS:-3}"
PUSH_RETRY_SLEEP="${PUSH_RETRY_SLEEP:-10}"

for ((attempt = 1; attempt <= PUSH_ATTEMPTS; attempt++)); do
  # The explicit refspec is what guarantees refs/remotes/origin/<ref> is the
  # fetched tip even in a checkout whose remote refspec was trimmed.
  git fetch --quiet origin "+refs/heads/${TARGET_REF}:refs/remotes/origin/${TARGET_REF}"
  if ! git merge --no-edit "origin/${TARGET_REF}"; then
    git merge --abort || true
    echo "::error::${TARGET_REF} advanced while the sync was running and merging it conflicted; resolve manually (AGENTS.md, fork upstream sync policy)." >&2
    exit 1
  fi
  if git push origin "${TARGET_REF}"; then
    exit 0
  fi
  echo "::warning::push to ${TARGET_REF} was rejected; retrying (${attempt}/${PUSH_ATTEMPTS})" >&2
  sleep "$PUSH_RETRY_SLEEP"
done

echo "::error::could not push the upstream sync to ${TARGET_REF} after ${PUSH_ATTEMPTS} attempts." >&2
exit 1
