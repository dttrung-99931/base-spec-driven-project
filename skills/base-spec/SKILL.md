---
name: base-spec
description: >
  Set up the base spec-driven workflow in a project and keep project and base
  in sync. /base-spec init [pack] adds it to a new or existing repo; status
  shows what differs; pull merges the newest base; push sends workflow
  improvements from the project back to the base. Use when the user says
  /base-spec, or asks to add, update, sync, or contribute back the base spec.
---

# Base spec

The base is a git repo with the shared workflow: skills, rules, templates, checks, and tech packs. Each project holds its own copy, so it can be tuned there. This skill copies it in and moves improvements both ways.

```
/base-spec init [pack]   # add the workflow to this project
/base-spec status        # what differs
/base-spec pull          # base → project
/base-spec push          # project → base
```

The script does all file work. Never copy, merge, or delete these files by hand. Below, `base_spec.py` means `python3 <this skill's folder>/scripts/base_spec.py`, run from the project root. `base_spec.py -h` lists every option. Exit codes: 0 done, 1 failed, 2 something needs merging, 3 needs an answer from the user.

The base clone is `~/.base-spec` (`$BASE_SPEC_HOME`). The first run creates it. The project records its base commit and pack in `.base-spec.json`; commit that file.

## Who owns what

| Shared, synced both ways | The project's own, never synced |
| --- | --- |
| `.agents/` rules, references, workflow skills; `.claude/`, `.cursor/` links and hooks | `.agents/skills/feature-*` |
| `AGENTS.md`, `CLAUDE.md`, `docs/WORKFLOW.md` | `README.md`, `ARCHITECTURE.md`, app code |
| `specs/**/_template/`, `design/` docs | `specs/features/*`, `specs/plans/NNN-*`, todo files |
| `scripts/check_specs.py`, `scripts/hooks/` | `specs/contracts/domain-invariants.md` |
| From the pack: `specs/contracts/*`, `scripts/init.sh`, `scripts/verify.sh`, `specs/features/common-experience.md`, pack skills | |

## init

1. Pack: use the one the user named. Otherwise look at the code (`pubspec.yaml`, `package.json`, …), list the packs with their stack, and ask. No pack fits: run `init` without one and say that `/implement` needs a filled-in `ARCHITECTURE.md`, `specs/contracts/`, and `scripts/verify.sh` first; `/base-spec init <pack>` can add a pack later.
2. Run `base_spec.py init <pack>`. In an empty folder it also copies the pack's starter app. In a repo with code it does not, and it overwrites nothing.
3. **Exit 2:** the project already had some of the files. For each one in `.base-spec/incoming/`, show the user what the two versions say and propose a merge. Usually the project's own rules stay, below the base content. Write it after they agree.
4. **Existing code:** `ARCHITECTURE.md` is a stub. Draft it from the real code (stack, layers, folder map, commands), with the pack's example in `.base-spec/incoming/` as the shape. Check that the pack's `scripts/verify.sh` and contracts fit this repo and list what does not. The user reviews all of it.
5. Run `bash scripts/init.sh` and `bash scripts/verify.sh`, and report the result. Do not commit unless asked.
6. Next step: `/mirror-feature` for a feature that already exists, `/spec-feature` for a new one.

## status

Run it and summarize: is the base ahead, what did the project change, which skills are new. For new skills, go to **New skills**. Change nothing.

## pull

1. The working tree must be clean. If not, ask the user to commit first; do not stash or commit for them.
2. Run `base_spec.py pull`. It works on a new branch and commits nothing.
3. **Exit 3:** the project was copied from the base before it had `.base-spec.json`. Show the user the commit and pack it found, with the percentage. After they confirm, run the command it printed. If `status` or the output mentions the old clone layout, offer `--prune`, which removes untouched files of other packs and `base-project`.
4. **CONFLICT:** open each file, explain in one or two lines what each side wants, propose a result, and write it after the user agrees. Leave no `<<<<<<<` markers.
5. **TO PORT:** the base removed, renamed, or split a file that the project had changed. Read the `.diff` in `.base-spec/port/`, find where that rule lives now, and propose the edit there. Say so when it is no longer needed.
6. Check: `python3 scripts/check_specs.py`, `python3 -m unittest discover -s scripts/tests`, and `bash scripts/verify.sh`.
7. Report what changed for the user's daily work (renamed commands, new steps), not a file list. Ask before you commit. Do not merge the branch unless asked.

## push

Only improvements that help other projects go to the base.

1. Run `base_spec.py status`. The base must not be ahead for the files you send; if it is, pull first.
2. Read the diff of every changed file and sort each change:
   - **General:** any project gains from it.
   - **Pack:** any project on this stack gains from it. The script maps contracts, `verify.sh`, and pack skills to the pack by itself.
   - **Project only:** names, business rules, paths, or choices of this product.
   Also read `specs/features/common-experience.md`: propose only lessons that hold without knowing this product.
3. Show the user the list with your proposal and let them choose. Offer `base_spec.py keep FILE` for differences that should stay local.
4. A file that mixes general and project-only changes: write the general version to `.base-spec/ready/<same path>` and pass `--content .base-spec/ready`. The project file stays as it is.
5. **Check for leaks before you send:** customer or product names, internal URLs, credentials, private business rules. The base may be public. Leave them out, and tell the user what you left out.
6. Run `base_spec.py push --message "<what and why>" FILE...`. It commits to a new branch in the base clone. Show the user the diff stat.
7. The branch is only on this machine. Ask before publishing it, then run `base_spec.py publish <branch>`.
   - **The user cannot write to the base** (most contributors): ask for their GitHub name, make sure they have a fork (`gh repo fork <base> --clone=false`, or the Fork button), and add `--fork <name>`. The fork is remembered.
   - It prints a link that opens the pull request. Offer to open it, or to create it with `gh pr create` after they agree. Never push to the base's main branch.

## New skills

`status` lists skills that the base does not know. Never send one without asking. Read its `SKILL.md`, propose a place, and let the user decide:

| Place | When | Command |
| --- | --- | --- |
| Tech pack | Useful on this stack only | `skill NAME --pack` |
| Tech pack, but agents should trigger it on their own | Same, and it must work without the pack naming it | `skill NAME --pack --outside` |
| Core workflow | Useful on every stack | `skill NAME --core` |
| This project | Specific to the product | `skill NAME --local` |

`--pack` moves the skill into the pack folder of the project. Add its row to the skill table in the pack's `SKILL.md`, or agents will not find it, then push both. For a skill that came from somewhere else, show the user its source and license first, and record the source in the pack's `MANIFEST.md`.

## Do not

- Edit files in `~/.base-spec`, or push to its main branch
- Send `specs/features/*`, plans, or app code to the base
- Resolve a conflict without showing it to the user
