---
description: Spec-driven harness core — one task at a time, human-owned boundaries, no unverified claims.
alwaysApply: true
---

# Harness core

1. **One task `in_progress` at a time:** One task from an active `tasks_tracking.json` (or one enhance checkbox). Finish, verify, record proof before the next. `/implement` runs all tasks one after another and reports once at the end. `/implement one` runs a single task and reports.
2. **Human-owned:** Do not edit `ARCHITECTURE.md`, `specs/contracts/*`, or an **approved** living/plan `SPEC.md` / `IMPLEMENTATION.md` unless the user explicitly instructs. A finished-plan `todo-adjustments.md` ask (adjust prompt) and a `/quick-fix` checkbox that changes product behavior count as that instruction: show the change, then implement (`/quick-fix` edits the SPEC directly, an adjustment goes through a `SPEC-DELTA`). Draft SPEC may be rewritten via `/spec-feature draft|respec`. Draft IMPLEMENTATION via `/plan-feature` or `/plan-change` path|respec. A plan never edits the feature SPEC while building: approved changes live in its `SPEC-DELTA.md`, and `scripts/check_specs.py --merge` applies them when every task is closed. Any other AC change is a proposed delta and a `blocked` task. QC fail-fix does not rewrite an approved SPEC. Never change an AC to match the code.
3. **Minimal diff:** Only files required for the active task. No drive-by refactors or new packages without asking.
4. **No unverified claims:** The agent that builds a plan task may mark it at most `"implemented"`, when `scripts/verify.sh` is green and required proofs are Read (`/test-proof`). `"verified"` needs a `/verify-implementation` pass from a separate evaluator for every AC the task cites. When the user set `verify_implementation: false` in the plan's IMPLEMENTATION, that check is skipped, tasks end at `implemented`, and the report says **not independently verified**. Only the user changes that field. See [definition-of-done.md](specs/contracts/definition-of-done.md). `scripts/check_specs.py` enforces both.
5. **Change log:** After a finished unit of work that affects a feature, append to that feature pack’s `change-log.json` (beside its `SPEC.md`; flat `specs/features/<feature>/` or grouped `specs/features/<group>/<feature>/`). Choose `type` by **intent**, not only by skill:
   - `feature-impl` — `/implement` shipping a feature plan
   - `update` — `/implement` shipping a change plan, **or** an enhance / desired-new-behavior item from `/quick-fix` (or a direct prompt enhance)
   - `bugfix` — correcting broken/incorrect behavior via `/quick-fix`, QC fail-fix, or a direct prompt bug fix
   `plan` is the plan slug for planned work, else `null`. Append-only except the last entry may be edited in the same session that appended it. A common change that touches no feature skips the log.
6. **Follow-ups to `todo.md`:** Open decisions and deferred work found while implementing go in the feature pack's `todo.md` as `- [ ]` bullets (create the file if missing), not only in chat or `experience.md`. Tick a bullet only when it is done and verified. Up to four sections, keeping only those with content: **Notes for SPEC** and **Notes for IMPLEMENTATION** (written before those docs exist), **Open decisions** (questions, deferred work), and **Scale system** (how the feature grows later: current state, steps, trigger for each). Start from `specs/features/_template/todo.md`. The file may exist before the pack has a `SPEC.md`, to hold notes for a feature that is not specified yet.
7. **Cross-feature follow-ups:** `/implement` records what a feature mocks or lacks because another feature is not built in `specs/features/todo-cross-feature.md` (one section per trigger feature). When the trigger feature finishes, it moves its entries into each dependent plan's `todo-adjustments.md`, tells the user briefly, and offers to adjust. `/spec-feature`, `/quick-fix`, and QC do not read or write that file.
8. **Bug found mid-plan:** Do not fix it by default. Add it as an unchecked item to `specs/fixes-and-enhancements/<feature>/todo.md` of the feature that has the bug (`todo-common.md` if shared), and put a one-line mention in the plan's `progress.md`. Fix it now only when it blocks the active task: minimal fix, `bugfix` entry in that feature's `change-log.json`, remove or tick the todo item, and run the coupled regression if the fix touches shared or other-feature code.

## Flow router

| Intent | Skill |
| --- | --- |
| New work from raw intent | `/spec-feature` → approve SPEC → `/plan-feature` → approve IMPLEMENTATION → `/implement` |
| Document a feature already in the app | `/mirror-feature` → approve SPEC → approve IMPLEMENTATION, done. `with-tests` adds a test plan for `/implement` |
| Change to an existing feature, or repo work | `/plan-change` → approve `SPEC-DELTA.md` + IMPLEMENTATION → `/implement` |
| QC IT flows from SPEC only | `/gen-test-flows` (also called by the plan skills) |
| Bug / enhance checkbox list | `/quick-fix` |
| Verify + screenshot proof | `/test-proof` |
| Independent grading of every AC in a built plan | `/verify-implementation` (called by `/implement` and by an adjustment; off when `verify_implementation: false`) |
| UI design + feature design notes (first step, standalone) | `/ui-design` → human approves the design → `/ui-design update-prd` → SPEC later |
| Test the user's manual / IDE edits (uncommitted) | `/test-manual-changes` |
| Unattended run: do the task list alone with proofs, keep Mac awake, sleep Mac when finished | `/autowork [tasks \| @file \| /skill args]` |
| Full feature/flow QC test&fix | `/qc-test` (flows via `/gen-test-flows`; history under `qc_test/`) |

**Current truth is `specs/features/`.** `specs/plans/` says what was asked and when. Never read a finished plan, its `SPEC-DELTA`, or a `SPEC-NEXT.md` to learn what a feature does now.

Living feature overview: the pack folder that contains `SPEC.md` (`specs/features/<name>/` or `specs/features/<group>/<name>/`). QC campaigns mirror the pack (`qc_test/<name>/` or `qc_test/<group>/<name>/`; see `qc_test/README.md` — load only for `/qc-test`). Ignore `specs/_old/`. Human guide: [docs/WORKFLOW.md](docs/WORKFLOW.md). Index: [AGENTS.md](AGENTS.md). First-init tech packs: [README.md](README.md).
