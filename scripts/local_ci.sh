#!/usr/bin/env bash
# local_ci.sh — the standardized local gate (issue #322).
#
# The gate is zuraffa_ci's own runner: `dart run zuraffa_ci:local_ci`
# reproduces this repository's pull_request workflows (analyze/test/coverage/
# format and every other PR workflow, minus the hosted-only mutation sweeps).
# This file is the one-line adapter the fleet standardizes on, with the engine
# pin guarded: scripts/zci_engine.sh activates the pinned zuraffa_ci globally
# whenever the activated engine does not satisfy ZURAFFA_CI_VERSION, and fails
# with the remedy instead of running a stranger.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=zci_engine.sh
. "$here/zci_engine.sh"

# The standardized engine pin (issue #322): ^1.5.7. A caret so the latest 1.x
# satisfying the floor is used; the guard enforces exactly this floor.
export ZURAFFA_CI_VERSION="${ZURAFFA_CI_VERSION:-^1.5.7}"

zci_engine_guard || exit 2

exec dart run zuraffa_ci:local_ci "$@"
