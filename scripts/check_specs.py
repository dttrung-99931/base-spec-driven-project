#!/usr/bin/env python3
"""Stack-neutral checks for specs/plans/*/tasks_tracking.json.

  check_specs.py                              check every plan (called by verify.sh)
  check_specs.py --plan NNN-slug              strict check of one plan, before closing it
  check_specs.py --lock NNN-slug              snapshot the approved ACs (start of `do`)
  check_specs.py --delta NNN-slug             show how the ACs changed since the snapshot
  check_specs.py --start-verification NNN-slug [--only AC-1,AC-2] [--new-cycle]
                                              write the verification.json skeleton

Python 3.9+, standard library only. Exit 0 = OK, 1 = failed.
"""
import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
from pathlib import Path

STATUSES = {"todo", "in_progress", "implemented", "verified", "blocked"}
STARTED = {"in_progress", "implemented", "verified"}
BUILT = {"implemented", "verified"}
VERDICTS = {"pending", "pass", "fail", "unverifiable"}
MAX_ROUNDS = 3
# Harness material. Everything else in the repo counts as app source.
NOT_APP = (".agents/", ".claude/", ".cursor/", ".github/", "artifacts/", "design/",
           "docs/", "qc_test/", "scripts/", "specs/")

AC_START = re.compile(r"^\s*(?:[-*+]\s+|#+\s+|\|\s*)?\**(AC-\d+[a-z]?)\b")
HEADING = re.compile(r"^#{1,6}\s")


def load_json(path):
    return json.loads(path.read_text(encoding="utf-8"))


def write_json(path, data):
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def frontmatter(path):
    """Flat `key: value` pairs of a leading --- block."""
    lines = path.read_text(encoding="utf-8").splitlines()
    out = {}
    if lines and lines[0].strip() == "---":
        for line in lines[1:]:
            if line.strip() == "---":
                break
            key, sep, value = line.partition(":")
            if sep:
                out[key.strip()] = value.split(" #")[0].strip()
    return out


def parse_acs(path):
    """Return ({AC id: text}, [duplicate ids]). Reads the Acceptance Criteria section if there is one."""
    lines = path.read_text(encoding="utf-8").splitlines()
    start = next((i for i, l in enumerate(lines)
                  if HEADING.match(l) and "acceptance criteria" in l.lower()), None)
    if start is not None:
        level = len(lines[start]) - len(lines[start].lstrip("#"))
        end = next((i for i in range(start + 1, len(lines))
                    if HEADING.match(lines[i])
                    and len(lines[i]) - len(lines[i].lstrip("#")) <= level), len(lines))
        lines = lines[start + 1:end]
    acs, duplicates, current = {}, [], None
    for line in lines:
        match = AC_START.match(line)
        if match:
            current = match.group(1)
            if current in acs:
                duplicates.append(current)
            acs[current] = [line.strip()]
        elif HEADING.match(line) or line.strip() == "---":
            current = None
        elif current and line.strip():
            acs[current].append(line.strip())
    return {k: "\n".join(v) for k, v in acs.items()}, duplicates


def ac_hash(text):
    return hashlib.sha256(" ".join(text.split()).encode("utf-8")).hexdigest()[:12]


def app_fingerprint(root):
    """Hash of the app source on disk, or None outside git. Commits do not change it; edits do."""
    try:
        listed = subprocess.run(["git", "ls-files", "-coz", "--exclude-standard"], cwd=root,
                                capture_output=True, check=True).stdout
    except (OSError, subprocess.CalledProcessError):
        return None
    digest = hashlib.sha256()
    for name in sorted(set(filter(None, listed.decode("utf-8", "surrogateescape").split("\0")))):
        path = root / name
        if name.startswith(NOT_APP) or ("/" not in name and name.endswith(".md")):
            continue
        if path.is_file():
            digest.update(name.encode("utf-8", "surrogateescape") + b"\0")
            digest.update(hashlib.sha256(path.read_bytes()).digest())
    return digest.hexdigest()[:16]


