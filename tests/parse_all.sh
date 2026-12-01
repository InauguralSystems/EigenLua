#!/usr/bin/env bash
# Sub-oracle for the front end's grammar: parse every corpus/D/*.lua and every
# graded (include / count-unspecified) row of corpus/S.manifest with
# src/compile.eigs --parse-only. A file passes when it parses (exit 0). A file
# that fails must print a located message ("<file>:<line>:" or
# EIGENLUA-UNSUPPORTED ... at <file>:<line>) or it is reported as UNLOCATED.
# The expected population is derived from the manifests, and the files on
# disk must match it exactly. The graded S population is also manifest-based.
# examined == the derived population > 0 is asserted. Prints parsed=<k>/<n>;
# exit 0 iff k == n.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
ES=${EIGENSCRIPT:-$ROOT/.tmp/eigenscript-linux-x86_64}
[[ $("$ES" --version 2>&1) == 0.48.0 ]] || { echo "HARNESS: $ES is not EigenScript 0.48.0"; exit 2; }
files=()
for f in "$ROOT"/corpus/D/*.lua; do files+=("$f"); done
nd=${#files[@]}
want_d=$(awk '$1 ~ /\.lua$/ { n++ } END { print n + 0 }' "$ROOT/corpus/D.manifest")
while read -r status name _; do
  [[ $status == include || $status == count-unspecified ]] || continue
  files+=("$ROOT/corpus/lua-tests/$name")
done <"$ROOT/corpus/S.manifest"
ns=$(( ${#files[@]} - nd ))
want_s=$(awk '$1 == "include" || $1 == "count-unspecified" { n++ } END { print n + 0 }' "$ROOT/corpus/S.manifest")
[[ $nd -eq $want_d && $ns -eq $want_s && $nd -gt 0 && $ns -gt 0 ]] || {
  echo "HARNESS: population D=$nd S=$ns, manifests require D=$want_d S=$want_s"
  exit 2
}
k=0 n=0
for f in "${files[@]}"; do
  n=$((n + 1))
  out=$(cd "$(dirname "$f")" && timeout 60 "$ES" "$ROOT/src/compile.eigs" --parse-only "$(basename "$f")" 2>&1)
  rc=$?
  rel=${f#"$ROOT/"}
  if [[ $rc -eq 0 ]]; then
    k=$((k + 1))
  elif grep -qE "(^lua: [^:]+:[0-9]+: |^EIGENLUA-UNSUPPORTED: .* at [^:]+:[0-9]+$)" <<<"$out"; then
    echo "FAIL $rel rc=$rc ${out%%$'\n'*}"
  else
    echo "UNLOCATED $rel rc=$rc ${out%%$'\n'*}"
  fi
done
[[ $n -eq $((nd + ns)) && $n -gt 0 ]] || { echo "HARNESS: examined $n of $((nd + ns))"; exit 2; }
echo "parsed=$k/$n"
[[ $k -eq $n ]]
