---
name: implement
description: >
  Build an approved plan from /plan-feature, /plan-change, or /mirror-feature
  with-tests: test first, one task at a time, then /verify-implementation, then
  merge the spec delta into the feature SPEC. Modes: [slug] for all tasks, one
  [slug] for the next task only. Also follow it when the user asks to adjust a
  finished plan. Explicit invocation.
disable-model-invocation: true
---

# Implement

Build an approved plan. The same loop serves every kind of plan.

```
/implement                 # the active plan, all tasks, one report at the end
/implement NNN-slug        # that plan
/implement one [NNN-slug]  # the next task only, then report and stop
```

It ends with `/verify-implementation`, unless the plan turned that off, and then merges the plan's spec delta.

## Stack gate

If [ARCHITECTURE.md](../../../ARCHITECTURE.md) (or `scripts/verify.sh` / stack contracts) still says **not configured**, **stop**. Tell the user to `/use-tech-spec-pack <pack-id>` (see [README.md](../../../README.md)). Do not invent a stack.

## By plan type

| | `feature` | `change` | `mirror` |
| --- | --- | --- | --- |
| Made by | `/plan-feature` | `/plan-change` | `/mirror-feature … with-tests` |
| Approved document | Feature SPEC + IMPLEMENTATION | Plan IMPLEMENTATION, which covers `SPEC-DELTA.md` | Feature SPEC + IMPLEMENTATION |
| Built against | Feature SPEC | `SPEC-NEXT.md`, or the feature SPEC when there is no delta | Feature SPEC |
| Work | New code and tests | Changed code and tests | **Tests only** |
| `change-log.json` type | `feature-impl` | `update` | `update` (tests in `impl_impact`) |

A change plan with no feature (repo task) has `REQUEST.md` as its `spec_path`, cites no AC, and writes no change log. Do not create a feature pack for it.

### Mirror plans: lock the behavior that exists

The code is already there, so tests must pass from the start.

- **Prove each test is real.** Break the behavior it covers in the app source, see the test fail, then restore the file and see it pass. Copy the file aside first and compare after; the app source must end byte-for-byte the same. Record it in `red`: `n/a: mirrors existing behavior; removed <what> → <failing line>`.
- **A test fails on the untouched code.** Decide why. The test is wrong: fix the test. The SPEC describes the app wrongly: set the task `blocked` and ask the user to correct the SPEC. The app has a real bug: add it to `specs/fixes-and-enhancements/<feature>/todo.md`, set the task `blocked`, and do **not** fix it.
- **App source stays unchanged.** The only exception is a test id or key that a test cannot do without. It must not change behavior, and the report lists each one.

## Steps

`/implement` loops over every runnable task. `/implement one` runs the loop body (step 5) once, for the next runnable task only. They differ only in when they report. Follow harness-core + session-startup loading rules:

1. **Find the plan.** Use the slug when given. Otherwise take the plan with an `in_progress` task, else the latest with runnable `todo`s whose documents are approved. If two plans qualify, ask which one. Always read `tasks_tracking.json` from disk. Its `type` is `feature`, `change`, or `mirror`; when missing (older plans), an `implementation_path` under `specs/features/` means `feature`, else `change`. See **By plan type**.
2. Load living feature knowledge for affected features **only if** not already loaded this session.
3. **Start:** `python3 scripts/check_specs.py --start NNN-slug`. It refuses when a document is not approved: stop and ask the user. It snapshots the ACs and prints **which SPEC to build against**: the feature SPEC, or `SPEC-NEXT.md` (feature SPEC + approved delta) when the plan has an open `SPEC-DELTA`. When it lists other SPEC sections to edit, edit them in `SPEC-NEXT.md` as the delta says; leave its ACs alone. Below, **the SPEC** means that file. Running it again later is safe. Older plans (no `schema_version: 2`) skip this step and check `status:` with `grep -m1 '^status:'` on both documents.
4. Before the loop, load each skill under that IMPLEMENTATION **Guidance skills** if it is not already loaded this session. Apply them inside the approved SPEC, **Non-Goals**, and contracts. Do not load that list again on later tasks. If the section is absent, do not invent a list. If a task needs a skill that is not listed, write **Proposed implementation delta** in `progress.md`, set the task `blocked`, and stop. Do not load it silently.
5. **Loop** (one task at a time, never two in parallel):
   1. Select next task (`in_progress`, else first `todo` whose `depends_on` are all `implemented` or `verified`). If none remain, exit the loop.
   2. Set that task to `in_progress`.
   3. Re-read the task's ACs and Out-of-Scope in the SPEC, and IMPLEMENTATION **Non-Goals**, **Exit criteria**, and **Test plan** so verification matches the plan.
   4. **Test first (tier ≥ 1).** Write the test for this task (§8.1–8.2, or §8.3 for a journey), run it, and confirm it fails because the behavior is missing. A compile error is not that failure: add the smallest stub so the assertion itself fails. Record the failing line in the task's `red`. When a test cannot fail first (it locks behavior that exists, or a journey over tasks already built), write `n/a: <reason>`. Implement integration from **§8.3 QC flows only** — do not invent a parallel thin one-action IT list. Assert **UI + model**; include **intercept** when listed.
   5. Implement only files required for that task until the test is green. Do not change the test to match the code.
   6. Run verification via the **test-proof** skill / `scripts/verify.sh` (and the pack’s test command for the task’s tier when above the gate). Capture proofs when `requires_screenshot`. Re-run **§7 Affected features** suites when this task may affect them, and only those: never a whole app's e2e/Playwright suite or suites of unrelated features. If an unrelated suite fails, add a `todo.md` bullet and leave its tests, proofs and todo untouched. For journey ITs: see [Integration journeys](../../../specs/contracts/test-tiers.md#integration-journeys).
   7. When the build part of the [definition-of-done](../../../specs/contracts/definition-of-done.md) holds, set `implemented` with `test_refs`, `red`, `proof`, and `notes`. Never set `verified` here. Do not weaken asserts to greenwash.
   8. When a feature is affected, append an entry to its `change-log.json`, with `type` from **By plan type** (`plan` = plan slug, `tier` from the task). Same-session edits of that unfinished entry use the last-entry mutability rule.
   9. Append `progress.md`. In an `/autowork` run, or when the user asked for commits, make the checkpoint commit (`.agents/references/git-checkpoint.md`). In a full run, do not report; go straight to the next task. In `/implement one`, stop here: summarize the task and name the next one.
   10. If the task ends `blocked`, **stop the loop**. A full run continues with step 6 for the tasks already built, then reports; `/implement one` reports.
6. **Independent check.** Skip this step when the IMPLEMENTATION frontmatter has `verify_implementation: false` (tasks then stay `implemented`) or when no task cites an AC (tasks then become `verified` on the gate alone). Never change that field yourself. Otherwise, when the loop ends with no runnable todos left (in `/implement one`, only when that task was the last), run [`/verify-implementation NNN-slug`](../verify-implementation/SKILL.md). Its verdicts move tasks from `implemented` to `verified`, or send them back for a fix, up to 3 rounds. Do this also when the loop stopped on `blocked`: it grades the ACs whose tasks are built.
7. **Close the plan.** A task is **closed** when it is `verified`, or `implemented` in a plan with `verify_implementation: false`.
   1. Every task closed: run `python3 scripts/check_specs.py --merge NNN-slug`. It merges `SPEC-NEXT.md` into the feature SPEC, bumps `version`, marks the delta merged, and deletes `SPEC-NEXT.md`. With no open delta it does nothing. If it reports a conflict, stop and show the user both versions; do not merge by hand.
   2. Any task still `blocked`: do **not** merge. The feature SPEC keeps describing what exists. Say so in the report.
   3. Run **Merge into feature knowledge**, then, when every task is closed, **Cross-feature close-out**.
   4. If `todo-adjustments.md` is missing in the plan folder, copy it from [the template](../../../specs/plans/_template/todo-adjustments.md). Do not overwrite an existing one.
   5. Give **one** report: tasks closed and any still `blocked`; the verdict per AC and the number of rounds (or **not independently verified** when the check was off); the SPEC version merged and the ACs it changed (`python3 scripts/check_specs.py --delta NNN-slug` for a feature plan whose ACs changed); decisions you made; and the path of `todo-adjustments.md`. Confirm the IMPLEMENTATION **Exit criteria**.

   The plan folder stays as history. Never read a finished plan to learn what a feature does now; read `specs/features/`.

When building shows that a document is wrong:

- **Small mismatch:** no AC changes meaning (wording, a path in the codebase map, an edge the ACs do not cover). Pick the more reasonable side yourself and note the choice in `progress.md`. Do not ask.
- **Big conflict:** an AC would have to mean something else and the approved delta does not say so, it breaks `specs/contracts/`, or you see no reasonable fix. Write **Proposed spec delta** / **Proposed implementation delta** in `progress.md`, set the task `blocked`, and ask the user. After they approve a changed `SPEC-DELTA`, run `--start NNN-slug --rebuild` and redo the other-section edits. In a feature or mirror plan the user edits and re-approves the SPEC itself. Never rewrite an AC so that it matches the code; the script rejects it.

Finished-plan **Adjustment** and a human `/quick-fix` checkbox are explicit instructions to change the docs; they are not this path.