class Plan:
    def __init__(self, root, folder):
        self.root, self.folder, self.name = root, folder, folder.name
        self.data = load_json(folder / "tasks_tracking.json")
        self.tasks = self.data.get("tasks") or []
        # Plans written before schema 2 only get the original checks.
        self.modern = int(self.data.get("schema_version") or 1) >= 2
        doc = root / (self.data.get("implementation_path") or "")
        self.verify_flag = frontmatter(doc).get("verify_implementation", "true") if doc.is_file() else "true"
        self.verify = self.verify_flag.lower() != "false"  # missing or odd values keep the check on
        closed = {"verified"} if self.verify else BUILT
        self.finished = bool(self.tasks) and all(t.get("status") in closed for t in self.tasks)
        rel = self.data.get("spec_path")
        self.spec = root / rel if rel else folder / "SPEC.md"
        self.acs, self.duplicates = parse_acs(self.spec) if self.spec.is_file() else ({}, [])
        lock_file = folder / "spec-lock.json"
        snapshot = load_json(lock_file) if lock_file.is_file() else {}
        self.locked = snapshot.get("acs")
        self.turned_off = snapshot.get("verify_implementation") is True and not self.verify

    def cited(self, statuses=None):
        return {ref for t in self.tasks if statuses is None or t.get("status") in statuses
                for ref in t.get("acceptance_ref") or []}

    def scope(self):
        """ACs this plan answers for. ACs that a later plan adds to the SPEC are not in it."""
        if self.data.get("ac_scope") != "all":
            return self.cited()
        base = self.acs if self.locked is None else set(self.locked) & set(self.acs)
        return set(base) | self.cited()

    def verification(self):
        path = self.folder / "verification.json"
        return load_json(path) if path.is_file() else None


def check_plan(plan, strict=False):
    """Return (errors, warnings). A finished plan is history: drift there only warns."""
    errors, warnings = [], []
    live = strict or not plan.finished
    drift = errors if live else warnings
    if not plan.spec.is_file():
        errors.append("SPEC not found: %s" % plan.spec)
    errors += ["duplicate %s in SPEC" % ac for ac in plan.duplicates]

    # Before `do`, a plan may cite ACs that its approved Spec delta has not added yet.
    coverage = drift if any(t.get("status") in STARTED for t in plan.tasks) else warnings

    by_id = {}
    for task in plan.tasks:
        if task.get("id") in by_id:
            errors.append("duplicate task id %s" % task.get("id"))
        by_id[task.get("id")] = task
    if sum(t.get("status") == "in_progress" for t in plan.tasks) > 1:
        errors.append("more than one task in_progress (WIP=1)")

    if plan.modern:
        check_approval(plan, drift)
        if plan.data.get("ac_scope") not in ("all", "listed"):
            errors.append('ac_scope must be "all" or "listed"')
        if plan.verify_flag.lower() not in ("true", "false"):
            errors.append("verify_implementation must be true or false, not %r" % plan.verify_flag)
        if plan.turned_off:
            warnings.append("verify_implementation was turned off after `do` started; "
                            "only the user may do that")
        for ac in sorted(plan.scope() - plan.cited()):
            coverage.append("%s is in the SPEC but no task cites it" % ac)

    verification = plan.verification()
    results = {r.get("ac"): r for r in (verification or {}).get("results", [])}
    for task in plan.tasks:
        check_task(plan, task, by_id, results, errors, drift, coverage, warnings, strict)

    if verification and plan.modern:
        for ac, result in results.items():
            if result.get("verdict") not in VERDICTS:
                errors.append("verification %s: invalid verdict %r" % (ac, result.get("verdict")))
            if ac in plan.acs and result.get("hash") != ac_hash(plan.acs[ac]):
                (errors if strict else warnings).append(
                    "%s changed after it was graded; run /verify-implementation again" % ac)
    if strict and plan.modern and not plan.verify:
        warnings.append("not independently verified (verify_implementation: false)")
    elif strict and plan.modern:
        if verification is None:
            if plan.cited():
                errors.append("no verification.json; run /verify-implementation")
        elif verification.get("app_fingerprint") != app_fingerprint(plan.root):
            errors.append("app source changed after grading started; run /verify-implementation again")
    return errors, warnings


def check_approval(plan, drift):
    if not any(t.get("status") in STARTED for t in plan.tasks):
        return
    docs = [plan.root / (plan.data.get("implementation_path") or "")]
    if "features" in plan.spec.parts:  # a plan-folder SPEC is the raw ask and is never approved
        docs.append(plan.spec)
    for doc in docs:
        if not doc.is_file():
            drift.append("missing %s" % doc)
        elif frontmatter(doc).get("status") not in ("approved", "living"):
            drift.append("tasks have started but %s is not approved" % doc.relative_to(plan.root))


