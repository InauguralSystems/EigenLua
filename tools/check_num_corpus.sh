#!/usr/bin/env bash
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp "${TMPDIR:-/tmp}/eigenlua-arith.XXXXXX") || exit 2
trap 'rm -f "$tmp" "$tmp.with-header"' EXIT HUP INT TERM
python3 "$ROOT/tools/arith.py" >"$tmp" || exit 1
cmp "$tmp" "$ROOT/corpus/D/number_arith.lua" || { echo 'number arithmetic corpus is stale' >&2; exit 1; }
echo 'PASS number arithmetic corpus is reproducible'
python3 "$ROOT/tools/review2/gen.py" kinds >"$tmp" || exit 1
{ printf '%s\n' '-- surface: independently generated number-result kinds'; cat "$tmp"; } >"$tmp.with-header"
cmp "$tmp.with-header" "$ROOT/corpus/D/review2_kinds.lua" || { echo 'review kinds corpus is stale' >&2; exit 1; }
echo 'PASS review kinds corpus is reproducible'
# The number-layer sweep (tools/numsweep.py): every sweep_*.lua on disk is one
# the tool writes today, byte for byte, and every file it writes is on disk.
# Not checked here: D.manifest membership (tools/grade.sh checks the files on
# disk against the manifest both ways) and the sweep's coverage of the number
# entry points (tools/numsweep.py refuses an inventory entry with no row).
sweep=$(mktemp -d "${TMPDIR:-/tmp}/eigenlua-sweep.XXXXXX") || exit 2
trap 'rm -f "$tmp" "$tmp.with-header"; rm -rf "$sweep"' EXIT HUP INT TERM
python3 "$ROOT/tools/numsweep.py" "$sweep" || exit 1
want=$(cd "$sweep" && ls sweep_*.lua | sort)
have=$(cd "$ROOT/corpus/D" && ls sweep_*.lua | sort)
n=$(printf '%s\n' "$want" | grep -c .)
[[ $n -gt 0 && $want == "$have" ]] || { echo "number sweep file set differs from tools/numsweep.py (want $n files)" >&2; exit 1; }
for f in $want; do
  cmp "$sweep/$f" "$ROOT/corpus/D/$f" || { echo "number sweep $f is stale" >&2; exit 1; }
done
echo "PASS number sweep is reproducible ($n files)"

# The seeded nested-fold sweep is checked in both directions too: no generated
# row may be absent and no fold_*.lua may survive after the generator drops it.
fold=$(mktemp -d "${TMPDIR:-/tmp}/eigenlua-fold.XXXXXX") || exit 2
trap 'rm -f "$tmp" "$tmp.with-header"; rm -rf "$sweep" "$fold"' EXIT HUP INT TERM
python3 "$ROOT/tools/foldsweep.py" --audit || exit 1
python3 "$ROOT/tools/foldsweep.py" "$fold" || exit 1
want=$(cd "$fold" && printf '%s\n' fold_*.lua | sort)
have=$(cd "$ROOT/corpus/D" && printf '%s\n' fold_*.lua | sort)
n=$(printf '%s\n' "$want" | grep -c .)
[[ $n -gt 0 && $want == "$have" ]] || { echo "fold sweep file set differs from tools/foldsweep.py (want $n files)" >&2; exit 1; }
for f in $want; do
  cmp "$fold/$f" "$ROOT/corpus/D/$f" || { echo "fold sweep $f is stale" >&2; exit 1; }
done
echo "PASS fold sweep is reproducible ($n files)"
