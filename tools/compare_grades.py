#!/usr/bin/env python3
"""Grade one corpus against Lua 5.4.9 on EigenScript v0.48.0 and the CI pin."""

import argparse
from collections import Counter
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
RUNTIME = "https://github.com/InauguralSystems/EigenScript.git"
RELEASE = "v0.48.0"
# Last frontend pinned to v0.48.0. The new emitter uses IEEE division by
# zero, which raises on that VM even while compiling an ordinary literal.
OLD_FRONTEND = "2c75350df1d3b9a7e8e4a531c2b29358d6de3c17"
HUGE = "format_nonfinite_zero.lua"
NUMBER_ROWS = ("int_maxinteger.lua", "int_past53.lua", "int_wrap.lua", "rng_xoshiro.lua", HUGE)
GOOD = {"S": "PASS", "D": "MATCH"}


def git(*args, cwd=ROOT):
    return subprocess.check_output(["git", *args], cwd=cwd, text=True).strip()


def runtime_pin():
    dockerfile = (ROOT / ".devcontainer/Dockerfile").read_text()
    pins = re.findall(r"^ARG EIGS_REF=([a-zA-Z0-9._/-]+)$", dockerfile, re.M)
    if len(pins) != 1:
        raise ValueError("expected exactly one literal ARG EIGS_REF in .devcontainer/Dockerfile")
    return pins[0]


def population():
    rows = []
    for line in (ROOT / "corpus/S.manifest").read_text().splitlines():
        fields = line.split()
        if fields and fields[0] in ("include", "count-unspecified"):
            rows.append(("S", fields[1]))
    for line in (ROOT / "corpus/D.manifest").read_text().splitlines():
        fields = line.split()
        if fields and fields[0].endswith(".lua"):
            rows.append(("D", fields[0]))
    if len(rows) != len(set(rows)) or {tier for tier, _ in rows} != set(GOOD):
        raise ValueError("empty tier or duplicate row in the manifests")
    if not all(("D", name) in rows for name in NUMBER_ROWS):
        raise ValueError("missing a required Tier D number row")
    return set(rows)


def read_grade(output, expected):
    """Accept only complete grades, including the reference assert probe."""
    rows = {}
    summaries = []
    for line in output.split("\n"):
        if line.startswith("SUMMARY "):
            summaries.append(line)
        if line.startswith("ROW "):
            _, tier, name, verdict, *_ = line.split()
            key = tier, name
            if key not in expected or key in rows:
                raise ValueError(f"unexpected or duplicate row: {tier} {name}")
            valid = {"HANG", "CRASH", "UNSUPPORTED", GOOD[tier]}
            valid.update({"FAIL", "UNSTABLE"} if tier == "S" else {"DIVERGE"})
            if verdict not in valid:
                raise ValueError(f"unknown verdict: {line}")
            rows[key] = verdict
    if rows.keys() != expected:
        raise ValueError(f"missing rows: {sorted(expected - rows.keys())}")
    counts = Counter(rows.values())
    sizes = Counter(tier for tier, _ in rows)
    summary = (f"SUMMARY S={counts['PASS']}/{sizes['S']} D={counts['MATCH']}/{sizes['D']} "
               f"fail={counts['FAIL']} diverge={counts['DIVERGE']} hang={counts['HANG']} "
               f"crash={counts['CRASH']} unsupported={counts['UNSUPPORTED']} "
               f"examined={len(rows)} assert=trusted")
    if summaries != [summary]:
        raise ValueError(f"expected one trusted summary matching the rows: {summary}, got {summaries}")
    return rows, summary


