---
name: spec-implementer
description: >
  From an approved living feature SPEC.md, write living IMPLEMENTATION.md and a
  plan folder (tasks_tracking.json; calls /qc-gen-full-test-flows for
  IT; authors unit/component itself), then execute the queue: do runs all tasks, do-one runs a single task. Modes:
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
3. On `do`, capture under `artifacts/proofs/<feature-id>/<task-id>/` via the active tech pack’s proof capture command, **Read** PNGs, fix if visuals fail. Use the **test-proof** skill. Do not mark those tasks `verified` until proofs pass.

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
6. Write living `IMPLEMENTATION.md` beside that `SPEC.md` with `status: draft` and `spec: <path>`, following [specs/plans/\_template/IMPLEMENTATION.md](../../../specs/plans/_template/IMPLEMENTATION.md):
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
     Assign `depends_on`, `acceptance_ref`, `tier` (0–3; the active pack defines each level in [test-tiers](../../../specs/contracts/test-tiers.md)), optional pack-defined `device` (leave `null` when the pack has no device targets), `requires_screenshot`, `test_refs`, all `status: todo`. This is the first implementation queue: if the plan changes visible UI, set `requires_screenshot: true` on one proof-bearing task (also when `work_proofs` / `[need-work-proofs]`). Non-UI work stays `false`. Do not set it on every task.

9. Write empty `progress.md` from the template if missing.
   After `IMPLEMENTATION.md` is written, remove the **Notes for IMPLEMENTATION** section from the pack's `todo.md` (only notes you carried over), and delete the file if no section is left. Leave **Scale system** and **Open decisions**. Say in the summary which notes moved.
10. **Stop.** Do not edit the app source tree. Tell the user to review living IMPLEMENTATION (Guidance skills / Approach / Test plan / Exit criteria) and set `status: approved` before `do`.

While IMPLEMENTATION is `draft`, `respec` may rewrite it. After `approved`, never edit IMPLEMENTATION.md unless the user explicitly instructs (propose delta in `progress.md`).

## Mode: `do` / `do-one`

`do` loops over every runnable task. `do-one` runs the loop body (step 4) once, for the next runnable task only. Both use the same steps; they differ in when they report.

Follow harness-core + session-startup loading rules:

1. Locate active plan (`tasks_tracking.json` under `specs/plans/`). Prefer the plan that has `in_progress` tasks, else the latest with runnable `todo`s whose living SPEC + IMPLEMENTATION (from `spec_path` / `implementation_path`) are both `approved`. **Status gate:** run `grep -m1 '^status:'` on the SPEC and on the IMPLEMENTATION (always from disk, never from memory or an `@` attachment). If either is not `approved`, stop and ask. If both are, use their content from this message's attachments when present, else read the files. Always read `tasks_tracking.json` from disk.
2. Load living feature knowledge for affected features **only if** not already loaded this session.
3. Before the loop, load each skill under that IMPLEMENTATION **Guidance skills** if it is not already loaded this session. Apply them inside the approved SPEC, **Non-Goals**, and contracts. Do not load that list again on later tasks. If the section is absent, do not invent a list. If a task needs a skill that is not listed, write **Proposed implementation delta** in `progress.md`, set the task `blocked`, and stop. Do not load it silently.
4. **Loop** (one task at a time, never two in parallel):
   1. Select next task (`in_progress`, else first `todo` whose `depends_on` are all `verified`). If none remain, exit the loop.
   2. Set that task to `in_progress`.
   3. Implement only files required for that task. Re-read SPEC Out-of-Scope / ACs and IMPLEMENTATION **Non-Goals**, **Exit criteria**, and **Test plan** so verification matches the plan.
   4. Write unit/component tests as planned in §8.1–8.2. Implement integration from **§8.3 QC flows only** — do not invent a parallel thin one-action IT list. Assert **UI + model**; include **intercept** when listed.
   5. Run verification via the **test-proof** skill / `scripts/verify.sh` (and the pack’s test command for the task’s tier when above the gate). Capture proofs when `requires_screenshot`. Re-run **§7 Affected features** suites when this task may affect them, and only those: never a whole app's e2e/Playwright suite or suites of unrelated features. If an unrelated suite fails, add a `todo.md` bullet and leave its tests, proofs and todo untouched. For journey ITs: see [Integration journeys](../../../specs/contracts/test-tiers.md#integration-journeys).
   6. Meet [definition-of-done](../../../specs/contracts/definition-of-done.md) before setting `verified`. Do not weaken asserts to greenwash.
   7. Append a `feature-impl` entry to the feature `change-log.json` (`plan` = plan slug, `tier` from the task). Same-session edits of that unfinished entry use the last-entry mutability rule.
   8. Append `progress.md`. In `do`, do not report; go straight to the next task. In `do-one`, stop here: summarize the task and name the next one.
   9. If the task ends `blocked`, **stop the loop** and report to the human (both modes).
