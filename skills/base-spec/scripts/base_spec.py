#!/usr/bin/env python3
"""Put the base spec into a project and keep the two in sync.

  base_spec.py init [PACK]                    add the base spec to the current project
  base_spec.py status                         what differs from the base
  base_spec.py pull [--from SHA [--pack P]]   merge the newest base into the project, on a new branch
  base_spec.py push --message M FILE...       commit project files to a new branch of the base clone
  base_spec.py publish BRANCH [--fork OWNER]  push that branch to GitHub, or to your fork of the base
  base_spec.py skill NAME (--pack [--outside] | --core | --local)
                                              say where a new project skill belongs
  base_spec.py keep FILE...                   mark local differences as wanted, so status stays quiet

The base is a git clone in ~/.base-spec ($BASE_SPEC_HOME). It is only read at its remote branch, and
push works in a temporary worktree, so your own work in that clone is never touched.
Python 3.9+, git, standard library only. Exit 0 = OK, 1 = failed, 2 = conflicts, 3 = needs an answer.
"""
import argparse
import datetime
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

DEFAULT_BASE = "https://github.com/dttrung-99931/base-spec-driven-project"
CONFIG = ".base-spec.json"
WORK = ".base-spec"  # reports and incoming files, git-ignored
PACKS = ".agents/skills/tech-spec-packs/"
SKILLS = ".agents/skills/"

# Kept in sync both ways. A trailing slash means the whole folder.
SYNC = (".agents/rules/", ".agents/references/", ".agents/skill-templates/", SKILLS, ".claude/", ".cursor/",
        "AGENTS.md", "CLAUDE.md", "docs/WORKFLOW.md", "scripts/check_specs.py", "scripts/hooks/",
        "scripts/tests/", "design/README.md", "design/_template/", "qc_test/README.md",
        "specs/features/_template/", "specs/plans/_template/", "specs/fixes-and-enhancements/_template/")
# Copied by init when missing, then owned by the project.
SEED = ("ARCHITECTURE.md", "artifacts/", "specs/")
SEED_CONTRACTS = ("domain-invariants.md",)
EXPERIENCE = "specs/features/common-experience.md"
IGNORE = ["artifacts/proofs/**", "!artifacts/proofs/.gitkeep", "__pycache__/", WORK + "/"]
# Folders where a file the base does not know is worth reporting.
WATCH = (".agents/rules/", ".agents/references/", SKILLS, "specs/contracts/")


def die(message, code=1):
    print(message, file=sys.stderr)
    sys.exit(code)


def git(*args, cwd, check=True, data=None):
    run = subprocess.run(["git", *args], cwd=cwd, capture_output=True, input=data)
    if check and run.returncode:
        die("git %s failed in %s:\n%s" % (args[0], cwd, run.stderr.decode("utf-8", "replace").strip()))
    return run


def text(run):
    return run.stdout.decode("utf-8", "surrogateescape").strip()


# ---------------------------------------------------------------- files as (mode, bytes)

def blob_id(data):
    return hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()


def read_file(path):
    """(mode, data) of a file or symlink, or None."""
    if path.is_symlink():
        return "120000", os.readlink(path).encode()
    if path.is_file():
        return ("100755" if os.access(path, os.X_OK) else "100644"), path.read_bytes()
    return None


