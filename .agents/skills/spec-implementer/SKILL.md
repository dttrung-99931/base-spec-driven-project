---
name: spec-implementer
description: >
  From an approved living feature SPEC.md, write living IMPLEMENTATION.md and a
  plan folder (tasks_tracking.json; calls /qc-gen-full-test-flows for
  IT; authors unit/component itself), then execute the queue: do runs all tasks and
  ends with /verify-implementation, do-one runs a single task. Modes:
  <path-to-SPEC>, do, do-one, respec <slug>. Explicit invocation after /create-spec.
disable-model-invocation: true
---

# Spec Implementer

Turn an approved **new-feature** product SPEC into a living IMPLEMENTATION and a plan queue, then execute it. Modes: `<path-to-SPEC.md>`, `do` (all tasks), `do-one` (one task), `respec` <slug>.

```
/spec-implementer specs/features/<feature>/SPEC.md   # write living IMPLEMENTATION + plan queue (no app source)
/spec-implementer do                                 # run ALL tasks one after another; one report at the end (or at the first blocked task)
/spec-implementer do-one                             # run ONE task, then report and stop
/spec-implementer respec <slug>                      # refresh IMPLEMENTATION + non-verified tasks
```

Requires explicit invocation. Product SPEC comes from **`/create-spec`**. Common changes use **`/implementer`**. Bug/enhance checklists use **enhance-and-fixbug**.

**Artifacts:** living `IMPLEMENTATION.md` + `specs/plans/NNN-slug/{tasks_tracking.json, progress.md}`. Does not use feature-plan-scaffold or CreatePlan.

## Stack gate (before implement / verify)

If [ARCHITECTURE.md](../../../ARCHITECTURE.md) (or `scripts/verify.sh` / stack contracts) still says **not configured**, **stop**. Tell the user to `/use-tech-spec-pack <pack-id>` (see [README.md](../../../README.md)). Do not invent a stack. Drafting the plan (path / respec) may proceed before a pack is plugged; `do` may not.

## Paths

| Role                     | Path                                                                                                 |
| ------------------------ | ---------------------------------------------------------------------------------------------------- |
| Product SPEC (input)     | `specs/features/<feature>/SPEC.md`                                                                   |
| Living implementation    | `specs/features/<feature>/IMPLEMENTATION.md`                                                         |
| Plan queue               | `specs/plans/NNN-slug/{tasks_tracking.json, progress.md}`                                            |
| Adjustment inbox         | `specs/plans/NNN-slug/todo-adjustments.md` (note created when the queue finishes; human writes asks) |
| Cross-feature follow-ups | `specs/features/todo-cross-feature.md` (see Cross-feature close-out)                                 |
| Shipped adjustments      | `specs/plans/NNN-slug/ADJUSTMENTS.md` (written only after an adjust that reads the inbox)            |
| Feature change log       | `specs/features/<feature>/change-log.json`                                                           |
| Templates                | `specs/plans/_template/{IMPLEMENTATION.md,tasks_tracking.json,progress.md,todo-adjustments.md}`      |
| Living feature knowledge | `specs/features/<feature>/`                                                                          |
| Proofs                   | `artifacts/proofs/<feature-id>/<task-id>/`                                                           |
| Contracts                | `specs/contracts/*`, `ARCHITECTURE.md`                                                               |

A feature pack is the folder that contains `SPEC.md`: `specs/features/<feature>/` or `specs/features/<group>/<feature>/`. The group folder has no `SPEC.md`. The leaf name is the feature slug. Flat paths in the table are the default. Resolve an existing pack by finding its `SPEC.md` (search both shapes; if two packs share the same leaf name, stop and ask). Write `IMPLEMENTATION.md`, `change-log.json`, and `experience.md` beside that `SPEC.md`.

## Session start

Apply **session-startup loading rules** (conditional).

- **On path / respec:** read approved SPEC; load affected feature packs; explore via `IMPLEMENTATION.md` then Grep.
- **On `do` / each loop item:** read SPEC + IMPLEMENTATION + plan `tasks_tracking.json`; load a feature pack only if not already loaded this session.

## Work proofs marker (`work_proofs` / `[need-work-proofs]`)

If the feature SPEC has `work_proofs: true`, or the user marks `[need-work-proofs]` / asks for the same in chat:

1. List proof beats under IMPLEMENTATION **§8.4**.
2. Set `requires_screenshot: true` on the relevant integration/visual tasks in `tasks_tracking.json`.
3. On `do`, capture under `artifacts/proofs/<feature-id>/<task-id>/` via the active tech pack’s proof capture command, **Read** PNGs, fix if visuals fail. Use the **test-proof** skill. Do not mark those tasks `implemented` until proofs pass.

