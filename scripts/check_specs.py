#!/usr/bin/env python3
"""Stack-neutral checks for specs/plans/*/tasks_tracking.json.

  check_specs.py                              check every plan (called by verify.sh)
  check_specs.py --plan NNN-slug              strict check of one plan, before closing it
  check_specs.py --start NNN-slug [--rebuild] start building: snapshot the ACs and, when the plan
                                              has an open SPEC-DELTA, write SPEC-NEXT.md
  check_specs.py --delta NNN-slug             show how the ACs changed since the plan started
  check_specs.py --start-verification NNN-slug [--only AC-1,AC-2] [--new-cycle]
                                              write the verification.json skeleton
  check_specs.py --merge NNN-slug             plan finished: merge SPEC-NEXT.md into the feature SPEC

Python 3.9+, standard library only. Exit 0 = OK, 1 = failed.
"""
import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

STATUSES = {"todo", "in_progress", "implemented", "verified", "blocked"}
STARTED = {"in_progress", "implemented", "verified"}
BUILT = {"implemented", "verified"}
VERDICTS = {"pending", "pass", "fail", "unverifiable"}
MAX_ROUNDS = 3
TYPES = {"feature", "change", "mirror"}
NEXT = "SPEC-NEXT.md"
NEXT_NOTE = "<!-- Generated from the feature SPEC and SPEC-DELTA. Merged back when the plan is done. -->"
# Harness material. Everything else in the repo counts as app source.
NOT_APP = (".agents/", ".claude/", ".cursor/", ".github/", "artifacts/", "design/",
           "docs/", "qc_test/", "scripts/", "specs/")

AC_START = re.compile(r"^\s*(?:[-*+]\s+|#+\s+|\|\s*)?\**(AC-\d+[a-z]?)\b")
HEADING = re.compile(r"^#{1,6}\s")


def load_json(path):
    return json.loads(path.read_text(encoding="utf-8"))


def write_json(path, data):
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def read(path):
    return path.read_text(encoding="utf-8") if path.is_file() else ""


def frontmatter(text):
    """Flat `key: value` pairs of a leading --- block."""
    lines, out = text.splitlines(), {}
    if lines and lines[0].strip() == "---":
        for line in lines[1:]:
            if line.strip() == "---":
                break
            key, sep, value = line.partition(":")
            if sep:
                out[key.strip()] = value.split(" #")[0].strip()
    return out


def set_field(text, key, value):
    """Replace one frontmatter value; leaves the text alone when the key is missing."""
    return re.sub(r"(?m)\A(---\n(?:(?!---).*\n)*?%s:)[^\n#]*" % re.escape(key),
                  lambda m: "%s %s%s" % (m.group(1), value, "  " if text[m.end():m.end() + 1] == "#" else ""),
                  text, count=1)


def ac_blocks(lines, start=0, end=None):
    """[(AC id, first line, line after the last non-empty one)] within lines[start:end]."""
    end = len(lines) if end is None else end
    blocks, current = [], None
    for i in range(start, end):
        match = AC_START.match(lines[i])
        if match:
            current = [match.group(1), i, i + 1]
            blocks.append(current)
        elif HEADING.match(lines[i]) or lines[i].strip() == "---":
            current = None
        elif current and lines[i].strip():
            current[2] = i + 1
    return [tuple(b) for b in blocks]


def ac_section(lines):
    """Line range of the Acceptance Criteria section, or of the whole file without one."""
    start = next((i for i, l in enumerate(lines)
                  if HEADING.match(l) and "acceptance criteria" in l.lower()), None)
    if start is None:
        return 0, len(lines)
    level = len(lines[start]) - len(lines[start].lstrip("#"))
    end = next((i for i in range(start + 1, len(lines)) if HEADING.match(lines[i])
                and len(lines[i]) - len(lines[i].lstrip("#")) <= level), len(lines))
    return start + 1, end


