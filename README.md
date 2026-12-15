# EigenLua

Lua 5.4 compiled onto [EigenScript](https://github.com/InauguralSystems/EigenScript). This is rung 1 of the
guest-language ladder: a front end turns Lua source into EigenScript, which runs on the real VM, so a Lua program
inherits EigenScript's observer, trace tape and sandbox.

It is graded against reference Lua 5.4.9 and the official Lua test suite. The bar and the gap ledger are in
[GAPS.md](GAPS.md).

The [devcontainer](.devcontainer/Dockerfile) pins the EigenScript runtime. `bin/eigenlua prog.lua` compiles with `src/compile.eigs` (written in EigenScript)
and runs the result on the EigenScript VM: `$EIGENSCRIPT`, else `eigenscript` on `PATH`. It requires counted byte strings, offset search, `eprint`, `ewrite`, `identity_key`, `weak_ref` and `weak_get`.
The grade against Lua 5.4.9 is 234/239 Tier D and 6/23 Tier S. See [LEDGER.md](LEDGER.md).

The runtime library has these parts:
- `src/runtime.eigs`;
- Lua patterns (`rt_pattern`);
- `string.format` (`rt_format`);
- math with a bit-exact xoshiro256** (`rt_math`);
- `utf8` (`rt_utf8`);
- coroutines on cooperative tasks (`rt_coroutine`);
- io handles (`rt_io`);
- `string.pack` (`rt_pack`).

`goto`, `<close>`, `load`/`require`, `_ENV` and the in-scope `debug` functions are compiled.

Measured 2026-10-28 (round 15) on EigenScript v0.47.0 at commit
`3d8a14b49e88a59a37e1d3501891afe2d430ffcb` with `tools/grade.sh --candidate bin/eigenlua --tier D`:
`SUMMARY S=0/0 D=145/157 fail=0 diverge=12 hang=0 crash=0 unsupported=0 examined=157 assert=n/a`.
The Tier S run with `tools/grade.sh --candidate bin/eigenlua --tier S` produced:
`SUMMARY S=2/23 D=0/0 fail=17 diverge=0 hang=1 crash=0 unsupported=3 examined=23 assert=trusted`.
Every non-passing row is classified in [LEDGER.md](LEDGER.md) by its first failure:
- 27 are EigenScript gaps, each with a reproducer in `gaps/` (cstack.lua is now a HANG on v0.45.0: it runs past its
  time budget before its unchanged first failure);
- 6 stop first in regions GAPS.md declares out of scope;
- no graded row's first failure is a front-end bug (a claim about graded rows only; probe-found bugs are listed
  by issue in LEDGER.md). Round 5 fixed EigenLua#8, #11-#20, each with a Tier D program, added table-library and
  builtin-value coverage (#2, #3), cut the upvalue query to 1.4% of a call (#9), and attributed `load`'s speed
  (#7, constructs.lua) and pipe reads (#10) to EigenScript gaps with reproducers.
- Round 6 fixed EigenLua#21, #22, #24-#29 (reader read counts, hex-float subnormals, the xpcall handler before
  `__close`, one address space, library argument errors, the generic for's close line, loaded chunks' sites)
  and a probe-found index-error naming bug; `dofile`'s errno text is `gaps/no-errno.eigs`. The grader now refuses a
  duplicate D.manifest line and checks `corpus/builtins.inventory` against the reference's builtins (#21).
- Round 7 fixed EigenLua#35's bad-method-self reason and attempted the remaining coroutine fixes. Round 8 corrected
  their protected-call, wrap, nested C-depth, and close-frame edge cases with nine additional Tier D programs.
- Round 9 made the close-frame cutoff coroutine-local, preserving debug frames in coroutines resumed by a closing
  method and during nested coroutine closes, with two additional Tier D programs.
- Lua-specific limits the runtime follows: LUAI_MAXCCALLS (C-stack levels, "C stack overflow" at 200), and an
  uncaught error prints lua.c's traceback on stderr.

`tests/parse_all.sh` parses every graded file.

## Compare the runtime grades

From a full clone, run `python3 tools/compare_grades.py` on Linux with Git,
Python 3 and the build tools in the devcontainer. It builds reference Lua 5.4.9
and two EigenScript checkouts, then grades the same Tier S and Tier D rows on
the v0.48.0 release and the current devcontainer pin. Build messages go to
stderr. Redirect stdout to save the two summaries and the row-by-row comparison.

The current frontend requires IEEE division by zero, byte strings and `ewrite`.
[The ledger](LEDGER.md#release-comparison) records the runtime and frontend pairs and the
`math.huge` row. A lost PASS or MATCH, a failing number row or a mismatch
against the current ledger exits 1. Incomplete or untrusted grades exit 2.
To grade a new runtime release against the same baseline, pass
`--runtime-ref` followed by its tag.