5. When the loop ends with no runnable todos left (in `do-one`, only when that task was the last), run **Merge into feature knowledge**. When every task is `verified`, then run **Cross-feature close-out**. If `specs/plans/NNN-slug/todo-adjustments.md` is missing, copy [specs/plans/\_template/todo-adjustments.md](../../../specs/plans/_template/todo-adjustments.md) into the plan folder. Do not overwrite a file that is already there. Then give **one** report for the run: that the queue finished (list tasks verified and any remaining `blocked`) and name `todo-adjustments.md`. Confirm IMPLEMENTATION **Exit criteria** were covered by verified tasks. The folder stays as history; an adjustment (below) may still append tasks.

When implementation touches the approved SPEC / IMPLEMENTATION during `do`, triage (applies to `/implementer do` too):

- **SPEC update, not a conflict:** the plan's own change alters product behavior. Update the living SPEC and IMPLEMENTATION, bump `version`, and record `spec_impact`. Do not ask.
- **Small mismatch:** one side is clearly more reasonable. Pick it yourself (adjust the SPEC, or adjust the change to match) and note the choice in `progress.md`.
- **Big conflict:** it breaks an AC, `specs/contracts/`, or you see no reasonable fix. Write **Proposed spec delta** / **Proposed implementation delta** in `progress.md`, set the task `blocked`, and ask the human.
- Any SPEC edit beyond the plan's own scope also needs the affected features' regression suites before `verified`.

Finished-plan **Adjustment** and a human `/enhance-and-fixbug` checkbox are explicit instructions to edit the docs; they are not this path.

## Mode: `respec <slug>`

1. Resolve `specs/plans/*-<slug>/`. Re-read living SPEC/IMPLEMENTATION via tracker paths (and plan `tasks_tracking.json`). Re-read living knowledge for affected features.
2. Only while living IMPLEMENTATION is `draft`, or when the user explicitly asked to change an approved IMPLEMENTATION: refresh IMPLEMENTATION sections as needed, including **Guidance skills** when the surfaces changed. Re-run `/qc-gen-full-test-flows` when User Flows / ACs / edges changed materially.
3. Regenerate **only** tasks that are not `verified` in `tasks_tracking.json`. Preserve `verified` tasks and their proof/notes. Keep `in_progress` only if the user confirms. Remap tasks from Implied work + Reference match + Test plan the same way as path mode. Do not rewrite `todo-adjustments.md`, `ADJUSTMENTS.md`, or verified adjustment tasks.
4. Do not implement code.

## Adjustment

When the user asks to adjust a finished plan. The queue has no runnable `todo` or `in_progress`. This can be a later chat. A different plan, or a tiny checklist, is a new `/implementer` plan or `/enhance-and-fixbug`.

The loop is: the user writes asks in `todo-adjustments.md` and prompts, you implement, they check, they write the next ask and prompt again. An ask is an explicit product request: update living SPEC and IMPLEMENTATION to match it. Do not stop because the ask conflicts with the current approved AC. Do not rewrite a `verified` task.

1. Read `specs/plans/NNN-slug/todo-adjustments.md`. If it is only the note, stop and ask the user to write the adjustments there. Do not invent them from the chat. Do not create `ADJUSTMENTS.md`.
2. If product behavior or the UI contract in the living SPEC or IMPLEMENTATION must change to honor the ask, edit those docs now. Bump living SPEC `version` when ACs, flows, or scope change. Record the change in `change-log.json` (`type: update`, `spec_impact` / `impl_impact`). In the same turn, summarize that SPEC/IMPLEMENTATION delta for the user, then implement. Do not ask whether to update the SPEC.
3. Implement in this turn. Do not wait for `/spec-implementer do`. One concern in the inbox is one task. If the inbox lists several concerns, implement them one at a time.
4. `ADJUSTMENTS.md`: one `###` heading per concern, not per request.
   - Same concern (same screen or thread): keep that heading. Append a bullet for the new ask, and extend the task-id range. If the new ask replaces an earlier bullet (weight, padding, copy), update that bullet so the entry matches the current result.
   - A different concern: append a new heading. Do not rewrite an earlier concern.