def parse_acs(text):
    """Return ({AC id: text}, [duplicate ids])."""
    lines = text.splitlines()
    acs, duplicates = {}, []
    for ac, first, last in ac_blocks(lines, *ac_section(lines)):
        if ac in acs:
            duplicates.append(ac)
        acs[ac] = "\n".join(l.strip() for l in lines[first:last] if l.strip())
    return acs, duplicates


class Delta:
    """One SPEC-DELTA*.md: the AC changes the user approved."""

    def __init__(self, path):
        self.path, self.name, text = path, path.name, read(path)
        self.meta = frontmatter(text)
        self.open = self.meta.get("merged", "false").lower() in ("", "false")
        self.hash = ac_hash(text)
        self.changes, self.other = {"ADDED": {}, "MODIFIED": {}, "REMOVED": {}}, ""
        lines = text.splitlines()
        heads = [i for i, l in enumerate(lines) if l.startswith("## ")] + [len(lines)]
        for start, end in zip(heads, heads[1:]):
            title = lines[start][3:].strip().upper()
            if title.startswith("OTHER"):
                self.other = "\n".join(lines[start + 1:end]).strip()
            for kind in self.changes:
                if title.startswith(kind):
                    # "> Before: ..." lines are for the reviewer only.
                    body = [l for l in lines[start + 1:end] if not l.lstrip().startswith(">")]
                    for ac, first, last in ac_blocks(body):
                        self.changes[kind][ac] = body[first:last]

    def touched(self):
        return set(self.changes["ADDED"]) | set(self.changes["MODIFIED"])

    def problems(self, base):
        acs, ids = parse_acs(base)[0], [ac for group in self.changes.values() for ac in group]
        out = ["%s: %s is listed twice" % (self.name, ac) for ac in sorted(set(ids)) if ids.count(ac) > 1]
        out += ["%s: ADDED %s already exists in the SPEC" % (self.name, ac)
                for ac in self.changes["ADDED"] if ac in acs]
        out += ["%s: %s %s is not in the SPEC" % (self.name, kind, ac)
                for kind in ("MODIFIED", "REMOVED") for ac in self.changes[kind] if ac not in acs]
        if self.meta.get("bump") not in ("patch", "minor", "major"):
            out.append("%s: bump must be patch, minor or major" % self.name)
        if not ids and not self.other:
            out.append("%s: lists no change" % self.name)
        return out

    def apply(self, base):
        lines = base.splitlines()
        start, end = ac_section(lines)
        blocks = ac_blocks(lines, start, end)
        insert = blocks[-1][2] if blocks else end
        for ac in self.changes["ADDED"]:
            lines[insert:insert] = [""] + self.changes["ADDED"][ac]
            insert += 1 + len(self.changes["ADDED"][ac])
        for ac, first, last in reversed(blocks):
            if ac in self.changes["MODIFIED"]:
                lines[first:last] = self.changes["MODIFIED"][ac]
            elif ac in self.changes["REMOVED"]:
                while last < len(lines) and not lines[last].strip():
                    last += 1
                del lines[first:last]
        return "\n".join(lines) + "\n"

    def bumped(self, version):
        try:
            major, minor, patch = (int(n) for n in version.split("."))
        except ValueError:
            sys.exit("cannot bump SPEC version %r; it must look like 1.2.3" % version)
        return {"major": "%d.0.0" % (major + 1), "minor": "%d.%d.0" % (major, minor + 1),
                "patch": "%d.%d.%d" % (major, minor, patch + 1)}[self.meta["bump"]]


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
        self.type = self.data.get("type")
        self.doc = root / (self.data.get("implementation_path") or "")
        self.verify_flag = frontmatter(read(self.doc)).get("verify_implementation", "true")
        self.verify = self.verify_flag.lower() != "false"  # missing or odd values keep the check on
        closed = {"verified"} if self.verify else BUILT
        self.finished = bool(self.tasks) and all(t.get("status") in closed for t in self.tasks)
        self.started = any(t.get("status") in STARTED for t in self.tasks)

        lock_file = folder / "spec-lock.json"
        self.lock = load_json(lock_file) if lock_file.is_file() else {}
        self.locked = self.lock.get("acs")
        self.turned_off = self.lock.get("verify_implementation") is True and not self.verify

        # self.spec is the feature SPEC (or REQUEST.md). self.text is the SPEC this plan is built and
        # graded against: SPEC-NEXT.md while building, a preview of it before, the feature SPEC after.
        rel = self.data.get("spec_path")
        self.spec = root / rel if rel else folder / "SPEC.md"
        self.living = read(self.spec)
        self.deltas = [Delta(p) for p in sorted(
            folder.glob("SPEC-DELTA*.md"), key=lambda p: int(re.sub(r"\D", "", p.stem) or 1))]
        self.open_deltas = [d for d in self.deltas if d.open]
        self.next = folder / NEXT
        self.graded_path, self.text = self.spec, self.living
        if self.next.is_file():
            self.graded_path, self.text = self.next, read(self.next)
        elif len(self.open_deltas) == 1:
            self.text = self.open_deltas[0].apply(self.living)
        self.acs, self.duplicates = ({}, []) if self.spec.name == "REQUEST.md" else parse_acs(self.text)

    def cited(self, statuses=None):
        return {ref for t in self.tasks if statuses is None or t.get("status") in statuses
                for ref in t.get("acceptance_ref") or []}

    def scope(self):
        """ACs this plan answers for. ACs that a later plan adds to the SPEC are not in it."""
        changed = {ac for d in self.open_deltas for ac in d.touched()}
        if self.data.get("ac_scope") != "all":
            return self.cited() | changed
        base = self.acs if self.locked is None else set(self.locked) & set(self.acs)
        return set(base) | self.cited() | changed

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

    by_id = {}
    for task in plan.tasks:
        if task.get("id") in by_id:
            errors.append("duplicate task id %s" % task.get("id"))
        by_id[task.get("id")] = task
    if sum(t.get("status") == "in_progress" for t in plan.tasks) > 1:
        errors.append("more than one task in_progress (WIP=1)")

    if plan.modern:
        check_approval(plan, drift)
        check_deltas(plan, errors, warnings)
        if plan.type not in TYPES:
            errors.append("type must be feature, change or mirror")
        if plan.data.get("ac_scope") not in ("all", "listed"):
            errors.append('ac_scope must be "all" or "listed"')
        if plan.verify_flag.lower() not in ("true", "false"):
            errors.append("verify_implementation must be true or false, not %r" % plan.verify_flag)
        if plan.turned_off:
            warnings.append("verify_implementation was turned off after building started; "
                            "only the user may do that")
        for ac in sorted(plan.scope() - plan.cited()):
            drift.append("%s is in the SPEC but no task cites it" % ac)

    verification = plan.verification()
    results = {r.get("ac"): r for r in (verification or {}).get("results", [])}
    for task in plan.tasks:
        if plan.modern or task.get("status") != "verified":
            check_task(plan, task, by_id, results, errors, drift, warnings, strict)
        else:  # work closed before these checks existed is history
            check_task(plan, task, by_id, results, warnings, warnings, warnings, strict)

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
    if plan.finished and not strict:
        # History: later plans change the SPEC and the code, and that is nobody's job to fix here.
        warnings = [w for w in warnings if "turned off after" in w]
        if plan.open_deltas:
            warnings.append("all tasks are closed; run --merge")
    return errors, warnings


