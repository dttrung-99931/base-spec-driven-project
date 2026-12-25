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
DELTA = """---
target: specs/features/f/SPEC.md
base_version: 0.1.0
bump: minor
merged: false
---
## ADDED
- **AC-3 (New):** x

## MODIFIED
- **AC-2 (Empty):**
  **Given** no items, **When** I open, **Then** I see the empty text and a hint.
  > Before: only the empty text.

## REMOVED
- **AC-1** - not needed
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
        self.data = {"schema_version": 2, "type": "feature", "spec_path": "specs/features/f/SPEC.md",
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
        acs, duplicates = check_specs.parse_acs(SPEC)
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
        self.assertEqual(self.run_cli(), (0, "check_specs: OK (1 plan(s))\n"))  # history stays quiet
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
        self.run_cli("--start", "001-f")
        self.set_flag("true")
        self.assert_fails("no verification.json", "--plan", "001-f")
        self.grade()
        self.set_task(status="verified")
        self.assertEqual(self.run_cli("--plan", "001-f")[0], 0)

    def test_flag_must_be_boolean_and_turning_it_off_is_reported(self):
        self.set_flag("no")
        self.assert_fails("must be true or false")
        self.set_flag("true")
        self.run_cli("--start", "001-f")
        self.set_flag("false")
        self.assertIn("turned off after building started", self.run_cli()[1])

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
        self.run_cli("--start", "001-f")
        self.assertIn("No AC changed", self.run_cli("--delta", "001-f")[1])
        self.write("specs/features/f/SPEC.md", SPEC.replace("it is listed", "it is hidden")
                   + "\n* **AC-3 (New):** x\n")
        self.run_cli("--start", "001-f")  # must not replace the snapshot
        out = self.run_cli("--delta", "001-f")[1]
        for text in ("## ADDED", "AC-3", "## MODIFIED", "it is listed", "it is hidden"):
            self.assertIn(text, out)

    def test_later_spec_changes_do_not_break_a_locked_plan(self):
        self.run_cli("--start", "001-f")
        self.write("specs/features/f/SPEC.md", SPEC.split("* **AC-2")[0] + "* **AC-3 (Later):** x\n")
        code, out = self.run_cli()
        self.assertEqual(code, 0, out)
        self.assertIn("AC-2 is not in the SPEC any more", out)
        self.assertNotIn("no task cites", out)

    def test_old_plans_keep_the_original_rules(self):
        self.data = {"spec_path": "specs/features/f/SPEC.md", "tasks": [
            {"id": "T-01", "acceptance_ref": ["AC-1"], "tier": 1, "status": "verified", "notes": "x"}]}
        self.save()
        self.assertEqual(self.run_cli()[0], 0)

    def change_plan(self, delta=None):
        """A /plan-change plan that adds AC-3, modifies AC-2 and removes AC-1."""
        self.write("specs/plans/001-f/IMPLEMENTATION.md", "---\nstatus: approved\n---\n")
        self.write("specs/plans/001-f/REQUEST.md", "raw ask")
        self.write("specs/plans/001-f/SPEC-DELTA.md", delta or DELTA)
        self.data.update(type="change", ac_scope="listed",
                         implementation_path="specs/plans/001-f/IMPLEMENTATION.md",
                         tasks=[dict(copy.deepcopy(TASK), acceptance_ref=["AC-2", "AC-3"], status="todo")])
        self.save()

    def spec(self):
        return (self.root / "specs/features/f/SPEC.md").read_text()

    def finish_change(self):
        self.assertEqual(self.run_cli("--start", "001-f")[0], 0)
        self.set_task(status="implemented")
        self.grade()
        self.set_task(status="verified")

    def test_change_merges_only_at_the_end(self):
        self.change_plan()
        self.assertEqual(self.run_cli()[0], 0)  # ACs of the delta may be cited before the start
        self.finish_change()
        self.assertEqual(self.spec(), SPEC)
        self.assertIn("run --merge", self.run_cli()[1])
        graded = json.loads((self.plan_dir / "verification.json").read_text())
        self.assertEqual((graded["spec_path"], graded["spec_version"]),
                         ("specs/plans/001-f/SPEC-NEXT.md", "0.2.0"))
        code, out = self.run_cli("--merge", "001-f")
        self.assertEqual(code, 0, out)
        acs, _ = check_specs.parse_acs(self.spec())
        self.assertEqual(list(acs), ["AC-2", "AC-3"])
        self.assertIn("a hint", acs["AC-2"])
        for text in ("Before", "Generated from"):
            self.assertNotIn(text, self.spec())
        self.assertIn("version: 0.2.0", self.spec())
        self.assertFalse((self.plan_dir / "SPEC-NEXT.md").exists())
        self.assertIn("merged: 0.2.0", (self.plan_dir / "SPEC-DELTA.md").read_text())
        self.assertEqual(self.run_cli("--plan", "001-f")[0], 0)
        self.assertIn("nothing to merge", self.run_cli("--merge", "001-f")[1])

    def test_unfinished_change_is_not_merged(self):
        self.change_plan()
        self.run_cli("--start", "001-f")
        self.set_task(status="blocked")
        self.assert_fails("not merged", "--merge", "001-f")
        self.assertEqual(self.spec(), SPEC)

    def test_start_needs_approval_and_a_current_delta(self):
        self.change_plan()
        self.write("specs/plans/001-f/IMPLEMENTATION.md", "---\nstatus: draft\n---\n")
        self.assert_fails("not approved", "--start", "001-f")
        self.write("specs/plans/001-f/IMPLEMENTATION.md", "---\nstatus: approved\n---\n")
        self.write("specs/features/f/SPEC.md", SPEC.replace("0.1.0", "0.1.1"))
        self.assert_fails("the SPEC is now 0.1.1", "--start", "001-f")

    def test_building_without_start(self):
        self.change_plan()
        self.set_task(status="in_progress")
        self.assert_fails("run --start first")

    def test_next_may_not_change_other_acs(self):
        self.change_plan(DELTA.replace("## REMOVED\n- **AC-1** - not needed\n", ""))
        self.run_cli("--start", "001-f")
        path = self.plan_dir / "SPEC-NEXT.md"
        path.write_text(path.read_text().replace("# Notes", "# Notes\nEdited flow"))
        self.assertEqual(self.run_cli()[0], 0)
        path.write_text(path.read_text().replace("it is listed", "it is hidden"))
        self.assert_fails("SPEC-NEXT.md changes AC-1, which SPEC-DELTA.md does not allow")

    def test_delta_edit_after_start_needs_rebuild(self):
        self.change_plan()
        self.run_cli("--start", "001-f")
        self.write("specs/plans/001-f/SPEC-DELTA.md", DELTA.replace("a hint", "a button"))
        self.assert_fails("changed after building started")
        self.assert_fails("--rebuild", "--start", "001-f")
        self.assertEqual(self.run_cli("--start", "001-f", "--rebuild")[0], 0)
        self.assertIn("a button", (self.plan_dir / "SPEC-NEXT.md").read_text())

    def test_bad_deltas(self):
        for old, new, message in (("**AC-3", "**AC-2", "listed twice"), ("**AC-3", "**AC-1", "listed twice"),
                                  ("**AC-2 (", "**AC-8 (", "MODIFIED AC-8 is not in the SPEC"),
                                  ("bump: minor", "bump: big", "bump must be"),
                                  ("features/f/", "features/g/", "target is not")):
            with self.subTest(message):
                self.change_plan(DELTA.replace(old, new))
                self.assert_fails(message)
        self.change_plan()
        self.set_task(acceptance_ref=["AC-2"])
        self.assert_fails("AC-3 is in the SPEC but no task cites it")

    def test_merge_combines_or_reports_edits_made_meanwhile(self):
        delta = DELTA.replace("## REMOVED\n- **AC-1** - not needed\n", "")
        self.change_plan(delta)
        self.finish_change()
        edited = SPEC.replace("0.1.0", "0.1.1").replace("See AC-9", "Look at AC-9")
        self.write("specs/features/f/SPEC.md", edited.replace("the empty text", "nothing"))
        self.assert_fails("(AC-2)", "--merge", "001-f")
        self.assertIn("nothing", self.spec())
        self.write("specs/features/f/SPEC.md", edited)
        code, out = self.run_cli("--merge", "001-f")
        self.assertEqual(code, 0, out)
        for text in ("Look at AC-9", "a hint", "version: 0.2.0"):
            self.assertIn(text, self.spec())

    def test_adjustment_is_a_second_batch(self):
        self.change_plan()
        self.finish_change()
        self.run_cli("--merge", "001-f")
        self.write("specs/plans/001-f/SPEC-DELTA-2.md",
                   "---\ntarget: specs/features/f/SPEC.md\nbase_version: 0.2.0\nbump: patch\nmerged: false\n---\n"
                   "## MODIFIED\n- **AC-3 (New):** y\n")
        self.data["tasks"].append(dict(copy.deepcopy(TASK), id="T-02", acceptance_ref=["AC-3"], status="todo"))
        self.save()
        self.assertEqual(self.run_cli("--start", "001-f")[0], 0)
        self.data["tasks"][1]["status"] = "implemented"
        self.save()
        self.assertEqual(self.run_cli()[0], 0)
        self.grade("pass", "--only", "AC-3")
        self.data["tasks"][1]["status"] = "verified"
        self.save()
        code, out = self.run_cli("--merge", "001-f")
        self.assertEqual(code, 0, out)
        self.assertIn("version: 0.2.1", self.spec())
        self.assertIn("AC-3 (New):** y", self.spec())

    def test_change_without_a_feature(self):
        self.write("specs/plans/001-f/REQUEST.md", "- AC-1 is only a word here")
        self.write("specs/plans/001-f/IMPLEMENTATION.md", "---\nstatus: approved\n---\n")
        self.data.update(type="change", ac_scope="listed", spec_path="specs/plans/001-f/REQUEST.md",
                         implementation_path="specs/plans/001-f/IMPLEMENTATION.md",
                         tasks=[dict(copy.deepcopy(TASK), acceptance_ref=[], status="verified")])
        self.save()
        self.assertEqual(self.run_cli("--start", "001-f")[0], 0)
        self.assertEqual(self.run_cli("--plan", "001-f")[0], 0)

    def test_closed_work_in_old_plans_never_fails(self):
        done = {"id": "T-01", "acceptance_ref": ["AC-9"], "tier": 1, "status": "verified", "notes": "",
                "requires_screenshot": True}
        self.data = {"spec_path": "specs/features/f/SPEC.md", "tasks": [done]}
        self.save()
        self.assertEqual(self.run_cli(), (0, "check_specs: OK (1 plan(s))\n"))
        self.data["tasks"].append({"id": "T-02", "acceptance_ref": ["AC-1"], "tier": 1, "status": "implemented"})
        self.save()
        self.assert_fails("T-02: implemented but notes is empty")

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
