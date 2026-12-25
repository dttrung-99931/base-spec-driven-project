"""Run: python3 -m unittest discover -s scripts/tests"""
import contextlib
import copy
import io
import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPTS = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(SCRIPTS))
import check_specs  # noqa: E402

SPEC = """---
status: approved
version: 0.1.0
---
# Notes
See AC-9 for later.

## 8. Acceptance Criteria (Testable Scenarios)

* **AC-1 (Save):**
  **Given** a form, **When** I save, **Then** it is listed.

* **AC-2 (Empty):**
  **Given** no items, **When** I open, **Then** I see the empty text.
"""
TASK = {"id": "T-01", "depends_on": [], "acceptance_ref": ["AC-1", "AC-2"], "tier": 1,
        "verify": "test/a_test.txt passes", "test_refs": ["test/a_test.txt::saves"],
        "red": "a_test: expected 1 item, got 0", "status": "implemented", "proof": [], "notes": "x"}


class CheckSpecs(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        self.ci = os.environ.pop("CI", None)
        self.addCleanup(lambda: self.ci is not None and os.environ.update(CI=self.ci))
        self.write("specs/features/f/SPEC.md", SPEC)
        self.write("specs/features/f/IMPLEMENTATION.md", "---\nstatus: approved\n---\n")
        self.write("test/a_test.txt", "t")
        self.write("lib/a.txt", "code")
        self.plan_dir = self.root / "specs/plans/001-f"
        self.data = {"schema_version": 2, "spec_path": "specs/features/f/SPEC.md",
                     "implementation_path": "specs/features/f/IMPLEMENTATION.md",
                     "ac_scope": "all", "tasks": [copy.deepcopy(TASK)]}
        self.save()
        subprocess.run(["git", "init", "-q"], cwd=self.root, check=True)

    def write(self, name, text):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")

    def save(self):
        self.write("specs/plans/001-f/tasks_tracking.json", json.dumps(self.data))

    def run_cli(self, *args):
        out = io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(out):
            try:
                code = check_specs.main(["--root", str(self.root), *args]) or 0
            except SystemExit as exc:
                code = 0 if exc.code in (None, 0) else 1
                out.write(str(exc.code))
        return code, out.getvalue()

    def assert_fails(self, text, *args):
        code, out = self.run_cli(*args)
        self.assertEqual(code, 1, out)
        self.assertIn(text, out)

    def grade(self, verdict="pass", *args):
        code, out = self.run_cli("--start-verification", "001-f", *args)
        self.assertEqual(code, 0, out)
        path = self.plan_dir / "verification.json"
        data = json.loads(path.read_text())
        for result in data["results"]:
            if result["verdict"] == "pending":
                result.update(verdict=verdict, observed="saw it",
                              tests=[{"command": "run a_test", "exit_code": 0}])
        path.write_text(json.dumps(data))
        return data

    def set_task(self, **fields):
        self.data["tasks"][0].update(fields)
        self.save()

    def test_implemented_plan_is_ok(self):
        self.assertEqual(self.run_cli(), (0, "check_specs: OK (1 plan(s))\n"))

    def test_only_the_ac_section_defines_acs(self):
        acs, duplicates = check_specs.parse_acs(self.root / "specs/features/f/SPEC.md")
        self.assertEqual((list(acs), duplicates), (["AC-1", "AC-2"], []))

    def test_verified_needs_a_grade(self):
        self.set_task(status="verified")
        self.assert_fails("AC-1 was never graded")

    def test_full_cycle(self):
        self.grade()
        self.set_task(status="verified")
        self.assertEqual(self.run_cli("--plan", "001-f")[0], 0)

    def test_failed_grade_blocks_verified(self):
        self.grade("fail")
        self.set_task(status="verified")
        self.assert_fails("was graded 'fail'")

    def test_pass_needs_a_test_that_ran(self):
        data = self.grade()
        data["results"][0]["tests"] = []
        self.write("specs/plans/001-f/verification.json", json.dumps(data))
        self.set_task(status="verified")
        self.assert_fails("without any test run")
        data["results"][0]["tests"] = [{"command": "run", "exit_code": 1}]
        self.write("specs/plans/001-f/verification.json", json.dumps(data))
        self.assert_fails("did not exit 0")

    def test_code_edit_after_grading_is_caught(self):
        self.grade()
        self.set_task(status="verified")
        self.write("lib/a.txt", "changed")
        self.assert_fails("app source changed", "--plan", "001-f")

    def test_ac_edit_after_grading(self):
        self.grade()
        self.write("specs/features/f/SPEC.md", SPEC.replace("it is listed", "it is hidden"))
        self.set_task(status="verified")
        code, out = self.run_cli()  # the everyday gate only warns, so an adjustment can proceed
        self.assertEqual(code, 0, out)
        self.assertIn("AC-1 changed after it was graded", out)
        self.assert_fails("AC-1 changed", "--plan", "001-f")

    def test_uncovered_ac(self):
        self.set_task(acceptance_ref=["AC-1"])
        self.assert_fails("AC-2 is in the SPEC but no task cites it")
        self.data["ac_scope"] = "listed"
        self.save()
        self.assertEqual(self.run_cli()[0], 0)

    def test_required_fields(self):
        for fields, message in (({"red": ""}, "red is empty"), ({"test_refs": []}, "test_refs is empty"),
                                ({"verify": ""}, "verify is empty"), ({"notes": ""}, "notes is empty"),
                                ({"test_refs": ["nope.txt"]}, "test file not found"),
                                ({"requires_screenshot": True}, "proof is empty"),
                                ({"proof": ["artifacts/x.png"]}, "proof file not found"),
                                ({"acceptance_ref": ["AC-1", "AC-2", "AC-7"]}, "AC-7 is not in the SPEC"),
                                ({"status": "done"}, "invalid status"), ({"tier": True}, "tier must be"),
                                ({"depends_on": ["T-99"]}, "missing task T-99")):
            with self.subTest(message):
                self.data["tasks"] = [dict(copy.deepcopy(TASK), **fields)]
                self.save()
                self.assert_fails(message)

    def test_unapproved_spec(self):
        self.write("specs/features/f/SPEC.md", SPEC.replace("status: approved", "status: draft"))
        self.assert_fails("SPEC.md is not approved")

    def test_dependency_and_wip(self):
        self.data["tasks"] = [dict(TASK, status="todo"), dict(TASK, id="T-02", depends_on=["T-01"])]
        self.save()
        self.assert_fails("depends_on T-01 is todo")
        self.data["tasks"] = [dict(TASK, status="in_progress"), dict(TASK, id="T-02", status="in_progress")]
        self.save()
        self.assert_fails("WIP=1")

    def test_adjustment_and_reopened_dependency_do_not_block_the_gate(self):
        self.grade()
        self.set_task(status="verified")
        self.data["tasks"].append(dict(TASK, id="T-02", depends_on=["T-01"], acceptance_ref=["AC-2"]))
        self.save()
        self.run_cli("--start-verification", "001-f", "--only", "AC-2")
        self.assertEqual(self.run_cli()[0], 0)
        self.assert_fails("graded 'pending'", "--plan", "001-f")
        self.set_task(status="in_progress")
        self.assertEqual(self.run_cli()[0], 0)

    def test_unstarted_plan_may_cite_planned_acs(self):
        self.set_task(status="todo", acceptance_ref=["AC-1", "AC-2", "AC-3"])
        self.assertEqual(self.run_cli()[0], 0)

    def set_flag(self, value):
        self.write("specs/features/f/IMPLEMENTATION.md",
                   "---\nstatus: approved\nverify_implementation: %s   # note\n---\n" % value)

    def test_flag_off_closes_at_implemented(self):
        self.set_flag("false")
        code, out = self.run_cli("--plan", "001-f")
        self.assertEqual(code, 0, out)
        self.assertIn("not independently verified", out)
        self.assert_fails("verify_implementation is false", "--start-verification", "001-f")
        (self.root / "test/a_test.txt").unlink()  # finished plan: history only warns
        self.assertEqual(self.run_cli()[0], 0)

    def test_flag_off_does_not_allow_ungraded_verified(self):
        self.set_flag("false")
        self.set_task(status="verified")
        self.assert_fails("AC-1 was never graded")

    def test_flag_can_be_turned_on_later(self):
        self.set_flag("false")
        self.run_cli("--lock", "001-f")
        self.set_flag("true")
        self.assert_fails("no verification.json", "--plan", "001-f")
        self.grade()
        self.set_task(status="verified")
        self.assertEqual(self.run_cli("--plan", "001-f")[0], 0)

    def test_flag_must_be_boolean_and_turning_it_off_is_reported(self):
        self.set_flag("no")
        self.assert_fails("must be true or false")
        self.set_flag("true")
        self.run_cli("--lock", "001-f")
        self.set_flag("false")
        self.assertIn("turned off after `do` started", self.run_cli()[1])

    def test_round_limit_and_new_cycle(self):
        for expected in (1, 2, 3):
            self.assertEqual(self.grade("fail")["round"], expected)
        self.assert_fails("round limit", "--start-verification", "001-f")
        self.assertEqual(self.grade("pass", "--new-cycle")["round"], 1)

    def test_only_carries_unchanged_passes(self):
        self.grade()
        self.run_cli("--start-verification", "001-f", "--only", "AC-2")
        results = json.loads((self.plan_dir / "verification.json").read_text())["results"]
        self.assertEqual([r["verdict"] for r in results], ["pass", "pending"])

    def test_acs_of_unbuilt_tasks_are_not_graded(self):
        self.data["tasks"] = [dict(TASK, acceptance_ref=["AC-1"]),
                              dict(TASK, id="T-02", acceptance_ref=["AC-2"], status="blocked")]
        self.save()
        self.assertEqual([r["ac"] for r in self.grade()["results"]], ["AC-1"])

    def test_lock_and_delta(self):
        self.run_cli("--lock", "001-f")
        self.assertIn("No AC changed", self.run_cli("--delta", "001-f")[1])
        self.write("specs/features/f/SPEC.md", SPEC.replace("it is listed", "it is hidden")
                   + "\n* **AC-3 (New):** x\n")
        self.run_cli("--lock", "001-f")  # must not replace the snapshot
        out = self.run_cli("--delta", "001-f")[1]
        for text in ("## ADDED", "AC-3", "## MODIFIED", "it is listed", "it is hidden"):
            self.assertIn(text, out)

    def test_later_spec_changes_do_not_break_a_locked_plan(self):
        self.run_cli("--lock", "001-f")
        self.write("specs/features/f/SPEC.md", SPEC.split("* **AC-2")[0] + "* **AC-3 (Later):** x\n")
        code, out = self.run_cli()
        self.assertEqual(code, 0, out)
        self.assertIn("AC-2 is not in the SPEC any more", out)
        self.assertNotIn("AC-3", out)

    def test_old_plans_keep_the_original_rules(self):
        self.data = {"spec_path": "specs/features/f/SPEC.md", "tasks": [
            {"id": "T-01", "acceptance_ref": ["AC-1"], "tier": 1, "status": "verified", "notes": "x"}]}
        self.save()
        self.assertEqual(self.run_cli()[0], 0)

    def test_broken_json(self):
        self.write("specs/plans/001-f/tasks_tracking.json", "{")
        self.assert_fails("invalid JSON")


class VerifyNudge(unittest.TestCase):
    def test_nudges_once_per_batch_of_edits(self):
        with tempfile.TemporaryDirectory() as tmp:
            def call(mode, **event):
                return subprocess.run([sys.executable, str(SCRIPTS / "hooks/verify_nudge.py"), mode],
                                      input=json.dumps(dict(session_id="s", **event)), text=True,
                                      env=dict(os.environ, CLAUDE_PROJECT_DIR=tmp),
                                      capture_output=True).returncode
            call("mark", tool_input={"file_path": tmp + "/specs/x.md"})
            self.assertEqual(call("stop"), 0)
            call("mark", tool_input={"file_path": tmp + "/lib/x.dart"})
            self.assertEqual(call("stop", stop_hook_active=True), 0)
            self.assertEqual(call("stop"), 2)
            self.assertEqual(call("stop"), 0)


if __name__ == "__main__":
    unittest.main()