def unapproved(plan):
    """Documents that must be approved before building, and are not."""
    docs = [plan.doc]
    if "features" in plan.spec.parts:  # REQUEST.md is the raw ask and is never approved
        docs.append(plan.spec)
    return [str(doc.relative_to(plan.root)) for doc in docs
            if frontmatter(read(doc)).get("status") not in ("approved", "living")]


def check_approval(plan, drift):
    if plan.started:
        drift += ["tasks have started but %s is not approved" % doc for doc in unapproved(plan)]


def check_deltas(plan, errors, warnings):
    if len(plan.open_deltas) > 1:
        errors.append("more than one open SPEC-DELTA; merge one batch at a time")
        return
    if not plan.open_deltas:
        if plan.next.is_file():
            errors.append("SPEC-NEXT.md exists without an open SPEC-DELTA")
        if plan.locked is not None and not plan.deltas and not plan.finished:
            changed = sorted(ac for ac in set(plan.locked) | set(plan.acs)
                             if ac_hash(plan.locked.get(ac, "")) != ac_hash(plan.acs.get(ac, "")))
            if changed:
                warnings.append("ACs changed since building started, without a SPEC-DELTA: %s"
                                % ", ".join(changed))
        return
    delta = plan.open_deltas[0]
    batch = plan.lock.get("batch") or {}
    building = plan.next.is_file()
    base = batch.get("base_spec", plan.living) if building else plan.living
    errors += delta.problems(base)
    if plan.root / delta.meta.get("target", "") != plan.spec:
        errors.append("%s: target is not the plan's spec_path" % delta.name)
    if not building:
        if any(t.get("status") == "in_progress" for t in plan.tasks):
            errors.append("building without SPEC-NEXT.md; run --start first")
        return
    if batch.get("delta_hash") != delta.hash:
        errors.append("%s changed after building started; ask the user to approve it, "
                      "then run --start --rebuild" % delta.name)
        return
    expected = parse_acs(delta.apply(base))[0]
    for ac in sorted(set(expected) | set(plan.acs)):
        if ac_hash(expected.get(ac, "")) != ac_hash(plan.acs.get(ac, "")):
            errors.append("SPEC-NEXT.md changes %s, which %s does not allow" % (ac, delta.name))
    if plan.living != base:
        warnings.append("the feature SPEC changed since building started; --merge will combine both")


