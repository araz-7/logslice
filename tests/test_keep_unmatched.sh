#!/usr/bin/env bash
set -euo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf -- "$TMP"' EXIT

cat > "$TMP/input.log" <<'LOG'
2025-03-01T10:00:00Z kept
plain line
2025-03-01T11:00:00Z excluded
LOG

"$ROOT/bin/logslice" --from 2025-03-01T10:00:00Z --to 2025-03-01T11:00:00Z --keep-unmatched --input "$TMP/input.log" > "$TMP/out.log"
expected='2025-03-01T10:00:00Z kept
plain line'
actual=$(cat "$TMP/out.log")
[[ $actual == "$expected" ]]
