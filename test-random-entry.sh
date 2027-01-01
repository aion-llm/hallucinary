#!/bin/sh
# Checks that random-entry prints exactly one entry, many times over.
dir=$(dirname "$0")
i=0
while [ "$i" -lt 20 ]; do
  out=$("$dir/random-entry") || { echo "FAIL: non-zero exit"; exit 1; }
  lines=$(printf '%s\n' "$out" | wc -l | tr -d ' ')
  case "$out" in '**'*) ;; *) echo "FAIL: not an entry: $out"; exit 1;; esac
  [ "$lines" -eq 1 ] || { echo "FAIL: $lines lines"; exit 1; }
  i=$((i + 1))
done
out=$("$dir/random-entry" "Hallucination") || { echo "FAIL: lookup"; exit 1; }
case "$out" in '**hallucination** *(noun)*'*) ;; *) echo "FAIL: wrong lookup: $out"; exit 1;; esac
"$dir/random-entry" "no such word" 2>/dev/null && { echo "FAIL: missing word should exit 1"; exit 1; }
out=$("$dir/random-entry" --random) || { echo "FAIL: --random"; exit 1; }
case "$out" in '**'*) ;; *) echo "FAIL: --random printed: $out"; exit 1;; esac
# It must actually vary: 30 runs should not all print the same entry.
distinct=$(i=0; while [ "$i" -lt 30 ]; do "$dir/random-entry"; i=$((i + 1)); done | sort -u | wc -l | tr -d ' ')
[ "$distinct" -ge 2 ] || { echo "FAIL: 30 runs gave $distinct distinct entry"; exit 1; }
echo "PASS: 20 runs, one entry each; lookup works"
