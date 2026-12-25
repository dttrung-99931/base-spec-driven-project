"""Run: python3 -m unittest discover -s skills/base-spec/tests"""
import contextlib
import io
import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
import base_spec  # noqa: E402

PACK = ".agents/skills/tech-spec-packs/demo/"
BODY = "".join("line %d\n" % n for n in range(1, 13))
BASE = {
    "AGENTS.md": BODY, "CLAUDE.md": "@AGENTS.md\n", "README.md": "about the base\n", "docs/WORKFLOW.md": BODY,
    "ARCHITECTURE.md": "not configured\n", ".agents/rules/harness-core.md": BODY,
    ".agents/skills/build/SKILL.md": "build\n" + BODY, ".agents/skills/fix/SKILL.md": "fix\n" + BODY,
    "scripts/verify.sh": "stub\n", "scripts/check_specs.py": "check\n",
    "specs/contracts/done.md": "stub\n", "specs/contracts/domain-invariants.md": "stub\n",
    "specs/plans/_template/SPEC.md": "template\n", "specs/todo-plan.md": "inbox\n",
    "skills/base-spec/SKILL.md": "me\n",
    PACK + "MANIFEST.md": "demo\n", PACK + "SKILL.md": "| `lint` | x |\n", PACK + "ARCHITECTURE.md": "demo arch\n",
    PACK + "contracts/done.md": BODY, PACK + "scripts/verify.sh": "real verify\n",
    PACK + "common-experience.md": "- one\n", PACK + "skills/lint/SKILL.md": "lint\n",
    PACK + "base-project/lib/main.txt": "app\n", PACK + "base-project/.gitignore": "build/\n",
    PACK.replace("demo", "other") + "MANIFEST.md": "other\n", PACK.replace("demo", "other") + "SKILL.md": "o\n",
}


