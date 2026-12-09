#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
UPSTREAM_FILE="$SCRIPT_DIR/UPSTREAM"
SERIES_FILE="$SCRIPT_DIR/patches/series"
DEST=${1:-"$REPO_ROOT/build/xnu"}
PARENT=$(dirname -- "$DEST")
BASE=$(basename -- "$DEST")
TMP=""

fail() { printf 'assemble: %s\n' "$*" >&2; exit 1; }
cleanup() { if [ -n "$TMP" ] && [ -d "$TMP" ]; then rm -rf -- "$TMP"; fi; }
trap cleanup EXIT HUP INT TERM

[ -f "$UPSTREAM_FILE" ] || fail "missing kernel/UPSTREAM"
[ -f "$SERIES_FILE" ] || fail "missing kernel/patches/series"
command -v git >/dev/null 2>&1 || fail "git is required"
command -v cp >/dev/null 2>&1 || fail "cp is required"
[ ! -e "$DEST" ] || fail "destination already exists: $DEST"

UPSTREAM_URL=$(sed -n 's/^UPSTREAM_URL=//p' "$UPSTREAM_FILE")
UPSTREAM_TAG=$(sed -n 's/^UPSTREAM_TAG=//p' "$UPSTREAM_FILE")
UPSTREAM_COMMIT=$(sed -n 's/^UPSTREAM_COMMIT=//p' "$UPSTREAM_FILE")
[ -n "$UPSTREAM_URL" ] && [ -n "$UPSTREAM_TAG" ] && [ -n "$UPSTREAM_COMMIT" ] ||
  fail "UPSTREAM must define URL, TAG, and COMMIT"

mkdir -p -- "$PARENT"
TMP=$(mktemp -d "$PARENT/.${BASE}.assemble.XXXXXX")
SOURCE="$TMP/source"

printf 'Fetching Apple XNU %s...\n' "$UPSTREAM_TAG"
git clone --quiet --filter=blob:none --no-checkout "$UPSTREAM_URL" "$SOURCE"
git -C "$SOURCE" fetch --quiet --depth 1 origin "refs/tags/$UPSTREAM_TAG:refs/tags/$UPSTREAM_TAG"
git -C "$SOURCE" checkout --quiet --detach "$UPSTREAM_TAG"

ACTUAL_COMMIT=$(git -C "$SOURCE" rev-parse HEAD)
[ "$ACTUAL_COMMIT" = "$UPSTREAM_COMMIT" ] ||
  fail "upstream pin mismatch: expected $UPSTREAM_COMMIT, got $ACTUAL_COMMIT"

while IFS= read -r patch_name || [ -n "$patch_name" ]; do
  case "$patch_name" in ''|'#'*) continue ;; esac
  case "$patch_name" in */*|*..*) fail "invalid patch entry: $patch_name" ;; esac
  PATCH="$SCRIPT_DIR/patches/$patch_name"
  [ -f "$PATCH" ] || fail "listed patch is missing: $PATCH"
  printf 'Applying %s...\n' "$patch_name"
  git -C "$SOURCE" apply --check "$PATCH"
  git -C "$SOURCE" apply "$PATCH"
done < "$SERIES_FILE"

OVERLAY="$SCRIPT_DIR/overlay/xnu-root"
if [ -d "$OVERLAY" ]; then
  cp -R "$OVERLAY/." "$SOURCE/"
fi

mv -- "$SOURCE" "$DEST"
printf 'Prepared XNU source at: %s\n' "$DEST"
printf 'Upstream revision: %s\n' "$ACTUAL_COMMIT"
printf 'This is source preparation only; no kernel build or device boot was performed.\n'