def check_task(plan, task, by_id, results, errors, drift, warnings, strict):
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
                warnings if removed else drift)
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


def start(plan, rebuild):
    waiting = unapproved(plan)
    if waiting:
        sys.exit("not approved: %s. Ask the user to review it and set status: approved."
                 % ", ".join(waiting))
    lock = dict(plan.lock) or {
        "spec_path": plan.spec.relative_to(plan.root).as_posix(),
        "spec_version": frontmatter(plan.living).get("version", ""),
        "verify_implementation": plan.verify,
        "acs": {} if plan.spec.name == "REQUEST.md" else parse_acs(plan.living)[0]}
    if not plan.open_deltas:
        write_json(plan.folder / "spec-lock.json", lock)
        print("ready. Build against %s" % lock["spec_path"])
        return
    if len(plan.open_deltas) > 1:
        sys.exit("more than one open SPEC-DELTA; merge one batch at a time")
    delta = plan.open_deltas[0]
    if plan.next.is_file() and not rebuild:
        if (lock.get("batch") or {}).get("delta_hash") != delta.hash:
            sys.exit("%s changed after building started. Once the user approves the change, run "
                     "--start %s --rebuild" % (delta.name, plan.name))
        print("ready. SPEC-NEXT.md already there, kept")
        return
    version = frontmatter(plan.living).get("version", "")
    problems = delta.problems(plan.living)
    if delta.meta.get("base_version") != version:
        problems.append("%s was written for SPEC %s, but the SPEC is now %s. Review the delta against it, "
                        "update base_version, and ask the user to approve again"
                        % (delta.name, delta.meta.get("base_version"), version))
    if problems:
        sys.exit("\n".join(problems))
    text = set_field(delta.apply(plan.living), "version", delta.bumped(version))
    head, sep, body = text.partition("\n---\n")
    plan.next.write_text(head + sep + NEXT_NOTE + "\n" + body, encoding="utf-8")
    lock["batch"] = {"delta": delta.name, "delta_hash": delta.hash, "base_spec": plan.living}
    write_json(plan.folder / "spec-lock.json", lock)
    print("ready. Build against %s" % plan.next.relative_to(plan.root))
    if delta.other:
        print("Now edit these sections in SPEC-NEXT.md by hand (not the ACs):\n%s" % delta.other)