## Test ownership

| Layer                  | Who plans it                                           | Who writes it on `do`                                                |
| ---------------------- | ------------------------------------------------------ | -------------------------------------------------------------------- |
| Integration journeys   | **`/qc-gen-full-test-flows`** (SPEC-only QC sub-agent) | Implementer (from §8.3; do not invent a parallel thin-IT list)       |
| Unit                   | Implementer (§8.1)                                     | Implementer                                                          |
| Component              | Implementer (§8.2)                                     | Implementer                                                          |
| Regression (§7 suites) | Listed in IMPLEMENTATION                               | Run on `do` per [test-tiers](../../../specs/contracts/test-tiers.md) |

Use stack testing skills under the active tech pack `skills/` (see pack SKILL.md / ARCHITECTURE) when writing tests.

## Mode: `<path-to-SPEC.md>` (plan)

1. Resolve SPEC path (the given path, or the pack that contains that feature’s `SPEC.md`). **Status gate:** run `grep -m1 '^status:' <SPEC path>` (always from disk, never from memory or an `@` attachment). If it is not `approved`, stop and ask the human to approve (or finish `/create-spec`). If it is, use the SPEC content from this message's attachment when present, else read the file.
2. If a living `IMPLEMENTATION.md` already exists in that feature folder, **stop** and point the user at `/implementer`.
3. Load living knowledge for affected features; explore the app source tree (per ARCHITECTURE) via Grep (and any sibling feature IMPLEMENTATION maps). For remakes, find the **reference** surface named in the intent. If the pack has a `todo.md`, read its **Notes for IMPLEMENTATION** section and carry those notes into `IMPLEMENTATION.md` (Approach, Implied work, Non-Goals, Codebase map). Read its **Scale system** section too: use it to shape Approach and Non-Goals (for example a swappable seam), and leave that section in `todo.md`.
4. Ask **at most 1–2** questions only when the answer changes the task list significantly. Otherwise record assumptions under Approach / Scope mapped.
5. **Invoke `/qc-gen-full-test-flows`** on this SPEC (read that skill; spawn SPEC-only QC sub-agent). Embed the returned flows under IMPLEMENTATION **§8.3**.
6. Write living `IMPLEMENTATION.md` beside that `SPEC.md` with `status: draft`, `verify_implementation: true`, and `spec: <path>`, following [specs/plans/\_template/IMPLEMENTATION.md](../../../specs/plans/_template/IMPLEMENTATION.md):
   - **Guidance skills** (unnumbered, above §1) — list the guideline and best-practice skills that fit the surfaces this plan will touch, each with why. Leave the list empty when none fit. Do not list harness skills (`test-proof`, feature pack, `/qc-gen-full-test-flows`, this skill).
   - **Cross-feature** (unnumbered, below Guidance skills) — one line per thing this feature mocks or lacks because another feature (or part of one) is not built: the trigger feature slug, what is mocked, and what the trigger must provide. Leave empty when none. Do not read `todo-cross-feature.md` here.
   - **1. Approach** — repo how + build order
   - **2. Scope mapped / Non-Goals**
   - **3. Codebase map**
   - **4. Interface & data** (repo-concrete)
   - **5. Implied work** (each line → task)
   - **6. Reference match** (remake only; omit greenfield)
   - **7. Affected features** (regression suite paths)
   - **8. Test plan** — §8.1 unit, §8.2 component (self), §8.3 QC flows, §8.4 journey/intercept/proofs + regression pointer to §7
   - **9. Exit criteria**
7. Pick the next free `NNN` under `specs/plans/` (skip `_template`). Create `specs/plans/NNN-slug/`.
8. Write `tasks_tracking.json` from the template. Set `feature_id` to the slug, `spec_path` and `implementation_path` to the living feature files. Build tasks from:
   - Interface / code work areas
   - Each **Implied work** line
   - Each **Reference match** row (when present)
   - Unit / component items that need their own verification task
   - QC integration journey(s) — prefer **one** (or few) tier-2 task(s) covering primary + side variants; multiple `acceptance_ref` when ACs are asserted inside the journey
     Assign `depends_on`, `acceptance_ref`, `tier` (0–3; the active pack defines each level in [test-tiers](../../../specs/contracts/test-tiers.md)), optional pack-defined `device` (leave `null` when the pack has no device targets), `requires_screenshot`, `test_refs`, all `status: todo`. Keep `schema_version: 2` and `ac_scope: "all"`: every AC in the SPEC must be cited by at least one task. Fill `verify` on every task with the test, command, or observable behavior that proves it. Put tests in the task whose behavior they prove, not in a testing task at the end (the QC journey is the exception). This is the first implementation queue: if the plan changes visible UI, set `requires_screenshot: true` on one proof-bearing task (also when `work_proofs` / `[need-work-proofs]`). Non-UI work stays `false`. Do not set it on every task.

