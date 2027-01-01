#!/bin/sh
# Checks README.md entries: well-formed, alphabetical (after the first), no duplicates.
dir=$(dirname "$0")
awk '
/^\*\*/ {
  n++
  if ($0 !~ /^\*\*[^*]+\*\* \*\([^)]+\)\*: /) { print "FAIL: malformed entry: " $0; bad = 1; next }
  w = $0; sub(/^\*\*/, "", w); sub(/\*\*.*/, "", w); w = tolower(w)
  if (w in seen) { print "FAIL: duplicate entry: " w; bad = 1 }
  seen[w] = 1
  if (n > 1 && w < prev) { print "FAIL: out of order: " w " after " prev; bad = 1 }
  if (n > 1) prev = w
}
END {
  if (bad) exit 1
  print "PASS: " n " entries, well-formed, alphabetical, unique"
}' "$dir/README.md"
