#!/usr/bin/env bash
# gate-timeout: 28800
# Run this repository's GitHub Actions workflows through zuraffa_ci.
#
# Fleet activation contract (issue #322): the engine pin lives in
# ZURAFFA_CI_VERSION (default ^1.5.7). scripts/zci_engine.sh activates that
# pin whenever the globally activated zuraffa_ci does not satisfy it, so the
# gate never runs a stranger; `zci_engine_guard` fails with the remedy
# instead. The gate itself is zuraffa_ci:local_ci (bin/local_ci.dart).
#
# The `# gate-timeout:` header above is read by gate-run.sh, which otherwise
# falls back to 5400s. The changed-scope mutation sweep is measured in hours,
# so the fallback would kill the gate long before the sweep could finish.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PATH="${PUB_CACHE:-$HOME/.pub-cache}/bin:$PATH"
export PATH
: "${ZURAFFA_CI_VERSION:=^1.5.7}"
export ZURAFFA_CI_VERSION

# The engine's per-step hard ceiling defaults to 45m (zuraffa_ci), which is
# below one shard of the changed-scope sweep. Raise it for a gate invocation;
# the idle watchdog still kills a silent, CPU-flat step, and gate-run.sh's
# budget still bounds the whole run. A caller-supplied --step-timeout/--timeout
# wins. A non-flag first argument (a subcommand, if one is ever added) is
# dispatched on its own and receives no adapter flags, so it is never given a
# flag its parser does not know.
STEP_TIMEOUT_DEFAULT=18000
# Both exec sites use ${step_timeout_args[@]+"${step_timeout_args[@]}"} rather
# than "${step_timeout_args[@]}": bash < 4.4 (macOS /bin/bash 3.2) treats an
# empty array expansion under `set -u` as an unbound variable.
step_timeout_args=()
if [ $# -eq 0 ] || [ "${1#-}" != "$1" ]; then
    has_timeout=0
    for arg in "$@"; do
        case "$arg" in
            --step-timeout|--step-timeout=*|--timeout|--timeout=*) has_timeout=1 ;;
        esac
    done
    if [ "$has_timeout" -eq 0 ]; then
        step_timeout_args=(--step-timeout "$STEP_TIMEOUT_DEFAULT")
    fi
fi

if [ -n "${ZURAFFA_CI_PACKAGE:-}" ]; then
    case "$ZURAFFA_CI_PACKAGE" in
        /*) PACKAGE_DIR="$ZURAFFA_CI_PACKAGE" ;;
        *) PACKAGE_DIR="$PWD/$ZURAFFA_CI_PACKAGE" ;;
    esac
    if [ ! -f "$PACKAGE_DIR/pubspec.yaml" ]; then
        echo "local_ci: no zuraffa_ci at $PACKAGE_DIR" >&2
        exit 2
    fi
    cd "$ROOT_DIR"
    exec dart run "$PACKAGE_DIR/bin/local_ci.dart" --repo "$ROOT_DIR" \
        ${step_timeout_args[@]+"${step_timeout_args[@]}"} "$@"
fi

. "$ROOT_DIR/scripts/zci_engine.sh"
zci_engine_guard || exit 2
cd "$ROOT_DIR"
exec dart pub global run zuraffa_ci:local_ci --repo "$ROOT_DIR" \
    ${step_timeout_args[@]+"${step_timeout_args[@]}"} "$@"