9. Write empty `progress.md` from the template if missing.
   After `IMPLEMENTATION.md` is written, remove the **Notes for IMPLEMENTATION** section from the pack's `todo.md` (only notes you carried over), and delete the file if no section is left. Leave **Scale system** and **Open decisions**. Say in the summary which notes moved.
10. **Stop.** Do not edit the app source tree. Tell the user to review living IMPLEMENTATION (Guidance skills / Approach / Test plan / Exit criteria) and set `status: approved` before `do`.

While IMPLEMENTATION is `draft`, `respec` may rewrite it. After `approved`, never edit IMPLEMENTATION.md unless the user explicitly instructs (propose delta in `progress.md`).

## Mode: `do` / `do-one`

`do` loops over every runnable task. `do-one` runs the loop body (step 5) once, for the next runnable task only. Both use the same steps; they differ in when they report.

Follow harness-core + session-startup loading rules:

1. Locate active plan (`tasks_tracking.json` under `specs/plans/`). Prefer the plan that has `in_progress` tasks, else the latest with runnable `todo`s whose living SPEC + IMPLEMENTATION (from `spec_path` / `implementation_path`) are both `approved`. **Status gate:** run `grep -m1 '^status:'` on the SPEC and on the IMPLEMENTATION (always from disk, never from memory or an `@` attachment). If either is not `approved`, stop and ask. If both are, use their content from this message's attachments when present, else read the files. Always read `tasks_tracking.json` from disk.
2. Load living feature knowledge for affected features **only if** not already loaded this session.
3. **Snapshot the SPEC:** `python3 scripts/check_specs.py --lock NNN-slug`. It keeps the approved ACs so the final report can show what changed. For an `/implementer` plan with a **Spec delta**, apply that approved delta to the living SPEC once, right after the first snapshot.
4. Before the loop, load each skill under that IMPLEMENTATION **Guidance skills** if it is not already loaded this session. Apply them inside the approved SPEC, **Non-Goals**, and contracts. Do not load that list again on later tasks. If the section is absent, do not invent a list. If a task needs a skill that is not listed, write **Proposed implementation delta** in `progress.md`, set the task `blocked`, and stop. Do not load it silently.
5. **Loop** (one task at a time, never two in parallel):
   1. Select next task (`in_progress`, else first `todo` whose `depends_on` are all `implemented` or `verified`). If none remain, exit the loop.
   2. Set that task to `in_progress`.
   3. Re-read the task's ACs, SPEC Out-of-Scope, and IMPLEMENTATION **Non-Goals**, **Exit criteria**, and **Test plan** so verification matches the plan.
   4. **Test first (tier ≥ 1).** Write the test for this task (§8.1–8.2, or §8.3 for a journey), run it, and confirm it fails because the behavior is missing. A compile error is not that failure: add the smallest stub so the assertion itself fails. Record the failing line in the task's `red`. When a test cannot fail first (it locks behavior that exists, or a journey over tasks already built), write `n/a: <reason>`. Implement integration from **§8.3 QC flows only** — do not invent a parallel thin one-action IT list. Assert **UI + model**; include **intercept** when listed.
   5. Implement only files required for that task until the test is green. Do not change the test to match the code.
   6. Run verification via the **test-proof** skill / `scripts/verify.sh` (and the pack’s test command for the task’s tier when above the gate). Capture proofs when `requires_screenshot`. Re-run **§7 Affected features** suites when this task may affect them, and only those: never a whole app's e2e/Playwright suite or suites of unrelated features. If an unrelated suite fails, add a `todo.md` bullet and leave its tests, proofs and todo untouched. For journey ITs: see [Integration journeys](../../../specs/contracts/test-tiers.md#integration-journeys).
   7. When the build part of the [definition-of-done](../../../specs/contracts/definition-of-done.md) holds, set `implemented` with `test_refs`, `red`, `proof`, and `notes`. Never set `verified` here. Do not weaken asserts to greenwash.
   8. Append a `feature-impl` entry to the feature `change-log.json` (`plan` = plan slug, `tier` from the task). Same-session edits of that unfinished entry use the last-entry mutability rule.
   9. Append `progress.md`. In an `/autowork` run, or when the user asked for commits, make the checkpoint commit (`.agents/references/git-checkpoint.md`). In `do`, do not report; go straight to the next task. In `do-one`, stop here: summarize the task and name the next one.
   10. If the task ends `blocked`, **stop the loop**. `do` continues with step 6 for the tasks already built, then reports; `do-one` reports.