def check_task(plan, task, by_id, results, errors, drift, coverage, warnings, strict):
    tid, status, tier = task.get("id", "?"), task.get("status", "todo"), task.get("tier")

    def err(message, to=errors):
        to.append("%s: %s" % (tid, message))

    if status not in STATUSES:
        err("invalid status %r" % status)
    if type(tier) is not int or not 0 <= tier <= 3:
        err("tier must be an integer 0..3")
        tier = 0
    for dep in task.get("depends_on") or []:
        if dep not in by_id:
            err("depends_on missing task %s" % dep)
        else:
            state = by_id[dep].get("status")
            # A built task may outlive its dependency being reopened or blocked after grading.
            if (status == "in_progress" and state not in BUILT) or (status in BUILT and state == "todo"):
                err("depends_on %s is %s" % (dep, state))
    refs = task.get("acceptance_ref") or []
    for ref in refs:
        if plan.spec.is_file() and ref not in plan.acs:
            removed = ref in (plan.locked or {})
            err("%s is not in the SPEC%s" % (ref, " any more" if removed else ""),
                warnings if removed else coverage)
    if status not in BUILT:
        return

    if not str(task.get("notes") or "").strip():
        err("%s but notes is empty" % status)
    proof = task.get("proof") or []
    if task.get("requires_screenshot") and not proof:
        err("%s and requires_screenshot, but proof is empty" % status)
    if not os.environ.get("CI"):  # proofs are gitignored, so CI never has them
        for item in proof:
            if not (plan.root / item).is_file():
                err("proof file not found: %s" % item, drift)
    if not plan.modern:
        return

    if not str(task.get("verify") or "").strip():
        err("%s but verify is empty (how is this task proven?)" % status)
    if tier >= 1:
        if not task.get("test_refs"):
            err("tier %d but test_refs is empty" % tier)
        if not str(task.get("red") or "").strip():
            err('tier %d but red is empty (failing run before the change, or "n/a: reason")' % tier)
    for ref in task.get("test_refs") or []:
        if not (plan.root / re.split(r"::|#", ref)[0]).is_file():
            err("test file not found: %s" % ref, drift)
    if status == "verified":
        for ref in (r for r in refs if r in plan.acs):
            problem = verdict_problem(plan, ref, results.get(ref))
            if problem:
                pending = (results.get(ref) or {}).get("verdict") == "pending"
                err("verified, but %s %s" % (ref, problem),
                    warnings if pending and not strict else errors)


def verdict_problem(plan, ac, result):
    """Why this AC does not count as passed, or None."""
    if not result:
        return "was never graded by /verify-implementation"
    if result.get("verdict") != "pass":
        return "was graded %r" % result.get("verdict")
    if not str(result.get("observed") or "").strip():
        return "passed without an observation"
    tests = result.get("tests") or []
    if any(t.get("exit_code") != 0 or not t.get("command") for t in tests):
        return "passed with a test that has no command or did not exit 0"
    needs_test = any((t.get("tier") or 0) >= 1 for t in plan.tasks
                     if ac in (t.get("acceptance_ref") or []))
    if needs_test and not tests:
        return "passed without any test run"
    return None


def lock(plan):
    path = plan.folder / "spec-lock.json"
    if path.exists():
        print("spec-lock: already there, kept (%s)" % path.relative_to(plan.root))
        return
    write_json(path, {"spec_path": str(plan.spec.relative_to(plan.root)),
                      "spec_version": frontmatter(plan.spec).get("version", ""),
                      "verify_implementation": plan.verify, "acs": plan.acs})
    print("spec-lock: %d ACs saved" % len(plan.acs))


def delta(plan):
    path = plan.folder / "spec-lock.json"
    if not path.is_file():
        sys.exit("no spec-lock.json in %s; run --lock first" % plan.name)
    old, new = load_json(path)["acs"], plan.acs
    changed = [k for k in new if k in old and ac_hash(old[k]) != ac_hash(new[k])]
    parts = []
    for title, keys in (("ADDED", [k for k in new if k not in old]), ("MODIFIED", changed),
                        ("REMOVED", [k for k in old if k not in new])):
        if keys:
            parts.append("## %s" % title)
        for key in keys:
            if title != "ADDED":
                parts.append("Before:\n%s" % old[key])
            if title != "REMOVED":
                parts.append(("After:\n" if title == "MODIFIED" else "") + new[key])
    print("\n\n".join(parts) if parts else "No AC changed since the snapshot.")


