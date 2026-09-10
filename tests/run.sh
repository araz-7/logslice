#!/usr/bin/env bash
set -euo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
RUN="$ROOT/bin/logslice"
TMP=$(mktemp -d)
trap 'rm -rf -- "$TMP"' EXIT

fail() {
  printf 'not ok: %s\n' "$*" >&2
  exit 1
}

pass() {
  printf 'ok: %s\n' "$*"
}

cat > "$TMP/iso.log" <<'LOG'
2025-03-01T09:59:59Z before
2025-03-01T10:00:00Z start
2025-03-01T10:30:00Z middle
2025-03-01T11:00:00Z end
2025-03-01T11:00:01Z after
plain text
LOG

"$RUN" --from 2025-03-01T10:00:00Z --to 2025-03-01T11:00:00Z --input "$TMP/iso.log" > "$TMP/iso.out"
cat > "$TMP/iso.expected" <<'LOG'
2025-03-01T10:00:00Z start
2025-03-01T10:30:00Z middle
LOG
diff -u "$TMP/iso.expected" "$TMP/iso.out" || fail 'ISO window'
pass 'ISO window'

cat > "$TMP/epoch.log" <<'LOG'
1740823199 before
1740823200 start
1740825000 middle
1740826800 end
1740826801 after
LOG

"$RUN" --from 1740823200 --to 1740826800 --input "$TMP/epoch.log" > "$TMP/epoch.out"
cat > "$TMP/epoch.expected" <<'LOG'
1740823200 start
1740825000 middle
LOG
diff -u "$TMP/epoch.expected" "$TMP/epoch.out" || fail 'epoch window'
pass 'epoch window'

"$RUN" --from 2025-03-01T10:00:00Z --to 2025-03-01T11:00:00Z --input "$TMP/iso.log" --output "$TMP/file.out"
diff -u "$TMP/iso.expected" "$TMP/file.out" || fail 'file output'
pass 'file output'

cat > "$TMP/unmatched.log" <<'LOG'
2025-03-01T10:00:00Z start
plain text
2025-03-01T11:00:00Z end
LOG
"$RUN" --from 2025-03-01T10:00:00Z --to 2025-03-01T11:00:00Z --keep-unmatched --input "$TMP/unmatched.log" > "$TMP/unmatched.out"
cat > "$TMP/unmatched.expected" <<'LOG'
2025-03-01T10:00:00Z start
plain text
LOG
diff -u "$TMP/unmatched.expected" "$TMP/unmatched.out" || fail 'keep unmatched'
pass 'keep unmatched'

set +e
"$RUN" --from 2025-03-01T11:00:00Z --to 2025-03-01T10:00:00Z --input "$TMP/iso.log" >/dev/null 2>&1
status=$?
set -e
[[ $status -eq 2 ]] || fail "invalid window exit $status"
pass 'invalid window'

set +e
"$RUN" --from 2025-03-01T10:00:00Z --to 2025-03-01T11:00:00Z --input "$TMP/missing.log" >/dev/null 2>&1
status=$?
set -e
[[ $status -eq 2 ]] || fail "missing input exit $status"
pass 'missing input'