6. **Independent check.** Skip this step when the IMPLEMENTATION frontmatter has `verify_implementation: false` (tasks then stay `implemented`) or when no task cites an AC (tasks then become `verified` on the gate alone). Never change that field yourself. Otherwise, when the loop ends with no runnable todos left (in `do-one`, only when that task was the last), run [`/verify-implementation NNN-slug`](../verify-implementation/SKILL.md). Its verdicts move tasks from `implemented` to `verified`, or send them back for a fix, up to 3 rounds. Do this also when the loop stopped on `blocked`: it grades the ACs whose tasks are built.
7. A task is **closed** when it is `verified`, or `implemented` in a plan with `verify_implementation: false`. Run **Merge into feature knowledge**. When every task is closed, then run **Cross-feature close-out**. If `specs/plans/NNN-slug/todo-adjustments.md` is missing, copy [specs/plans/\_template/todo-adjustments.md](../../../specs/plans/_template/todo-adjustments.md) into the plan folder. Do not overwrite a file that is already there. Then give **one** report for the run: that the queue finished (list tasks closed and any remaining `blocked`), the verdict per AC and the number of rounds (or **not independently verified** when the check was off), the output of `python3 scripts/check_specs.py --delta NNN-slug` when an AC changed, and name `todo-adjustments.md`. Confirm IMPLEMENTATION **Exit criteria** were covered by closed tasks. The folder stays as history; an adjustment (below) may still append tasks.

When implementation touches the approved SPEC / IMPLEMENTATION during `do`, triage (applies to `/implementer do` too):

- **Planned SPEC update:** the approved plan lists it under **Spec delta**. Update the living SPEC and IMPLEMENTATION, bump `version`, and record `spec_impact`. Do not ask.
- **Small mismatch:** no AC changes meaning (wording, a path in the codebase map, an edge the ACs do not cover). Pick the more reasonable side yourself and note the choice in `progress.md`. Do not ask.
- **Big conflict:** an AC would have to mean something else and the change is not in **Spec delta**, it breaks `specs/contracts/`, or you see no reasonable fix. Write **Proposed spec delta** / **Proposed implementation delta** in `progress.md`, set the task `blocked`, and ask the human. Never rewrite an AC so that it matches the code.
- Any SPEC edit beyond the plan's own scope also needs the affected features' regression suites before `implemented`.

Finished-plan **Adjustment** and a human `/enhance-and-fixbug` checkbox are explicit instructions to edit the docs; they are not this path.

## Mode: `respec <slug>`

1. Resolve `specs/plans/*-<slug>/`. Re-read living SPEC/IMPLEMENTATION via tracker paths (and plan `tasks_tracking.json`). Re-read living knowledge for affected features.
2. Only while living IMPLEMENTATION is `draft`, or when the user explicitly asked to change an approved IMPLEMENTATION: refresh IMPLEMENTATION sections as needed, including **Guidance skills** when the surfaces changed. Re-run `/qc-gen-full-test-flows` when User Flows / ACs / edges changed materially.
3. Regenerate **only** tasks that are not `implemented` or `verified` in `tasks_tracking.json`. Preserve `implemented` and `verified` tasks and their proof/notes. Keep `in_progress` only if the user confirms. Remap tasks from Implied work + Reference match + Test plan the same way as path mode. Do not rewrite `todo-adjustments.md`, `ADJUSTMENTS.md`, or verified adjustment tasks.
4. Do not implement code.

## Adjustment

When the user asks to adjust a finished plan (no runnable `todo` or `in_progress`; this can be a later chat), read `.agents/references/adjustment.md` and follow it. The asks come from that plan's `todo-adjustments.md`, never from the chat.

## Merge into feature knowledge

When a plan queue has no remaining runnable todos (all closed, or finished with only non-runnable `blocked` after human stop):

