#!/usr/bin/env python3
"""Controls for the release comparison. No download or build needed."""

from contextlib import redirect_stderr, redirect_stdout
import io
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import compare_grades as grades  # noqa: E402


class ComparisonTest(unittest.TestCase):
    expected = {("S", "same.lua"), ("D", "same.lua")}
    control = ("ROW S same.lua PASS count=10 progress=1\n"
               "ROW D same.lua DIVERGE line 9 ref=91 0 cand=91\n"
               "SUMMARY S=1/1 D=0/1 fail=0 diverge=1 hang=0 crash=0 unsupported=0 "
               "examined=2 assert=trusted\n")

    def test_rows_are_keyed_by_tier_and_name(self):
        rows, _ = grades.read_grade(self.control, self.expected)
        self.assertEqual(rows, {("S", "same.lua"): "PASS", ("D", "same.lua"): "DIVERGE"})

    def test_incomplete_or_untrusted_output_is_not_a_comparison(self):
        a, b, summary = self.control.splitlines(keepends=True)
        for bad in (a + summary, a + b + a + summary, a + b, self.control + summary,
                    self.control.replace("trusted", "untrusted"), self.control.replace("D=0", "D=1"),
                    self.control.replace("diverge=1", "diverge=0"), self.control.replace("examined=2", "examined=3"),
                    self.control.replace("ROW D same", "ROW D other"), self.control.replace("PASS", "MATCH")):
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                grades.read_grade(bad, self.expected)

    def test_pinned_ledger_failure_stays_red(self):
        ledger = "LEDGER expected=1 observed=1 unexpected=0 missing=0 mismatched=1 improved=0"
        with patch.object(grades, "population", return_value=self.expected), \
                patch.object(grades, "git", return_value="test-sha"), \
                patch.object(grades.subprocess, "run") as run, \
                redirect_stdout(io.StringIO()), redirect_stderr(io.StringIO()):
            run.return_value.stdout = (self.control + ledger + "\n").encode()
            run.return_value.returncode = 1
            _, status = grades.grade(Path("runtime"), "test-pin", Path("frontend"), ledger=True)
            self.assertIn("--ledger", run.call_args.args[0])
            self.assertEqual(status, 1)
            run.return_value.returncode = 2
            with self.assertRaises(ValueError):
                grades.grade(Path("runtime"), "test-pin", Path("frontend"), ledger=True)

    def compare(self, before, after):
        output = io.StringIO()
        with redirect_stdout(output):
            ok = grades.compare(before, after, "test-pin")
        return ok, output.getvalue()

    def test_lost_matches_cannot_be_offset_by_other_improvements(self):
        before = {("D", row): "MATCH" for row in grades.NUMBER_ROWS}
        before.update({("S", "aaa.lua"): "PASS", ("D", "bbb.lua"): "MATCH",
                       ("D", "ccc.lua"): "DIVERGE", ("S", "ddd.lua"): "FAIL"})
        after = dict(before)
        after.update({("S", "aaa.lua"): "HANG", ("D", "bbb.lua"): "DIVERGE",
                      ("D", "ccc.lua"): "MATCH", ("S", "ddd.lua"): "PASS"})
        ok, text = self.compare(before, after)
        self.assertFalse(ok)
        self.assertIn("S\taaa.lua\tPASS\tHANG\tREGRESSION", text)
        self.assertIn("D\tbbb.lua\tMATCH\tDIVERGE\tREGRESSION", text)
        self.assertIn("regressions=2 improved=2", text)
        del after["D", "ccc.lua"]
        with self.assertRaises(ValueError):
            self.compare(before, after)

    def test_number_rows_must_match_even_if_they_failed_before(self):
        before = {("D", row): "DIVERGE" for row in grades.NUMBER_ROWS}
        after = {key: "MATCH" for key in before}
        ok, text = self.compare(before, after)
        self.assertTrue(ok)
        self.assertIn("math.huge D format_nonfinite_zero.lua v0.48.0=DIVERGE test-pin=MATCH", text)
        for key in before:
            with self.subTest(row=key):
                broken = dict(after)
                broken[key] = "DIVERGE"
                self.assertFalse(self.compare(before, broken)[0])


if __name__ == "__main__":
    unittest.main()
