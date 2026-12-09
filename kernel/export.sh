#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
UPSTREAM_FILE="$SCRIPT_DIR/UPSTREAM"
WORKTREE=${1:-}
OUTPUT=${2:-}

fail() { printf 'export: %s\n' "$*" >&2; exit 1; }
[ -n "$WORKTREE" ] && [ -n "$OUTPUT" ] ||
  fail "usage: kernel/export.sh WORKTREE OUTPUT.patch"
[ -d "$WORKTREE/.git" ] || fail "WORKTREE must be a Git checkout"
[ -f "$UPSTREAM_FILE" ] || fail "missing kernel/UPSTREAM"
[ ! -e "$OUTPUT" ] || fail "output already exists: $OUTPUT"

UPSTREAM_COMMIT=$(sed -n 's/^UPSTREAM_COMMIT=//p' "$UPSTREAM_FILE")
[ -n "$UPSTREAM_COMMIT" ] || fail "UPSTREAM_COMMIT is not set"
ACTUAL_BASE=$(git -C "$WORKTREE" rev-parse HEAD^{commit})
[ "$ACTUAL_BASE" = "$UPSTREAM_COMMIT" ] ||
  fail "worktree HEAD is not the pinned upstream commit; refusing ambiguous export"

mkdir -p -- "$(dirname -- "$OUTPUT")"
git -C "$WORKTREE" diff --binary "$UPSTREAM_COMMIT" -- > "$OUTPUT"
printf 'Exported tracked changes to: %s\n' "$OUTPUT"
printf 'Note: untracked files are not included; add new files through overlay/xnu-root.\n'