1. Identify target feature pack folder(s) from Affected features / code touched (the folder that contains each `SPEC.md`).
2. **Check** that living `SPEC.md` scope and notes match what shipped. ACs were already settled by the approved **Spec delta** and graded, so do not change an AC here; that would void its grade. When product behavior/ACs/flows change, **bump** living SPEC frontmatter `version:` (semver: PATCH clarify; MINOR additive/changed behavior; MAJOR breaking reshape). Skip bump for formatting-only. Record the bump in `change-log.json` `spec_impact`. See `/create-spec` living SPEC version rules.
3. **Update** living `IMPLEMENTATION.md` when entry/component/test paths moved or new primary surfaces appeared; append navigation/lookalike lessons under `experience.md` `## Source discovery` when useful. Record path/map changes in `impl_impact` when the SPEC is unchanged.
4. **Append** to feature `experience.md` (or `common-experience.md` if cross-cutting) only if a lesson would help a future agent.
5. Leave `specs/plans/NNN-slug/` in place as history (do not delete). Do not write `applied-fixes-and-improvements.md`.
6. **Feature knowledge skill** — only when every task is closed. Skip when the queue stopped with non-runnable `blocked` tasks. `<leaf>` is the folder that contains `SPEC.md`. If `.agents/skills/feature-<leaf>/SKILL.md` is missing, copy [`.agents/skill-templates/feature-<leaf>/SKILL.md`](../../skill-templates/feature-<leaf>/SKILL.md) there. Replace `<leaf>` with that slug. Fill the title, the description (feature name and pack path), and the four load paths under that pack (`<pack>`). If the skill file already exists, leave it. If two packs share the same leaf name, stop and ask. Do not create this skill on path, respec, or a blocked stop.

## Cross-feature close-out

Runs once when `do` ends with every task closed (skip on a blocked stop), and again after an adjustment is closed. `/implementer` runs the same block, when a living feature is affected. It uses [specs/features/todo-cross-feature.md](../../../specs/features/todo-cross-feature.md): one `##` section per **trigger feature** (the slug of the feature whose implementation unblocks the work), with `- [ ]` entries. Do not read or write this file in any other mode. Skip a step that has nothing to do.

Entry format: `- [ ] **<dependent-slug>** — pack: <path>; plan: specs/plans/NNN-slug/. Now: <what is mocked or missing>. Needs from <trigger>: <what it must provide>. Touches: <SPEC section or AC>.`

1. **Resolve (this feature is a trigger).** Find the section named after this feature's leaf slug. For each entry whose "Needs" this plan delivered (when unsure, ask), append it to the dependent plan's `todo-adjustments.md` as an ask under a `### From <this feature> (YYYY-MM-DD)` heading, below the existing note comment. Keep the entry's Now / Needs / Touches text. Then delete the entry here, and delete the section when it is empty. No exact section but one that looks like this feature (for example `inventory` for `inventory-management`): ask before moving. If the dependent's plan folder is missing, leave the entry and say so.
2. **Note (this feature depends on others).** For each line in this feature's IMPLEMENTATION **Cross-feature** note that still holds after the build, add an entry under the trigger feature's section (create it if missing). Fill the dependent's pack path and this plan's folder. Skip an entry that is already there.
3. **Tell the user, briefly:** what moved into which plan (one line each) and what was noted. Say nothing when neither happened. When anything moved, ask whether to adjust that feature now. If yes, follow **Adjustment** for that plan (its `todo-adjustments.md` already holds the ask). If no, finish. The user can adjust later.

## Anti-patterns

- Do not read or write `todo-cross-feature.md` outside **Cross-feature close-out**. Do not move an entry into a plan folder that does not exist
- Do not call CreatePlan for new product plans
- Do not invent scope beyond SPEC + IMPLEMENTATION implied work
- Do not invent an adjustment from the chat when `todo-adjustments.md` is only the note. Do not overwrite asks already written in that file
- Do not list harness skills under **Guidance skills**, and do not load a skill on `do` that the section does not name
- Do not skip `/qc-gen-full-test-flows` when writing §8.3
- Do not feed the QC sub-agent IMPLEMENTATION or the app source tree
- Do not ship Test plan with only a single thin happy-path check
- Do not cover a multi-step journey with **only** many thin isolated IT cases
- Do not mark handoff green without **intercept** detail when that exit is in scope
- Do not skip the original UI queue’s one proof task. Do not set `requires_screenshot` on a small adjustment unless the change is big or the user asked for a screenshot / proof / visual check. `work_proofs` / `[need-work-proofs]` still forces proof on the original queue.
- Do not mark `verified` without the Definition of Done and a `/verify-implementation` pass for every AC the task cites
- Do not set `verify_implementation: false`, and do not skip the check while it is `true`
- Do not write the code first and the test after, and do not grade your own ACs
- Do not parallelize tasks under `do` (still one task at a time)
- Do not use `specs/_old/` as input for new work
- Do not create the feature knowledge skill on path, respec, or a blocked stop. Do not overwrite an existing `.agents/skills/feature-<leaf>/SKILL.md`. Do not copy product `feature-*` skills into the base repo