def write_file(path, mode, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.is_symlink() or path.is_file():
        path.unlink()
    if mode == "120000":
        path.symlink_to(data.decode())
    else:
        path.write_bytes(data)
        path.chmod(0o755 if mode == "100755" else 0o644)


def delete_file(root, name):
    path = root / name
    path.unlink()
    for parent in path.parents:
        if parent == root or any(parent.iterdir()):
            break
        parent.rmdir()


# ---------------------------------------------------------------- base clone

class Base:
    def __init__(self, url, branch):
        self.home = Path(os.environ.get("BASE_SPEC_HOME") or Path.home() / ".base-spec").expanduser()
        self.url, self.branch, self.ref = url, branch, "origin/" + branch
        if not (self.home / ".git").exists():
            if self.home.exists() and any(self.home.iterdir()):
                die("%s exists but is not a git clone; move it or set BASE_SPEC_HOME" % self.home)
            self.home.parent.mkdir(parents=True, exist_ok=True)
            print("cloning the base to %s" % self.home)
            git("clone", "-q", url, str(self.home), cwd=self.home.parent)
        else:
            have = text(git("remote", "get-url", "origin", cwd=self.home))
            if normal_url(have) != normal_url(url):
                die("%s is a clone of %s, but this project uses %s. Set BASE_SPEC_HOME to another folder"
                    % (self.home, have, url))
            if git("fetch", "-q", "origin", cwd=self.home, check=False).returncode:
                print("warning: could not fetch the base; using what was fetched last", file=sys.stderr)
        self.tip = self.resolve(self.ref) or die("the base has no branch %s" % branch)

    def resolve(self, name):
        run = git("rev-parse", "-q", "--verify", name + "^{commit}", cwd=self.home, check=False)
        return text(run) or None

    def tree(self, commit):
        """{path: (mode, blob id)}"""
        out = git("ls-tree", "-r", "-z", commit, cwd=self.home).stdout.decode("utf-8", "surrogateescape")
        rows = (row.split("\t", 1) for row in out.split("\0") if row)
        return {name: (meta.split()[0], meta.split()[2]) for meta, name in rows}

    def contents(self, ids):
        """{blob id: bytes}"""
        ids = sorted(set(ids))
        out = git("cat-file", "--batch", cwd=self.home, data="\n".join(ids).encode() + b"\n").stdout if ids else b""
        result, at = {}, 0
        while at < len(out):
            end = out.index(b"\n", at)
            sha, _, size = out[at:end].split()
            result[sha.decode()] = out[end + 1:end + 1 + int(size)]
            at = end + 2 + int(size)
        return result

    def view(self, commit, pack):
        return View(self, commit, pack)

    def packs(self, commit):
        return sorted({n[len(PACKS):].split("/")[0] for n in self.tree(commit)
                       if re.match(re.escape(PACKS) + r"[^/]+/MANIFEST\.md$", n)})


def normal_url(url):
    url = re.sub(r"^git@([^:]+):", r"https://\1/", url.strip())
    return re.sub(r"(\.git)?/*$", "", url).lower()


class View:
    """The base at one commit, seen as project files: {project path: (mode, blob id, base path)}."""

    def __init__(self, base, commit, pack):
        self.base, self.commit, self.pack = base, commit, pack
        tree = base.tree(commit)
        self.outside = []
        placement = tree.get(PACKS + "%s/placement.json" % pack)
        if placement:
            self.outside = json.loads(base.contents([placement[1]])[placement[1]]).get("outside", [])
        self.sync, self.seed, self.app = {}, {}, {}
        for name, (mode, sha) in tree.items():
            kind, target = self.classify(name)
            if kind:
                group = getattr(self, kind)
                # A pack file wins over the stub at the root of the base.
                if target not in group or name.startswith(PACKS):
                    group[target] = (mode, sha, name)
        self.seed = {t: v for t, v in self.seed.items() if t not in self.sync}

    def classify(self, name):
        if name.startswith(PACKS):
            folder, _, rest = name[len(PACKS):].partition("/")
            if folder != self.pack or not rest:
                return None, None
            top, _, inner = rest.partition("/")
            if top == "base-project":
                return "app", inner
            if rest == "ARCHITECTURE.md":
                return "seed", rest
            if top == "contracts":
                return ("seed" if inner in SEED_CONTRACTS else "sync"), "specs/contracts/" + inner
            if top == "scripts":
                return "sync", "scripts/" + inner
            if rest == "common-experience.md":
                return "sync", EXPERIENCE
            if rest == "placement.json":
                return None, None
            if top == "skills" and inner.split("/")[0] in self.outside:
                return "sync", SKILLS + inner
            return "sync", name
        if any(name == s or (s.endswith("/") and name.startswith(s)) for s in SYNC):
            return "sync", name
        if any(name == s or (s.endswith("/") and name.startswith(s)) for s in SEED) \
                or name in ("scripts/init.sh", "scripts/verify.sh"):
            return "seed", name
        return None, None

    def base_path(self, target):
        """Where a project file lives in the base; also for files the base does not have yet."""
        if target in self.sync:
            return self.sync[target][2]
        prefix = PACKS + "%s/" % self.pack
        if self.pack:
            for name in self.outside:
                if target.startswith(SKILLS + name + "/"):
                    return prefix + "skills/" + target[len(SKILLS):]
            if target.startswith("specs/contracts/") and Path(target).name not in SEED_CONTRACTS:
                return prefix + "contracts/" + target[len("specs/contracts/"):]
            if target in ("scripts/init.sh", "scripts/verify.sh"):
                return prefix + target
            if target == EXPERIENCE:
                return prefix + "common-experience.md"
        kind, _ = self.classify(target)
        return target if kind == "sync" else None


# ---------------------------------------------------------------- project

class Project:
    def __init__(self, root):
        self.root = root
        path = root / CONFIG
        self.config = json.loads(path.read_text(encoding="utf-8")) if path.is_file() else None

    def save(self, **changes):
        self.config = dict(self.config or {}, **changes)
        (self.root / CONFIG).write_text(json.dumps(self.config, indent=2) + "\n", encoding="utf-8")

    def need_config(self):
        if not self.config:
            die("this project has no %s. New project: init. Project cloned from the base earlier: pull" % CONFIG)
        return self.config

    def read(self, name):
        path = self.root / name
        # A file below a symlinked folder belongs to the link's target.
        if any(p.is_symlink() for p in path.parents if self.root in p.parents):
            return None
        return read_file(path)

    def files(self):
        out = git("ls-files", "-coz", "--exclude-standard", cwd=self.root).stdout
        return [n for n in out.decode("utf-8", "surrogateescape").split("\0") if n and self.read(n)]

    def keeps(self, name):
        return any(name == k or name.startswith(k.rstrip("/") + "/") for k in (self.config or {}).get("keep_local", []))


def is_git(root):
    run = git("rev-parse", "--show-toplevel", cwd=root, check=False)
    return run.returncode == 0 and Path(text(run)).resolve() == root


def merge3(ours, old, theirs, union=False):
    """(merged bytes, conflict?)"""
    with tempfile.TemporaryDirectory() as tmp:
        names = []
        for label, data in (("project", ours), ("base before", old), ("base now", theirs)):
            names.append(str(Path(tmp) / label))
            Path(names[-1]).write_bytes(data)
        args = ["merge-file", "-p"] + (["--union"] if union else [])
        for label in ("project", "base before", "base now"):
            args += ["-L", label]
        run = git(*args, *names, cwd=tmp, check=False)
    if run.returncode < 0 or run.returncode > 127:
        return ours, True  # binary
    return run.stdout, run.returncode > 0


def unresolved(data):
    return b"\n<<<<<<< " in b"\n" + data and b"\n>>>>>>> " in data


# ---------------------------------------------------------------- init

def init(project, args):
    root = project.root
    config = project.config
    if config and (config.get("pack") or not args.pack):
        die("already set up (%s). Use pull to update" % CONFIG)
    if not config and (root / ".agents/rules/harness-core.md").is_file():
        die("this project already holds a copy of the base spec. Use pull; it finds where the copy started")
    base = Base(args.base or (config or {}).get("base") or DEFAULT_BASE,
                args.branch or (config or {}).get("branch") or "main")
    commit = (config or {}).get("commit") or base.tip
    packs = base.packs(commit)
    if args.pack and args.pack not in packs:
        die("no pack %r in the base. Available: %s" % (args.pack, ", ".join(packs)))
    if not is_git(root):
        git("init", "-q", cwd=root)
    has_code = bool(config) or any(n not in (".gitignore", "README.md", "LICENSE") for n in project.files())
    view = base.view(commit, args.pack)
    files = dict(view.seed, **view.sync)
    if not has_code:
        files = dict(view.app, **files)
    elif args.pack:
        # ARCHITECTURE describes the pack's starter app, not the code that is already here.
        stub = base.view(commit, None).seed["ARCHITECTURE.md"]
        files["ARCHITECTURE.md"] = stub
    before = base.view(commit, None) if config else None
    contents = base.contents(sha for _, sha, _ in files.values())
    if args.pack and has_code:
        example = view.seed["ARCHITECTURE.md"]
        write_file(root / WORK / "incoming/ARCHITECTURE.pack-example.md", "100644",
                   base.contents([example[1]])[example[1]])
    added, waiting = 0, []
    for name, (mode, sha, _) in sorted(files.items()):
        if name == ".gitignore":
            continue
        have, data = project.read(name), contents[sha]
        blocked = (root / name).is_dir() or any(
            p.is_symlink() or p.is_file() for p in (root / name).parents if root in p.parents)
        if have is None and not blocked:
            write_file(root / name, mode, data)
            added += 1
        elif have and have[1] == data:
            pass
        elif have and before and blob_id(have[1]) == (dict(before.seed, **before.sync).get(name) or [0, 0])[1]:
            write_file(root / name, mode, data)  # adding a pack: replaces the untouched stub
            added += 1
        elif name in view.seed and config:
            pass
        else:
            write_file(root / WORK / "incoming" / name, mode, data)
            waiting.append(name)
    ignore = root / ".gitignore"
    lines = ignore.read_text(encoding="utf-8").splitlines() if ignore.is_file() else []
    if not has_code and ".gitignore" in view.app:
        sha = view.app[".gitignore"][1]
        lines += [l for l in contents[sha].decode("utf-8").splitlines() if not l or l not in lines]
    missing = [l for l in IGNORE if l not in lines]
    if missing:
        lines += ["", "# Base spec"] + missing
    ignore.write_text("\n".join(lines).strip("\n") + "\n", encoding="utf-8")
    project.save(base=base.url, branch=base.branch, commit=commit, pack=args.pack,
                 keep_local=(config or {}).get("keep_local", []))
    print("base spec %s added: %d files, pack %s" % (commit[:7], added, args.pack or "none"))
    if waiting:
        print("NOT overwritten, because the project has its own version. The base version is in %s/incoming/:"
              % WORK)
        print("\n".join("  " + n for n in waiting))
    if has_code and args.pack:
        print("ARCHITECTURE.md is a stub: write it from the existing code (the pack's own is in %s/incoming/ "
              "as an example)" % WORK)
    if not args.pack:
        print("No tech pack: ARCHITECTURE.md, specs/contracts/ and scripts/verify.sh are stubs. "
              "Available packs: %s" % ", ".join(packs))
    return 2 if waiting else 0


# ---------------------------------------------------------------- status

def differences(project, view):
    """Synced files the project changed: {name: "modified" | "deleted"}."""
    out = {}
    for name, (mode, sha, _) in view.sync.items():
        have = project.read(name)
        if have is None:
            out[name] = "deleted"
        elif blob_id(have[1]) != sha:
            out[name] = "modified"
    return out


def unknown(project, view):
    """New skills and new files that the base does not have."""
    known = set(view.sync) | set(view.seed)
    skills, files = set(), []
    for name in project.files():
        if name in known or not name.startswith(WATCH) or project.keeps(name):
            continue
        if name.startswith(PACKS):
            match = re.match(re.escape(PACKS) + re.escape(view.pack or "-") + r"/skills/([^/]+)/", name)
            if match and not any(k.startswith(match.group(0)) for k in known):
                skills.add(match.group(0).rstrip("/"))
            elif match:
                files.append(name)
        elif name.startswith(SKILLS):
            folder = name[len(SKILLS):].split("/")[0]
            if folder.startswith("feature-"):
                continue
            if any(k.startswith(SKILLS + folder + "/") for k in known):
                files.append(name)
            else:
                skills.add(SKILLS + folder)
        else:
            files.append(name)
    return sorted(skills), files


def leftovers(project, view):
    """Files of the old clone layout that a project no longer needs."""
    return [n for n in project.files()
            if n.startswith(PACKS) and n not in view.sync and n in project_tree(view)]


def project_tree(view):
    if not hasattr(view, "_tree"):
        view._tree = view.base.tree(view.commit)
    return view._tree


def skill_source(project, folder):
    lock = project.root / "skills-lock.json"
    if lock.is_file():
        try:
            entry = json.loads(lock.read_text(encoding="utf-8")).get("skills", {}).get(Path(folder).name)
            return (entry or {}).get("source", "")
        except (ValueError, AttributeError):
            pass
    return ""


def status(project, args):
    config = project.need_config()
    base = Base(config["base"], config["branch"])
    view = base.view(config["commit"], config["pack"])
    print("base %s, project at %s, pack %s" % (base.tip[:7], config["commit"][:7], config["pack"] or "none"))
    if base.tip != config["commit"]:
        now = base.view(base.tip, config["pack"])
        touched = [n for n in set(view.sync) | set(now.sync)
                   if (view.sync.get(n) or [0, 0])[1] != (now.sync.get(n) or [0, 0])[1]]
        log = text(git("log", "--format=  %h %s", "%s..%s" % (config["commit"], base.tip), cwd=base.home))
        print("\nNew in the base (%d files for this project). Run pull:\n%s" % (len(touched), log))
    else:
        print("\nUp to date with the base.")
    changed = differences(project, view)
    kept = [n for n in changed if project.keeps(n)]
    shown = {n: k for n, k in changed.items() if n not in kept}
    if shown:
        print("\nChanged in this project. Send with push, or mark with keep:")
        print("\n".join("  %-9s %s" % (kind, name) for name, kind in sorted(shown.items())))
    clash = [n for n, kind in changed.items() if kind == "modified" and unresolved(project.read(n)[1])]
    if clash:
        print("\nConflict markers left from a pull. Resolve these first:\n%s" % "\n".join("  " + n for n in sorted(clash)))
    skills, files = unknown(project, view)
    if skills:
        print("\nNew skills, not placed yet. Run skill NAME --pack | --core | --local:")
        for folder in skills:
            source = skill_source(project, folder)
            print("  %s%s" % (folder, "   (from %s)" % source if source else ""))
    if files:
        print("\nNew files in shared folders:")
        print("\n".join("  " + n for n in files))
    if kept:
        print("\n%d local difference(s) kept on purpose." % len(kept))
    extra = leftovers(project, view)
    if extra:
        print("\n%d files of the old clone layout are not needed (other packs, base-project). "
              "pull --prune removes the untouched ones." % len(extra))
    return 0


# ---------------------------------------------------------------- pull

def find_start(project, base):
    """Which base commit an unregistered project was copied from: (commit, pack, share of equal files)."""
    history = set(text(git("rev-list", "--all", cwd=project.root, check=False)).split())
    commits = text(git("rev-list", base.ref, cwd=base.home)).split()
    have = {}
    for name in project.files():
        have[name] = blob_id(project.read(name)[1])
    shared = [c for c in commits if c in history][:1]
    best = None
    for commit in shared or commits:
        view = base.view(commit, None)
        core = sum(have.get(n) == v[1] for n, v in view.sync.items()) / max(len(view.sync), 1)
        # The files a pack copies out of its folder tell which pack is in use.
        packs = [(sum(have.get(n) == v[1] for n, v in base.view(commit, pack).sync.items()
                      if v[2].startswith(PACKS) and not n.startswith(PACKS)), pack) for pack in base.packs(commit)]
        equal, pack = max(packs, default=(0, None))
        if best is None or (core, equal) > best[:2]:
            best = (core, equal, commit, pack if equal else None)
    return (best[2], best[3], best[0]) if best else (None, None, 0)


def renames(base, old, new):
    """{old project path: new project path} for files the base renamed."""
    out = git("diff", "--name-status", "-z", "-M50%", "--diff-filter=R", old.commit, new.commit, cwd=base.home).stdout
    parts = out.decode("utf-8", "surrogateescape").split("\0")
    source = {v[2]: n for n, v in old.sync.items()}
    target = {v[2]: n for n, v in new.sync.items()}
    pairs = zip(parts[1::3], parts[2::3])
    return {source[a]: target[b] for a, b in pairs if a in source and b in target and source[a] != target[b]}


def pull(project, args):
    root = project.root
    config = project.config
    if not is_git(root):
        die("not the root of a git repository")
    if text(git("status", "--porcelain", cwd=root)):
        die("the working tree has uncommitted changes. Commit them first, so that the pull can be undone")
    base = Base(args.base or (config or {}).get("base") or DEFAULT_BASE,
                args.branch or (config or {}).get("branch") or "main")
    if not config:
        if not args.start:
            commit, pack, share = find_start(project, base)
            if not commit or share < 0.2:
                die("could not tell which base version this project started from. Pass --from SHA", 3)
            print("This project was not registered. It looks like base %s, pack %s (%d%% of the files are equal):"
                  % (commit[:7], pack or "none", share * 100))
            print(text(git("log", "-1", "--format=  %h %ad %s", "--date=short", commit, cwd=base.home)))
            print("If that is right: pull --from %s%s" % (commit[:12], " --pack " + pack if pack else ""))
            return 3
        commit = base.resolve(args.start) or die("no commit %s in the base" % args.start)
        config = {"base": base.url, "branch": base.branch, "commit": commit, "pack": args.pack, "keep_local": []}
        if args.pack and args.pack not in base.packs(commit):
            die("pack %s did not exist in %s" % (args.pack, commit[:7]))
    old, new = base.view(config["commit"], config["pack"]), base.view(base.tip, config["pack"])
    if config["pack"] and config["pack"] not in base.packs(base.tip):
        die("the base no longer has pack %s" % config["pack"])
    if old.commit == new.commit and project.config and not args.prune:
        print("already up to date")
        return 0

    branch = "base-spec/pull-%s-%s" % (datetime.date.today().isoformat(), base.tip[:7])
    git("switch", "-q", "-c", branch, cwd=root)
    work = root / WORK
    shutil.rmtree(work, ignore_errors=True)
    data = base.contents([v[1] for v in old.sync.values()] + [v[1] for v in new.sync.values()])
    report = {k: [] for k in ("updated", "added", "removed", "merged", "CONFLICT", "TO PORT", "skipped")}
    moved = renames(base, old, new)
    came_from = {}
    for a, b in moved.items():
        came_from.setdefault(b, a)

    # Removals first: a file or link may have to make room for a folder.
    for name in sorted(set(old.sync) - set(new.sync)):
        have = project.read(name)
        if name in moved or have is None:
            continue
        original = data[old.sync[name][1]]
        if have[1] == original:
            report["removed"].append(name)
        else:
            write_file(work / "port" / name, "100644", have[1])
            diff = git("diff", "--no-index", "--no-color", "--", *two_files(work, original, have[1]),
                       cwd=root, check=False).stdout
            write_file(work / "port" / (name + ".diff"), "100644", diff)
            shutil.rmtree(work / "tmp", ignore_errors=True)
            report["TO PORT"].append("%s: the base removed or split it, and you had changed it" % name)
        delete_file(root, name)

    for name in sorted(set(old.sync) | set(new.sync)):
        source = came_from.get(name) if name not in old.sync else name
        before = old.sync.get(source) if source else None
        after = new.sync.get(name)
        if after is None:
            continue
        if before and before[:2] == after[:2] and source == name:
            continue
        have = project.read(source) if source else project.read(name)
        label = name if source in (None, name) else "%s (was %s)" % (name, source)
        if source != name and source and project.read(name):
            have, before, label = project.read(name), None, name
        if have is None:
            if before:
                report["skipped"].append(label + ": you deleted it")
                continue
            if (root / name).is_dir() or any(p.is_symlink() or p.is_file() for p in (root / name).parents
                                             if root in p.parents):
                write_file(work / "incoming" / name, after[0], data[after[1]])
                report["CONFLICT"].append(label + ": something else is in its place; see %s/incoming" % WORK)
                continue
            write_file(root / name, after[0], data[after[1]])
            report["added"].append(label)
            continue
        ours, theirs = have[1], data[after[1]]
        original = data[before[1]] if before else b""
        if ours == theirs:
            result, clash, group = theirs, False, None
        elif before and ours == original:
            result, clash, group = theirs, False, "updated"
        elif "120000" in (have[0], after[0]):
            result, clash, group = ours, True, "CONFLICT"
        else:
            result, clash = merge3(ours, original, theirs, union=name == EXPERIENCE)
            group = "CONFLICT" if clash else "merged"
        if source and source != name and project.read(source):
            delete_file(root, source)
        write_file(root / name, after[0] if not (clash and have[0] == "120000") else have[0], result)
        if group:
            report[group].append(label)
        elif source and source != name:
            report["updated"].append(label)

    if args.prune:
        tree, count = base.tree(old.commit), 0
        for name in project.files():
            if name.startswith(PACKS) and name not in new.sync and name in tree \
                    and blob_id(project.read(name)[1]) == tree[name][1]:
                delete_file(root, name)
                count += 1
        report["removed"].append("%d unused files of the old clone layout" % count)
    ignore = root / ".gitignore"
    lines = ignore.read_text(encoding="utf-8").splitlines() if ignore.is_file() else []
    if WORK + "/" not in lines:
        ignore.write_text("\n".join(lines + ["", "# Base spec", WORK + "/"]).lstrip("\n") + "\n", encoding="utf-8")
    project.save(**dict(config, commit=new.commit))
    print("merged base %s..%s on branch %s. Nothing is committed yet" % (old.commit[:7], new.commit[:7], branch))
    for group, names in report.items():
        if names:
            print("\n%s (%d):" % (group, len(names)))
            print("\n".join("  " + n for n in names))
    if report["TO PORT"]:
        print("\nYour old versions and diffs are in %s/port/. Move what still matters to the new files." % WORK)
    return 2 if report["CONFLICT"] or report["TO PORT"] else 0


def two_files(work, a, b):
    write_file(work / "tmp/base", "100644", a)
    write_file(work / "tmp/project", "100644", b)
    return str(work / "tmp/base"), str(work / "tmp/project")


# ---------------------------------------------------------------- push

def skill(project, args):
    config = project.need_config()
    folder = next((f for f in (SKILLS + args.name, PACKS + "%s/skills/%s" % (config["pack"], args.name))
                   if (project.root / f / "SKILL.md").is_file()), None)
    if not folder:
        die("no skill %s in this project" % args.name)
    if args.name.startswith("feature-"):
        die("feature-* skills always stay in the project")
    if args.local:
        project.save(keep_local=sorted(set(config.get("keep_local", [])) | {folder}))
        print("%s stays in this project" % folder)
        return 0
    if args.core:
        if folder.startswith(PACKS):
            die("%s sits in the pack folder; move it to %s first" % (args.name, SKILLS))
        print("push it with: push --message ... %s" % folder)
        return 0
    if not config["pack"]:
        die("this project uses no pack")
    target = folder if args.outside else PACKS + "%s/skills/%s" % (config["pack"], args.name)
    if args.outside:
        waiting = sorted(set(config.get("outside", [])) | {args.name})
        project.save(outside=waiting)
    elif folder != target:
        (project.root / target).parent.mkdir(parents=True, exist_ok=True)
        shutil.move(str(project.root / folder), str(project.root / target))
        print("moved to %s" % target)
    index = PACKS + "%s/SKILL.md" % config["pack"]
    if "`%s`" % args.name not in (project.root / index).read_text(encoding="utf-8"):
        print("add a row for `%s` to the skill table in %s, or agents will not find it" % (args.name, index))
    print("push it with: push --message ... %s %s" % (target, index))
    return 0


def push(project, args):
    config = project.need_config()
    base = Base(config["base"], config["branch"])
    now, old = base.view(base.tip, config["pack"]), base.view(config["commit"], config["pack"])
    now.outside = sorted(set(now.outside) | set(config.get("outside", [])))
    content = Path(args.content).resolve() if args.content else None
    names = []
    for arg in args.files:
        arg = Path(arg).as_posix().rstrip("/")
        inside = [n for n in project.files() if n == arg or n.startswith(arg + "/")]
        gone = [n for n in old.sync if (n == arg or n.startswith(arg + "/")) and project.read(n) is None]
        if not inside + gone:
            die("no such file: %s" % arg)
        names += inside + gone
    names = sorted(set(names))
    plan, stale = [], []
    for name in names:
        target = now.base_path(name)
        if not target or Path(name).name.startswith("feature-") or name.startswith(SKILLS + "feature-"):
            die("%s belongs to the project and is not shared with the base" % name)
        if (now.sync.get(name) or [0, 0])[:2] != (old.sync.get(name) or [0, 0])[:2]:
            stale.append(name)
        have = read_file(content / name) if content else None
        have = have or project.read(name)
        if have and unresolved(have[1]):
            die("%s still has conflict markers from a pull. Resolve them first" % name)
        plan.append((name, target, have))
    if stale:
        die("the base changed these files too. Run pull first:\n  " + "\n  ".join(stale))
    slug = re.sub(r"[^a-z0-9]+", "-", args.message.lower()).strip("-")[:40] or "update"
    branch = "from-%s/%s-%s" % (re.sub(r"[^A-Za-z0-9._-]+", "-", project.root.name),
                                datetime.date.today().isoformat(), slug)
    if base.resolve("refs/heads/" + branch):
        die("the base already has a branch %s; use another message" % branch)
    with tempfile.TemporaryDirectory() as tmp:
        tree = Path(tmp) / "base"
        git("worktree", "add", "-q", "-b", branch, str(tree), base.tip, cwd=base.home)
        try:
            for name, target, have in plan:
                if have is None:
                    if (tree / target).exists():
                        delete_file(tree, target)
                else:
                    write_file(tree / target, *have)
            used = [s for s in config.get("outside", [])
                    if any(t.startswith(PACKS + "%s/skills/%s/" % (config["pack"], s)) for _, t, _ in plan)]
            if used:
                path = tree / PACKS / config["pack"] / "placement.json"
                saved = json.loads(path.read_text(encoding="utf-8")) if path.is_file() else {}
                saved["outside"] = sorted(set(saved.get("outside", [])) | set(used))
                path.write_text(json.dumps(saved, indent=2) + "\n", encoding="utf-8")
            git("add", "-A", cwd=tree)
            stat = text(git("diff", "--cached", "--stat", cwd=tree))
            if stat:
                git("commit", "-q", "-m", args.message, cwd=tree)
        finally:
            git("worktree", "remove", "--force", str(tree), cwd=base.home, check=False)
    if not stat:
        git("branch", "-D", branch, cwd=base.home)
        print("nothing to push: the base already has this content")
        return 0
    print("committed to branch %s in %s\n%s" % (branch, base.home, stat))
    if args.publish:
        return send(base, branch, args.fork)
    print("Not on the remote yet. Publish with: publish %s (add --fork OWNER without write access)" % branch)
    return 0


def publish(project, args):
    config = project.need_config()
    base = Base(config["base"], config["branch"])
    if not base.resolve("refs/heads/" + args.name):
        die("no branch %s in %s" % (args.name, base.home))
    return send(base, args.name, args.fork)


def send(base, branch, fork):
    """Push a branch to the base, or to the user's fork. A fork is remembered as remote `fork`."""
    known = text(git("remote", "get-url", "fork", cwd=base.home, check=False))
    if fork:
        url = fork
        if re.fullmatch(r"[A-Za-z0-9-]+", fork):  # a GitHub user name
            url = "https://github.com/%s/%s" % (fork, normal_url(base.url).rsplit("/", 1)[-1])
        git("remote", *(("set-url",) if known else ("add",)), "fork", url, cwd=base.home)
        known = url
    remote, url = ("fork", known) if known else ("origin", base.url)
    run = git("push", "-q", "-u", remote, branch, cwd=base.home, check=False)
    if run.returncode:
        hint = "Check that the fork exists." if known else \
            "Without write access to the base, fork it on GitHub, then run: publish %s --fork YOUR-NAME" % branch
        die("could not push to %s:\n%s\nThe branch is safe in %s. %s"
            % (url, run.stderr.decode("utf-8", "replace").strip(), base.home, hint))
    print("pushed %s to %s" % (branch, url))
    home = normal_url(base.url)
    if home.startswith("https://github.com/"):
        head = "%s:%s" % (normal_url(url).split("/")[3], branch) if known else branch
        print("open a pull request: %s/compare/%s...%s?expand=1" % (home, base.branch, head))
    return 0


def keep(project, args):
    config = project.need_config()
    project.save(keep_local=sorted(set(config.get("keep_local", [])) | {Path(f).as_posix() for f in args.files}))
    print("kept in this project only: %s" % ", ".join(args.files))
    return 0


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--project", type=Path, default=Path.cwd())
    commands = parser.add_subparsers(dest="command", required=True)
    for name in ("init", "pull"):
        sub = commands.add_parser(name)
        sub.add_argument("--base", help="URL of the base spec")
        sub.add_argument("--branch", help="branch of the base spec")
        if name == "init":
            sub.add_argument("pack", nargs="?")
        else:
            sub.add_argument("--from", dest="start", metavar="SHA", help="base commit the project started from")
            sub.add_argument("--pack")
            sub.add_argument("--prune", action="store_true", help="remove unused files of the old clone layout")
    commands.add_parser("status")
    sub = commands.add_parser("push")
    sub.add_argument("files", nargs="+")
    sub.add_argument("--message", required=True)
    sub.add_argument("--content", metavar="DIR", help="take files from DIR/<project path> when they exist there")
    sub.add_argument("--publish", action="store_true", help="also push the branch to the remote")
    sub.add_argument("--fork", metavar="OWNER", help="with --publish: your GitHub name, or the URL of your fork")
    sub = commands.add_parser("publish")
    sub.add_argument("name", metavar="BRANCH")
    sub.add_argument("--fork", metavar="OWNER", help="your GitHub name, or the URL of your fork")
    sub = commands.add_parser("skill")
    sub.add_argument("name")
    where = sub.add_mutually_exclusive_group(required=True)
    for flag in ("--pack", "--core", "--local"):
        where.add_argument(flag, action="store_true")
    sub.add_argument("--outside", action="store_true", help="with --pack: keep it in .agents/skills/")
    sub = commands.add_parser("keep")
    sub.add_argument("files", nargs="+")
    args = parser.parse_args(argv)
    project = Project(args.project.resolve())
    return globals()[args.command](project, args)


if __name__ == "__main__":
    sys.exit(main())
