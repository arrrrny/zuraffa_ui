#!/usr/bin/env bash
# local_ci.sh — run THIS repo's CI gate locally through the standardized
# zuraffa_ci engine (the fleet CI contract).
#
# The gate definition lives in arrrrny/zuraffa_ci. This script only pins the
# engine, guards that a satisfying zuraffa_ci is activated, and delegates to
# `zuraffa_ci:local_ci`, which parses `.github/workflows/*` at run time, picks
# the workflow for the simulated event (default: pull_request) and executes its
# jobs and steps in order. Edit the workflow and the local run changes with it
# — there is no second copy to drift from.
#
# Usage (every flag belongs to the engine — `zuraffa_ci:local_ci --help`):
#   ./scripts/local_ci.sh                  run the gate (every job, in order)
#   ./scripts/local_ci.sh --dry-run        print the plan and its cost hints, run nothing
#   ./scripts/local_ci.sh --plan           alias for --dry-run
#   ./scripts/local_ci.sh --list           list workflows and jobs, run nothing
#   ./scripts/local_ci.sh --job <id>       run one job (by job id)
#   ./scripts/local_ci.sh --event push     simulate the push-triggered workflow
#   ./scripts/local_ci.sh --workflow X     restrict to workflow file(s), repeatable
#   ./scripts/local_ci.sh --keep-going     do not stop at the first failure
#   ./scripts/local_ci.sh --json           machine-readable report
#   ./scripts/local_ci.sh -v               echo each command before running it
#
# ZURAFFA_CI_VERSION defaults to ^1.5.7 (the fleet pin); override it in the
# environment to run against a different engine major.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export ZURAFFA_CI_VERSION="${ZURAFFA_CI_VERSION:-^1.5.7}"

# shellcheck source=zci_engine.sh
. "$here/zci_engine.sh"
zci_engine_guard || exit 2

exec dart run zuraffa_ci:local_ci "$@"