def merge(plan):
    if not plan.open_deltas:
        print("nothing to merge")
        return
    if not plan.next.is_file():
        sys.exit("no SPEC-NEXT.md; run --start first")
    if not plan.finished:
        sys.exit("not merged: some tasks are not closed. The feature SPEC stays as it is")
    errors, _ = check_plan(plan, strict=True)
    if errors:
        sys.exit("not merged:\n" + "\n".join(errors))
    delta, base = plan.open_deltas[0], plan.lock["batch"]["base_spec"]
    version = frontmatter(plan.living).get("version", "")
    theirs = plan.text.replace(NEXT_NOTE + "\n", "", 1)
    with tempfile.TemporaryDirectory() as tmp:
        files = []
        for name, text in (("feature SPEC", plan.living), ("base", base), (NEXT, theirs)):
            files.append(Path(tmp) / name)
            files[-1].write_text(set_field(text, "version", version), encoding="utf-8")
        run = subprocess.run(["git", "merge-file", "-p", "-L", "feature SPEC", "-L", "base", "-L", NEXT]
                             + [str(f) for f in files], capture_output=True)
    result = run.stdout.decode("utf-8")
    if run.returncode:
        old, now = parse_acs(base)[0], parse_acs(plan.living)[0]
        both = [ac for ac in sorted(set(old) | set(now)) if old.get(ac) != now.get(ac)
                and any(ac in group for group in delta.changes.values())]
        sys.exit("not merged: the feature SPEC changed in the same place since building started%s. "
                 "Ask the user which version is right, update the delta and base_version, then run "
                 "--start %s --rebuild and /verify-implementation again.\n%s"
                 % (" (%s)" % ", ".join(both) if both else "", plan.name,
                    run.stderr.decode("utf-8", "replace") or conflicts(result)))
    duplicates = parse_acs(result)[1]
    if duplicates:
        sys.exit("not merged: %s would appear twice in the SPEC" % ", ".join(duplicates))
    new_version = delta.bumped(version)
    plan.spec.write_text(set_field(result, "version", new_version), encoding="utf-8")
    text = read(delta.path)
    if "merged" in delta.meta:
        text = set_field(text, "merged", new_version)
    else:
        text = text.replace("---\n", "---\nmerged: %s\n" % new_version, 1)
    delta.path.write_text(text, encoding="utf-8")
    plan.next.unlink()
    write_json(plan.folder / "spec-lock.json", dict(plan.lock, batch=None))
    print("merged into %s, version %s. Now update IMPLEMENTATION.md and change-log.json beside it"
          % (plan.spec.relative_to(plan.root), new_version))
    if plan.living != base:
        print("The feature SPEC had also changed since building started; run the feature's tests again.")


def conflicts(text):
    return "\n".join(re.findall(r"(?ms)^<<<<<<< .*?^>>>>>>> [^\n]*", text))


def show_delta(plan):
    if plan.locked is None:
        sys.exit("%s has not started; run --start first" % plan.name)
    old, new = plan.locked, plan.acs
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
    print("\n\n".join(parts) if parts else "No AC changed since the plan started.")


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
        "spec_path": plan.graded_path.relative_to(plan.root).as_posix(),
        "spec_version": frontmatter(plan.text).get("version", ""),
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
    parser = argparse.ArgumentParser(allow_abbrev=False, description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    group = parser.add_mutually_exclusive_group()
    for flag in ("--plan", "--start", "--delta", "--start-verification", "--merge"):
        group.add_argument(flag, metavar="NNN-slug")
    parser.add_argument("--only", default="", help="grade these ACs again, carry other passes")
    parser.add_argument("--new-cycle", action="store_true", help="restart the round count")
    parser.add_argument("--rebuild", action="store_true",
                        help="with --start: write SPEC-NEXT.md again after the delta was changed")
    args = parser.parse_args(argv)
    root = args.root.resolve()

    if args.start:
        return start(find_plan(root, args.start), args.rebuild)
    if args.delta:
        return show_delta(find_plan(root, args.delta))
    if args.merge:
        return merge(find_plan(root, args.merge))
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