def grade(directory, ref, frontend, ledger=False):
    print(f"Building EigenScript {ref}", file=sys.stderr, flush=True)
    git("init", "-q", directory)
    git("fetch", "-q", "--depth", "1", RUNTIME, ref, cwd=directory)
    git("checkout", "-q", "--detach", "FETCH_HEAD", cwd=directory)
    subprocess.run(["make", "-C", directory, "-j2", "CC=gcc"], check=True, stdout=sys.stderr)
    command = [ROOT / "tools/grade.sh", "--candidate", frontend / "bin/eigenlua", "--tier", "all"]
    if ledger:
        command.append("--ledger")
    env = dict(os.environ, EIGENSCRIPT=str(directory / "src/eigenscript"))
    print(f"Grading {ref}", file=sys.stderr, flush=True)
    run = subprocess.run(command, cwd=ROOT, env=env, stdout=subprocess.PIPE)
    if run.returncode not in (0, 1):
        raise ValueError(f"{ref}: grader failed with status {run.returncode}")
    output = run.stdout.decode("utf-8", "replace")
    rows, summary = read_grade(output, population())
    if not ledger and run.returncode != int(any(v != GOOD[t] for (t, _), v in rows.items())):
        raise ValueError(f"{ref}: grader status disagrees with its verdicts")
    print(f"{ref} EigenScript={git('rev-parse', 'HEAD', cwd=directory)}")
    print(f"{ref} {summary}")
    if ledger:
        results = [s for s in output.splitlines() if s.startswith("LEDGER expected=")]
        if len(results) != 1:
            raise ValueError(f"{ref}: missing or duplicate ledger result")
        print(f"{ref} {results[0]}")
    return rows, run.returncode


def compare(before, after, pin):
    if before.keys() != after.keys():
        raise ValueError("the two grades have different populations")
    print(f"tier\trow\t{RELEASE}\t{pin}\tchange")
    regressions = improvements = 0
    for key in sorted(before):
        tier, name = key
        a, b = before[key], after[key]
        if a == b:
            change = "same"
        elif a == GOOD[tier]:
            change = "REGRESSION"
            regressions += 1
        elif b == GOOD[tier]:
            change = "improved"
            improvements += 1
        else:
            change = "changed"
        print(tier, name, a, b, change, sep="\t")
    print(f"math.huge D {HUGE} {RELEASE}={before['D', HUGE]} {pin}={after['D', HUGE]}")
    print(f"rows={len(before)} regressions={regressions} improved={improvements}")
    return regressions == 0 and all(after["D", name] == "MATCH" for name in NUMBER_ROWS)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--runtime-ref", help="grade a future runtime tag instead of the CI pin")
    pin = parser.parse_args().runtime_ref or runtime_pin()
    if git("status", "--porcelain", "--", "bin", "src", "corpus"):
        raise ValueError("commit changes to the frontend or corpus first so the report identifies them")
    # Both grades use this checkout's manifests, grader and reference. Only
    # bin/ and src/ come from the old frontend, never the smaller old corpus.
    subprocess.run([ROOT / "tools/build_ref.sh"], check=True, stdout=sys.stderr)
    with tempfile.TemporaryDirectory(prefix="eigenlua-compare-") as tmp:
        work = Path(tmp)
        old = work / "old"
        old.mkdir()
        archive = subprocess.check_output(["git", "archive", OLD_FRONTEND, "bin", "src"], cwd=ROOT)
        subprocess.run(["tar", "-x", "-C", old], input=archive, check=True)
        print(f"Lua=5.4.9 corpus={git('rev-parse', 'HEAD:corpus')}")
        print(f"{RELEASE} EigenLua={OLD_FRONTEND}")
        print(f"{pin} EigenLua={git('log', '-1', '--format=%H', '--', 'bin', 'src')}")
        before, _ = grade(work / "release", RELEASE, old)
        after, ledger_rc = grade(work / "pin", pin, ROOT, ledger=True)
        ok = compare(before, after, pin)
        return 0 if ok and ledger_rc == 0 else 1


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (ValueError, OSError, subprocess.CalledProcessError) as error:
        print(f"comparison failed: {error}", file=sys.stderr)
        sys.exit(2)