5. Append the next task ids to `tasks_tracking.json`. `notes` name the adjustment entry. Leave every `verified` task frozen. Set `requires_screenshot` here — it is not a free choice:
   - Small UI tweak (copy, alignment, spacing, color, a single class): `false`. `bash scripts/verify.sh` and existing `test_refs` are enough. Do not capture proof PNGs.
   - Big change (new screen, layout restructure, new flow, several surfaces): `true`.
   - User explicitly asks for a screenshot, proof, or visual check: `true`, even if the tweak is small.
6. Progress: if `progress.md` does not already contain `adjustments at ADJUSTMENTS.md`, append exactly one section and nothing else:

```
### YYYY-MM-DD — adjustments at ADJUSTMENTS.md
```

Later adjustments in that plan do not add another progress entry. Detail stays in `ADJUSTMENTS.md`.

7. Implement the new task now (one `in_progress` at a time). Before `verified`, re-run the **whole plan** gate: `bash scripts/verify.sh`, plus existing `test_refs` and §7 affected suites (original tasks and earlier adjustments). Run only those suites: never a whole app's e2e/Playwright suite or suites of unrelated features. If an unrelated suite fails, add a `todo.md` bullet and leave its tests, proofs and todo untouched. A later adjustment does this again. Do not mark `verified` if an earlier plan test fails. If a task ends `blocked`, leave `todo-adjustments.md` as written and stop.
8. After every ask from that inbox is `verified`, rewrite `todo-adjustments.md` back to the template note. Leave `ADJUSTMENTS.md` in place. Then run **Cross-feature close-out** again.

## Merge into feature knowledge

When a plan queue has no remaining runnable todos (all `verified`, or finished with only non-runnable `blocked` after human stop):

1. Identify target feature pack folder(s) from Affected features / code touched (the folder that contains each `SPEC.md`).
2. **Update** living `SPEC.md` ACs / scope / notes if product behavior changed (agent merge — do this; do not only propose unless conflict with human-owned contracts). When product behavior/ACs/flows change, **bump** living SPEC frontmatter `version:` (semver: PATCH clarify; MINOR additive/changed behavior; MAJOR breaking reshape). Skip bump for formatting-only. Record the bump in `change-log.json` `spec_impact`. See `/create-spec` living SPEC version rules.
3. **Update** living `IMPLEMENTATION.md` when entry/component/test paths moved or new primary surfaces appeared; append navigation/lookalike lessons under `experience.md` `## Source discovery` when useful. Record path/map changes in `impl_impact` when the SPEC is unchanged.
4. **Append** to feature `experience.md` (or `common-experience.md` if cross-cutting) only if a lesson would help a future agent.
5. Leave `specs/plans/NNN-slug/` in place as history (do not delete). Do not write `applied-fixes-and-improvements.md`.
6. **Feature knowledge skill** — only when every task is `verified`. Skip when the queue stopped with non-runnable `blocked` tasks. `<leaf>` is the folder that contains `SPEC.md`. If `.agents/skills/feature-<leaf>/SKILL.md` is missing, copy [`.agents/skill-templates/feature-<leaf>/SKILL.md`](../../skill-templates/feature-<leaf>/SKILL.md) there. Replace `<leaf>` with that slug. Fill the title, the description (feature name and pack path), and the four load paths under that pack (`<pack>`). If the skill file already exists, leave it. If two packs share the same leaf name, stop and ask. Do not create this skill on path, respec, or a blocked stop.

## Cross-feature close-out

Runs once when `do` ends with every task `verified` (skip on a blocked stop), and again after an adjustment is `verified`. `/implementer` runs the same block, when a living feature is affected. It uses [specs/features/todo-cross-feature.md](../../../specs/features/todo-cross-feature.md): one `##` section per **trigger feature** (the slug of the feature whose implementation unblocks the work), with `- [ ]` entries. Do not read or write this file in any other mode. Skip a step that has nothing to do.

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
- Do not mark `verified` without the Definition of Done
- Do not parallelize tasks under `do` (still one task at a time)
- Do not use `specs/_old/` as input for new work
- Do not create the feature knowledge skill on path, respec, or a blocked stop. Do not overwrite an existing `.agents/skills/feature-<leaf>/SKILL.md`. Do not copy product `feature-*` skills into the base repo
