#!/usr/bin/env bash
# validate.sh — the deterministic gate for the Archon "validate" node.
#
# Why a shell script and not an AI prompt? Because validation should fail the
# same way every time. Archon runs this directly (no model in the loop) and
# uses the exit code to decide whether to advance the DAG or trigger a fix.
#
# Anything that must be true before code is allowed to ship goes here:
#   - typecheck
#   - unit tests
#   - lint / formatter
#   - custom invariants (schema check, build, smoke test, etc.)
#
# Output goes to $ARTIFACTS_DIR/validation.log so downstream review nodes can
# cite specific failures.

set -euo pipefail

ARTIFACTS_DIR="${ARTIFACTS_DIR:-./.archon-artifacts}"
mkdir -p "$ARTIFACTS_DIR"
LOG="$ARTIFACTS_DIR/validation.log"

# `tee` so output also streams to the workflow run UI.
exec > >(tee "$LOG") 2>&1

echo "==> typecheck"
bun run typecheck

echo "==> tests"
bun test

echo "==> validate.sh OK"
