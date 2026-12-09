#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
UPSTREAM_FILE="$SCRIPT_DIR/UPSTREAM"
SERIES_FILE="$SCRIPT_DIR/patches/series"

fail() { printf 'verify: %s\n' "$*" >&2; exit 1; }
[ -f "$UPSTREAM_FILE" ] || fail "missing UPSTREAM"
[ -f "$SERIES_FILE" ] || fail "missing patches/series"

for key in UPSTREAM_URL UPSTREAM_TAG UPSTREAM_COMMIT; do
  count=$(grep -c "^$key=" "$UPSTREAM_FILE" || true)
  [ "$count" -eq 1 ] || fail "$key must appear exactly once in UPSTREAM"
done

url=$(sed -n 's/^UPSTREAM_URL=//p' "$UPSTREAM_FILE")
tag=$(sed -n 's/^UPSTREAM_TAG=//p' "$UPSTREAM_FILE")
commit=$(sed -n 's/^UPSTREAM_COMMIT=//p' "$UPSTREAM_FILE")
case "$url" in https://github.com/apple-oss-distributions/xnu.git) ;; *) fail "unexpected upstream URL" ;; esac
case "$tag" in xnu-*) ;; *) fail "unexpected upstream tag format" ;; esac
case "$commit" in *[!0-9a-f]*|'') fail "UPSTREAM_COMMIT must be a lowercase hexadecimal SHA" ;; esac
[ "${#commit}" -eq 40 ] || fail "UPSTREAM_COMMIT must be 40 hexadecimal characters"

seen=' '
while IFS= read -r patch_name || [ -n "$patch_name" ]; do
  case "$patch_name" in ''|'#'*) continue ;; esac
  case "$patch_name" in */*|*..*) fail "invalid patch entry: $patch_name" ;; esac
  case "$seen" in *" $patch_name "*) fail "duplicate patch entry: $patch_name" ;; esac
  [ -f "$SCRIPT_DIR/patches/$patch_name" ] || fail "listed patch is missing: $patch_name"
  seen="$seen$patch_name "
done < "$SERIES_FILE"

printf 'AstraXNU kernel metadata: PASS\n'
printf 'Upstream: %s (%s)\n' "$tag" "$commit"
printf 'Patch series: PASS\n'
printf 'No kernel compilation or device compatibility test was performed.\n'