## Adjustment

When the user asks to adjust a finished plan (no runnable `todo` or `in_progress`; this can be a later chat), read `.agents/references/adjustment.md` and follow it. The asks come from that plan's `todo-adjustments.md`, never from the chat.

## Merge into feature knowledge

For each feature the plan touched (its folder has the `SPEC.md`), after the SPEC merge:

1. **SPEC.** The script already merged the ACs and bumped `version`. For a feature plan, check that scope and notes match what shipped. Do not change an AC here; that would void its grade.
2. **IMPLEMENTATION.** Update the feature's `IMPLEMENTATION.md` from **the code as it is now**, not from the plan: entry points, components, tests, coupled parts, and an approach that changed. For a change plan, do not copy the plan's IMPLEMENTATION over it. Skip this while a `blocked` task leaves the change unfinished.
3. **Change log.** Complete the `change-log.json` entry: `spec_impact` with the new version and the ACs that changed; `impl_impact` for paths only.
4. **Experience.** Append to the feature's `experience.md` (or `common-experience.md` if cross-cutting) only a lesson that would help a future agent. Navigation and lookalike lessons go under `## Source discovery`.
5. **Feature knowledge skill** — only when every task is closed. Skip when the queue stopped with non-runnable `blocked` tasks. `<leaf>` is the folder that contains `SPEC.md`. If `.agents/skills/feature-<leaf>/SKILL.md` is missing, copy [`.agents/skill-templates/feature-<leaf>/SKILL.md`](../../skill-templates/feature-<leaf>/SKILL.md) there. Replace `<leaf>` with that slug. Fill the title, the description (feature name and pack path), and the four load paths under that pack (`<pack>`). If the skill file already exists, leave it. If two packs share the same leaf name, stop and ask. Do not create this skill on a blocked stop.

## Cross-feature close-out

Runs once when every task is closed (skip on a blocked stop, and when no feature is affected), and again after an adjustment is closed. It uses [specs/features/todo-cross-feature.md](../../../specs/features/todo-cross-feature.md): one `##` section per **trigger feature** (the slug of the feature whose implementation unblocks the work), with `- [ ]` entries. Do not read or write this file in any other mode. Skip a step that has nothing to do.

Entry format: `- [ ] **<dependent-slug>** — pack: <path>; plan: specs/plans/NNN-slug/. Now: <what is mocked or missing>. Needs from <trigger>: <what it must provide>. Touches: <SPEC section or AC>.`

1. **Resolve (this feature is a trigger).** Find the section named after this feature's leaf slug. For each entry whose "Needs" this plan delivered (when unsure, ask), append it to the dependent plan's `todo-adjustments.md` as an ask under a `### From <this feature> (YYYY-MM-DD)` heading, below the existing note comment. Keep the entry's Now / Needs / Touches text. Then delete the entry here, and delete the section when it is empty. No exact section but one that looks like this feature (for example `inventory` for `inventory-management`): ask before moving. If the dependent's plan folder is missing, leave the entry and say so.
2. **Note (this feature depends on others).** For each line in this feature's IMPLEMENTATION **Cross-feature** note that still holds after the build, add an entry under the trigger feature's section (create it if missing). Fill the dependent's pack path and this plan's folder. Skip an entry that is already there.
3. **Tell the user, briefly:** what moved into which plan (one line each) and what was noted. Say nothing when neither happened. When anything moved, ask whether to adjust that feature now. If yes, follow **Adjustment** for that plan (its `todo-adjustments.md` already holds the ask). If no, finish. The user can adjust later.

## Anti-patterns

- Do not write the code first and the test after, and do not grade your own ACs
- Do not mark `verified` without the Definition of Done and a `/verify-implementation` pass for every AC the task cites
- Do not set `verify_implementation: false`, and do not skip the check while it is `true`
- Do not edit the feature SPEC while a delta is open, and do not merge by hand
- Do not invent scope beyond the SPEC and the IMPLEMENTATION implied work
- Do not load a skill that **Guidance skills** does not name
- Do not mark a handoff green without **intercept** detail when that exit is in scope
- Do not skip the original UI queue’s one proof task. Do not set `requires_screenshot` on a small adjustment unless the change is big or the user asked for a screenshot / proof / visual check. `work_proofs` / `[need-work-proofs]` still forces proof on the original queue
- Do not parallelize tasks
- Do not read or write `todo-cross-feature.md` outside **Cross-feature close-out**. Do not move an entry into a plan folder that does not exist
- Do not overwrite an existing `.agents/skills/feature-<leaf>/SKILL.md`. Do not copy product `feature-*` skills into the base repo