class BaseSpec(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.tmp = Path(tmp.name).resolve()
        for key, value in {"BASE_SPEC_HOME": str(self.tmp / "home"), "GIT_CONFIG_GLOBAL": os.devnull,
                           "GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@t", "GIT_COMMITTER_NAME": "t",
                           "GIT_COMMITTER_EMAIL": "t@t"}.items():
            self.addCleanup(self.restore, key, os.environ.get(key))
            os.environ[key] = value
        self.remote, self.root = self.tmp / "remote", self.tmp / "app"
        self.root.mkdir()
        self.remote.mkdir()
        self.git("init", "-q", "-b", "main", cwd=self.remote)
        for name, text in BASE.items():
            self.write(self.remote, name, text)
        (self.remote / ".claude").mkdir()
        (self.remote / ".claude/skills").symlink_to("../.agents/skills")
        self.first = self.commit(self.remote, "first")

    @staticmethod
    def restore(key, value):
        os.environ.pop(key, None)
        if value is not None:
            os.environ[key] = value

    def git(self, *args, cwd=None):
        return subprocess.run(["git", *args], cwd=cwd or self.root, check=True, capture_output=True,
                              text=True).stdout.strip()

    def commit(self, root, message="change"):
        self.git("add", "-A", cwd=root)
        self.git("commit", "-qm", message, cwd=root)
        return self.git("rev-parse", "HEAD", cwd=root)

    @staticmethod
    def write(root, name, text):
        (root / name).parent.mkdir(parents=True, exist_ok=True)
        (root / name).write_text(text)

    def read(self, name):
        return (self.root / name).read_text()

    def run_cli(self, *args, expect=0):
        out = io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(out):
            try:
                code = base_spec.main(["--project", str(self.root), *args]) or 0
            except SystemExit as exc:
                code = exc.code or 0
        self.assertEqual(code, expect, out.getvalue())
        return out.getvalue()

    def init(self, *args, expect=0):
        out = self.run_cli("init", "--base", str(self.remote), *args, expect=expect)
        self.commit(self.root, "init")
        return out

    def change_base(self, name, old, new):
        self.write(self.remote, name, (self.remote / name).read_text().replace(old, new))

    # init
    def test_init_empty_folder(self):
        self.init("demo")
        self.assertEqual(self.read("lib/main.txt"), "app\n")
        self.assertEqual(self.read("scripts/verify.sh"), "real verify\n")
        self.assertEqual(self.read("ARCHITECTURE.md"), "demo arch\n")
        self.assertEqual(self.read("specs/features/common-experience.md"), "- one\n")
        self.assertEqual(self.read("specs/contracts/domain-invariants.md"), "stub\n")
        self.assertTrue((self.root / ".claude/skills").is_symlink())
        self.assertTrue((self.root / PACK / "skills/lint/SKILL.md").is_file())
        for name in (PACK + "base-project", PACK + "contracts", PACK.replace("demo", "other"), "skills", "README.md"):
            self.assertFalse((self.root / name).exists(), name)
        self.assertIn("build/", self.read(".gitignore"))
        self.assertIn(".base-spec/", self.read(".gitignore"))
        out = self.run_cli("status")
        self.assertIn("Up to date", out)
        self.assertNotIn("Changed", out)
        self.assertNotIn("New ", out)

    def test_init_existing_code_overwrites_nothing(self):
        self.write(self.root, "src/app.txt", "mine\n")
        self.write(self.root, "AGENTS.md", "my rules\n")
        out = self.init("demo", expect=2)
        self.assertIn("AGENTS.md", out)
        self.assertEqual(self.read("AGENTS.md"), "my rules\n")
        self.assertEqual(self.read(".base-spec/incoming/AGENTS.md"), BODY)
        self.assertEqual(self.read("ARCHITECTURE.md"), "not configured\n")
        self.assertFalse((self.root / "lib").exists())
        self.assertNotIn(".base-spec/", self.git("ls-files"))

    def test_init_twice_and_pack_later(self):
        self.init()
        self.assertEqual(self.read("scripts/verify.sh"), "stub\n")
        self.run_cli("init", expect=1)
        self.write(self.root, "specs/todo-plan.md", "my plan\n")
        self.init("demo")
        self.assertEqual(self.read("scripts/verify.sh"), "real verify\n")
        self.assertEqual(self.read("specs/todo-plan.md"), "my plan\n")

    def test_init_unknown_pack(self):
        self.assertIn("Available: demo, other", self.run_cli("init", "nope", "--base", str(self.remote), expect=1))

    # pull
    def test_pull_merges_and_keeps_local_edits(self):
        self.init("demo")
        self.write(self.root, "specs/contracts/done.md", BODY.replace("line 2\n", "line 2 mine\n"))
        self.write(self.root, "specs/features/common-experience.md", "- one\n- mine\n")
        self.write(self.root, "ARCHITECTURE.md", "my arch\n")
        self.commit(self.root)
        self.change_base(PACK + "contracts/done.md", "line 11\n", "line 11 base\n")
        self.change_base(PACK + "common-experience.md", "- one\n", "- one\n- base\n")
        self.change_base(PACK + "ARCHITECTURE.md", "demo", "new")
        self.change_base(PACK + "base-project/lib/main.txt", "app", "new app")
        self.write(self.remote, ".agents/skills/new/SKILL.md", "new\n")
        (self.remote / "scripts/check_specs.py").unlink()
        tip = self.commit(self.remote)
        self.assertIn("Run pull", self.run_cli("status"))
        self.run_cli("pull")
        self.assertIn("line 2 mine", self.read("specs/contracts/done.md"))
        self.assertIn("line 11 base", self.read("specs/contracts/done.md"))
        self.assertEqual(set(self.read("specs/features/common-experience.md").split("\n")), {"- one", "- mine", "- base", ""})
        self.assertEqual((self.read("ARCHITECTURE.md"), self.read("lib/main.txt")), ("my arch\n", "app\n"))
        self.assertEqual(self.read(".agents/skills/new/SKILL.md"), "new\n")
        self.assertFalse((self.root / "scripts/check_specs.py").exists())
        self.assertEqual(json.loads(self.read(".base-spec.json"))["commit"], tip)
        self.assertIn("base-spec/pull-", self.git("branch", "--show-current"))
        self.commit(self.root)
        self.assertIn("already up to date", self.run_cli("pull"))

    def test_pull_conflict(self):
        self.init("demo")
        self.change_base("AGENTS.md", "line 5\n", "line 5 base\n")
        self.commit(self.remote)
        self.write(self.root, "AGENTS.md", BODY.replace("line 5\n", "line 5 mine\n"))
        self.run_cli("pull", expect=1)  # uncommitted changes
        self.commit(self.root)
        self.assertIn("CONFLICT (1)", self.run_cli("pull", expect=2))
        for part in ("<<<<<<< project", "line 5 mine", "line 5 base"):
            self.assertIn(part, self.read("AGENTS.md"))
        self.assertIn("Conflict markers left", self.run_cli("status"))
        self.assertIn("still has conflict markers", self.run_cli("push", "--message", "m", "AGENTS.md", expect=1))

    def test_pull_follows_renames_and_reports_what_it_cannot_place(self):
        self.init("demo")
        self.write(self.root, ".agents/skills/build/SKILL.md", "build\n" + BODY.replace("line 3\n", "line 3 mine\n"))
        self.write(self.root, ".agents/skills/fix/SKILL.md", "fix\n" + BODY + "mine\n")
        self.commit(self.root)
        self.git("mv", ".agents/skills/build", ".agents/skills/make", cwd=self.remote)
        self.change_base(".agents/skills/make/SKILL.md", "line 9\n", "line 9 base\n")
        self.git("rm", "-qr", ".agents/skills/fix", cwd=self.remote)
        self.commit(self.remote)
        out = self.run_cli("pull", expect=2)
        merged = self.read(".agents/skills/make/SKILL.md")
        self.assertTrue("line 3 mine" in merged and "line 9 base" in merged, out)
        self.assertFalse((self.root / ".agents/skills/build").exists())
        self.assertFalse((self.root / ".agents/skills/fix").exists())
        self.assertIn("+mine", self.read(".base-spec/port/.agents/skills/fix/SKILL.md.diff"))

    def test_pull_replaces_a_link_with_a_folder(self):
        (self.remote / ".cursor").mkdir()
        (self.remote / ".cursor/rules").symlink_to("../.agents/rules")
        self.commit(self.remote)
        self.init("demo")
        (self.remote / ".cursor/rules").unlink()
        self.write(self.remote, ".cursor/rules/a.mdc", "a\n")
        self.commit(self.remote)
        self.run_cli("pull")
        self.assertEqual(self.read(".cursor/rules/a.mdc"), "a\n")
        self.assertFalse((self.root / ".cursor/rules").is_symlink())

    def test_pull_respects_a_deleted_file(self):
        self.init("demo")
        (self.root / ".agents/skills/fix/SKILL.md").unlink()
        self.commit(self.root)
        self.change_base(".agents/skills/fix/SKILL.md", "line 1\n", "line one\n")
        self.commit(self.remote)
        self.assertIn("you deleted it", self.run_cli("pull"))
        self.assertFalse((self.root / ".agents/skills/fix/SKILL.md").exists())

    def old_clone(self, keep_history):
        """A project made the old way: clone the base and copy the pack out."""
        self.root.rmdir()
        self.git("clone", "-q", str(self.remote), str(self.root), cwd=self.tmp)
        if not keep_history:
            subprocess.run(["rm", "-rf", str(self.root / ".git")], check=True)
            self.git("init", "-q")
        self.write(self.root, "specs/contracts/done.md", BODY + "mine\n")
        self.write(self.root, "scripts/verify.sh", "real verify\n")
        self.write(self.root, "lib/main.txt", "real app\n")
        self.commit(self.root)

    def test_pull_registers_an_old_clone(self):
        for line, keep_history in ((5, True), (6, False)):
            with self.subTest(keep_history=keep_history):
                self.root = self.tmp / ("old%d" % keep_history)
                self.root.mkdir()
                start = self.git("rev-parse", "HEAD", cwd=self.remote)
                self.old_clone(keep_history)
                self.change_base("AGENTS.md", "line %d\n" % line, "line %d base\n" % line)
                self.commit(self.remote)
                out = self.run_cli("pull", "--base", str(self.remote), expect=3)
                self.assertIn("--from %s --pack demo" % start[:12], out)
                self.assertFalse((self.root / ".base-spec.json").exists())
                self.run_cli("pull", "--base", str(self.remote), "--from", start, "--pack", "demo", "--prune")
                self.assertIn("line %d base" % line, self.read("AGENTS.md"))
                self.assertIn("mine", self.read("specs/contracts/done.md"))
                self.assertEqual(self.read("lib/main.txt"), "real app\n")
                self.assertFalse((self.root / PACK / "base-project").exists())
                self.assertTrue((self.root / PACK / "skills/lint/SKILL.md").exists())

    # push
    def branch_file(self, branch, name):
        return self.git("show", "%s:%s" % (branch, name), cwd=self.tmp / "home")

    def pushed(self):
        return [b for b in self.git("branch", "--format=%(refname:short)", cwd=self.tmp / "home").split() if b != "main"]

    def test_push_maps_files_back_to_the_pack(self):
        self.init("demo")
        self.write(self.root, "specs/contracts/done.md", BODY + "dark mode\n")
        self.write(self.root, "AGENTS.md", BODY + "only here\n")
        out = self.run_cli("status")
        self.assertIn("specs/contracts/done.md", out)
        self.run_cli("push", "--message", "Test dark mode", "specs/contracts/done.md")
        (branch,) = self.pushed()
        self.assertRegex(branch, r"^from-app/.*-test-dark-mode$")
        self.assertIn("dark mode", self.branch_file(branch, PACK + "contracts/done.md"))
        self.assertEqual(self.branch_file(branch, "specs/contracts/done.md"), "stub")
        self.assertNotIn("only here", self.branch_file(branch, "AGENTS.md"))
        self.assertEqual(self.git("branch", "--list", "from-*", cwd=self.remote), "")
        self.run_cli("keep", "AGENTS.md")
        self.assertNotIn("AGENTS.md", self.run_cli("status"))
        # once the base has it, pulling brings no conflict
        self.git("fetch", "-q", str(self.tmp / "home"), branch, cwd=self.remote)
        self.git("merge", "-q", "FETCH_HEAD", cwd=self.remote)
        self.commit(self.root)
        self.run_cli("pull")
        self.assertIn("dark mode", self.read("specs/contracts/done.md"))

    def test_push_refuses_stale_and_project_files(self):
        self.init("demo")
        self.write(self.root, "AGENTS.md", BODY + "x\n")
        self.write(self.root, ".agents/skills/feature-pay/SKILL.md", "secret\n")
        self.write(self.root, "specs/features/pay/SPEC.md", "secret\n")
        self.assertNotIn("feature-pay", self.run_cli("status"))
        for name in ("ARCHITECTURE.md", "specs/features/pay/SPEC.md", ".agents/skills/feature-pay", "lib/main.txt",
                     "specs/contracts/domain-invariants.md"):
            self.assertIn("belongs to the project", self.run_cli("push", "--message", "m", name, expect=1))
        self.change_base("AGENTS.md", "line 5\n", "line 5 base\n")
        self.commit(self.remote)
        self.assertIn("Run pull first", self.run_cli("push", "--message", "m", "AGENTS.md", expect=1))
        self.assertEqual(self.pushed(), [])

    def test_push_prepared_content_and_publish(self):
        self.init("demo")
        self.write(self.root, "AGENTS.md", BODY + "ACME only\ngeneral\n")
        self.write(self.tmp, "ready/AGENTS.md", BODY + "general\n")
        self.run_cli("push", "--message", "m", "--content", str(self.tmp / "ready"), "--publish", "AGENTS.md")
        (branch,) = self.pushed()
        self.assertNotIn("ACME", self.git("show", branch + ":AGENTS.md", cwd=self.remote))
        self.assertIn("ACME", self.read("AGENTS.md"))

    def test_publish_through_a_fork(self):
        self.init("demo")
        self.write(self.root, "AGENTS.md", BODY + "general\n")
        self.run_cli("push", "--message", "m", "AGENTS.md")
        (branch,) = self.pushed()
        hooks = self.remote / ".git/hooks/pre-receive"  # no write access to the base
        hooks.parent.mkdir(exist_ok=True)
        hooks.write_text("#!/bin/sh\necho denied >&2\nexit 1\n")
        hooks.chmod(0o755)
        self.assertIn("--fork YOUR-NAME", self.run_cli("publish", branch, expect=1))
        fork = self.tmp / "fork.git"
        self.git("clone", "-q", "--bare", str(self.remote), str(fork), cwd=self.tmp)
        self.run_cli("publish", branch, "--fork", str(fork))
        self.assertIn("general", self.git("show", branch + ":AGENTS.md", cwd=fork))
        self.write(self.root, "AGENTS.md", BODY + "general two\n")
        self.run_cli("push", "--message", "second", "--publish", "AGENTS.md")  # the fork is remembered
        self.assertIn("-second", self.git("branch", "--list", "from-*", cwd=fork))
        self.assertIn("no branch nope", self.run_cli("publish", "nope", expect=1))

    def test_new_skill_in_pack(self):
        self.init("demo")
        self.write(self.root, ".agents/skills/motion/SKILL.md", "motion\n")
        self.write(self.root, "skills-lock.json", json.dumps({"skills": {"motion": {"source": "a/b"}}}))
        self.assertIn(".agents/skills/motion   (from a/b)", self.run_cli("status"))
        self.assertIn("add a row", self.run_cli("skill", "motion", "--pack"))
        self.assertFalse((self.root / ".agents/skills/motion").exists())
        self.run_cli("push", "--message", "motion", PACK + "skills/motion")
        self.assertEqual(self.branch_file(self.pushed()[0], PACK + "skills/motion/SKILL.md"), "motion")

    def test_new_skill_in_pack_but_outside(self):
        self.init("demo")
        self.write(self.root, ".agents/skills/motion/SKILL.md", "motion\n")
        self.run_cli("skill", "motion", "--pack", "--outside")
        self.run_cli("push", "--message", "motion", ".agents/skills/motion")
        branch = self.pushed()[0]
        self.assertEqual(self.branch_file(branch, PACK + "skills/motion/SKILL.md"), "motion")
        self.git("fetch", "-q", str(self.tmp / "home"), branch, cwd=self.remote)
        self.git("merge", "-q", "FETCH_HEAD", cwd=self.remote)
        second = self.root
        self.root = self.tmp / "second"
        self.root.mkdir()
        self.init("demo")
        self.assertEqual(self.read(".agents/skills/motion/SKILL.md"), "motion\n")
        self.assertFalse((self.root / PACK / "skills/motion").exists())
        self.root = second
        self.commit(self.root)
        self.run_cli("pull")
        self.assertNotIn("motion", self.run_cli("status"))

    def test_new_skill_local(self):
        self.init("demo")
        self.write(self.root, ".agents/skills/acme/SKILL.md", "acme\n")
        self.run_cli("skill", "acme", "--local")
        self.assertNotIn("acme", self.run_cli("status"))

    def test_your_own_work_in_the_clone_is_untouched(self):
        self.init("demo")
        self.write(self.tmp / "home", "AGENTS.md", "half done\n")
        self.write(self.root, "AGENTS.md", BODY + "x\n")
        self.run_cli("push", "--message", "m", "AGENTS.md")
        self.assertEqual((self.tmp / "home/AGENTS.md").read_text(), "half done\n")


if __name__ == "__main__":
    unittest.main()