def start_verification(plan, only, new_cycle):
    if not plan.verify:
        sys.exit("verify_implementation is false in %s: skip this step. The user can set it to true "
                 "and ask again." % plan.data.get("implementation_path"))
    previous = plan.verification() or {}
    before = {r["ac"]: r for r in previous.get("results", [])}
    passed_all = bool(before) and all(r.get("verdict") == "pass" for r in before.values())
    number = 1 if new_cycle or passed_all or not before else previous.get("round", 0) + 1
    if number > MAX_ROUNDS:
        sys.exit("round limit (%d) reached: mark the tasks with failing ACs blocked and report. "
                 "Use --new-cycle only when the user asks for another try." % MAX_ROUNDS)
    waiting = {ref for t in plan.tasks if t.get("status") not in BUILT
               for ref in t.get("acceptance_ref") or []}
    unknown = only - set(plan.acs)
    if unknown:
        sys.exit("not in the SPEC: %s" % ", ".join(sorted(unknown)))
    results = []
    for ac, text in plan.acs.items():
        if ac not in plan.scope() or ac in waiting:
            continue
        old = before.get(ac)
        if only and ac not in only and old and old.get("verdict") == "pass" \
                and old.get("hash") == ac_hash(text):
            results.append(dict(old, carried=True))
        else:
            results.append({"ac": ac, "hash": ac_hash(text), "verdict": "pending", "tests": [],
                            "observed": "", "finding": (old or {}).get("finding", "")})
    if not results:
        sys.exit("nothing to grade: no AC has all of its tasks implemented")
    write_json(plan.folder / "verification.json", {
        "spec_path": str(plan.spec.relative_to(plan.root)),
        "spec_version": frontmatter(plan.spec).get("version", ""),
        "round": number, "app_fingerprint": app_fingerprint(plan.root), "results": results})
    pending = [r["ac"] for r in results if r["verdict"] == "pending"]
    print("round %d of %d. To grade: %s" % (number, MAX_ROUNDS, ", ".join(pending) or "none"))
    skipped = sorted(plan.scope() & waiting)
    if skipped:
        print("not graded, tasks not implemented: %s" % ", ".join(skipped))


def find_plan(root, name):
    folder = root / "specs" / "plans" / Path(name.rstrip("/")).name
    if not (folder / "tasks_tracking.json").is_file():
        sys.exit("no tasks_tracking.json in %s" % folder)
    return Plan(root, folder)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    group = parser.add_mutually_exclusive_group()
    for flag in ("--plan", "--lock", "--delta", "--start-verification"):
        group.add_argument(flag, metavar="NNN-slug")
    parser.add_argument("--only", default="", help="grade these ACs again, carry other passes")
    parser.add_argument("--new-cycle", action="store_true", help="restart the round count")
    args = parser.parse_args(argv)
    root = args.root.resolve()

    if args.lock:
        return lock(find_plan(root, args.lock))
    if args.delta:
        return delta(find_plan(root, args.delta))
    if args.start_verification:
        only = {a.strip() for a in args.only.split(",") if a.strip()}
        return start_verification(find_plan(root, args.start_verification), only, args.new_cycle)

    if args.plan:
        folders = [find_plan(root, args.plan).folder]
    else:
        plans = root / "specs" / "plans"
        folders = sorted(p for p in plans.iterdir()
                         if p.is_dir() and p.name != "_template") if plans.is_dir() else []
    failed = False
    for folder in folders:
        try:
            errors, warnings = check_plan(Plan(root, folder), strict=bool(args.plan))
        except FileNotFoundError:
            errors, warnings = ["missing tasks_tracking.json"], []
        except (ValueError, TypeError, AttributeError) as exc:
            errors, warnings = ["invalid JSON structure (%s)" % exc], []
        failed = failed or bool(errors)
        for message in errors:
            print("ERROR %s: %s" % (folder.name, message), file=sys.stderr)
        for message in warnings:
            print("warn  %s: %s" % (folder.name, message))
    if failed:
        print("check_specs: FAILED", file=sys.stderr)
        return 1
    print("check_specs: OK (%d plan(s))" % len(folders))
    return 0


if __name__ == "__main__":
    sys.exit(main())
