---
name: plan-feature
description: >
  From an approved new-feature SPEC.md, write the feature's IMPLEMENTATION.md
  and a plan folder with tasks_tracking.json. Calls /gen-test-flows for
  integration flows. Plans only; /implement builds. Modes: <path-to-SPEC>,
  respec <slug>. Explicit invocation after /spec-feature.
disable-model-invocation: true
---

# Plan feature

Turn an approved **new-feature** SPEC into an implementation plan and a task queue. No app source is written here.

```
/plan-feature specs/features/<feature>/SPEC.md   # write IMPLEMENTATION.md + plan queue
/plan-feature respec <slug>                      # refresh IMPLEMENTATION.md + tasks not built yet
```

Order: `/spec-feature` → **`/plan-feature`** → `/implement` → `/verify-implementation`. A change to an existing feature is `/plan-change`. Small fixes are `/quick-fix`.

Drafting a plan may proceed before a tech pack is plugged in; `/implement` may not.

## Paths

| Role | Path |
| --- | --- |
| SPEC (input) | `specs/features/<feature>/SPEC.md` |
| Implementation plan, later the record of how it is built | `specs/features/<feature>/IMPLEMENTATION.md` |
| Plan queue | `specs/plans/NNN-slug/{tasks_tracking.json, progress.md}` |
| Templates | `specs/plans/_template/{IMPLEMENTATION.md,tasks_tracking.json,progress.md}` |
| Contracts | `specs/contracts/*`, `ARCHITECTURE.md` |

A feature pack is the folder that contains `SPEC.md`: `specs/features/<feature>/` or `specs/features/<group>/<feature>/`. The group folder has no `SPEC.md`. The leaf name is the feature slug. Flat paths in the table are the default. Resolve an existing pack by finding its `SPEC.md` (search both shapes; if two packs share the same leaf name, stop and ask). Write `IMPLEMENTATION.md`, `change-log.json`, and `experience.md` beside that `SPEC.md`.

## Session start

Apply **session-startup loading rules** (conditional). Read the approved SPEC, load affected feature packs, explore via their `IMPLEMENTATION.md`, then Grep.

## Work proofs marker (`work_proofs` / `[need-work-proofs]`)

If the SPEC has `work_proofs: true`, or the user marks `[need-work-proofs]` or asks for the same in chat: list proof beats under IMPLEMENTATION **§8.4** and set `requires_screenshot: true` on the relevant integration or visual tasks.

## Test ownership

| Layer | Who plans it | Who writes it |
| --- | --- | --- |
| Integration journeys | `/gen-test-flows` (SPEC-only QC sub-agent), §8.3 | `/implement`, from §8.3 only |
| Unit (§8.1), component (§8.2) | This skill | `/implement` |
| Regression (§7 suites) | Listed in IMPLEMENTATION | Run by `/implement` per [test-tiers](../../../specs/contracts/test-tiers.md) |

## Mode: `<path-to-SPEC.md>`

1. Resolve SPEC path (the given path, or the pack that contains that feature’s `SPEC.md`). **Status gate:** run `grep -m1 '^status:' <SPEC path>` (always from disk, never from memory or an `@` attachment). If it is not `approved`, stop and ask the human to approve (or finish `/spec-feature`). If it is, use the SPEC content from this message's attachment when present, else read the file.
2. If a living `IMPLEMENTATION.md` already exists in that feature folder, **stop** and point the user at `/plan-change`.
3. Load living knowledge for affected features; explore the app source tree (per ARCHITECTURE) via Grep (and any sibling feature IMPLEMENTATION maps). For remakes, find the **reference** surface named in the intent. If the pack has a `todo.md`, read its **Notes for IMPLEMENTATION** section and carry those notes into `IMPLEMENTATION.md` (Approach, Implied work, Non-Goals, Codebase map). Read its **Scale system** section too: use it to shape Approach and Non-Goals (for example a swappable seam), and leave that section in `todo.md`.
4. Ask **at most 1–2** questions only when the answer changes the task list significantly. Otherwise record assumptions under Approach / Scope mapped.
5. **Invoke `/gen-test-flows`** on this SPEC (read that skill; spawn SPEC-only QC sub-agent). Embed the returned flows under IMPLEMENTATION **§8.3**.
6. Write living `IMPLEMENTATION.md` beside that `SPEC.md` with `status: draft`, `verify_implementation: true`, and `spec: <path>`, following [specs/plans/\_template/IMPLEMENTATION.md](../../../specs/plans/_template/IMPLEMENTATION.md):
   - **Guidance skills** (unnumbered, above §1) — list the guideline and best-practice skills that fit the surfaces this plan will touch, each with why. Leave the list empty when none fit. Do not list harness skills (`test-proof`, feature pack, `/gen-test-flows`, this skill).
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
8. Write `tasks_tracking.json` from the template. Set `type: "feature"`, `feature_id` to the slug, `spec_path` and `implementation_path` to the living feature files. Build tasks from:
   - Interface / code work areas
   - Each **Implied work** line
   - Each **Reference match** row (when present)
   - Unit / component items that need their own verification task
   - QC integration journey(s) — prefer **one** (or few) tier-2 task(s) covering primary + side variants; multiple `acceptance_ref` when ACs are asserted inside the journey
     Assign `depends_on`, `acceptance_ref`, `tier` (0–3; the active pack defines each level in [test-tiers](../../../specs/contracts/test-tiers.md)), optional pack-defined `device` (leave `null` when the pack has no device targets), `requires_screenshot`, `test_refs`, all `status: todo`. Keep `schema_version: 2` and `ac_scope: "all"`: every AC in the SPEC must be cited by at least one task. Fill `verify` on every task with the test, command, or observable behavior that proves it. Put tests in the task whose behavior they prove, not in a testing task at the end (the QC journey is the exception). This is the first implementation queue: if the plan changes visible UI, set `requires_screenshot: true` on one proof-bearing task (also when `work_proofs` / `[need-work-proofs]`). Non-UI work stays `false`. Do not set it on every task.

9. Write empty `progress.md` from the template if missing.
   After `IMPLEMENTATION.md` is written, remove the **Notes for IMPLEMENTATION** section from the pack's `todo.md` (only notes you carried over), and delete the file if no section is left. Leave **Scale system** and **Open decisions**. Say in the summary which notes moved.
10. **Stop.** Do not edit the app source tree. Tell the user to review living IMPLEMENTATION (Guidance skills / Approach / Test plan / Exit criteria) and set `status: approved`, then run `/implement`.

While IMPLEMENTATION is `draft`, `respec` may rewrite it. After `approved`, never edit IMPLEMENTATION.md unless the user explicitly instructs (propose delta in `progress.md`).

## Mode: `respec <slug>`

1. Resolve `specs/plans/*-<slug>/`. Re-read living SPEC/IMPLEMENTATION via tracker paths (and plan `tasks_tracking.json`). Re-read living knowledge for affected features.
2. Only while living IMPLEMENTATION is `draft`, or when the user explicitly asked to change an approved IMPLEMENTATION: refresh IMPLEMENTATION sections as needed, including **Guidance skills** when the surfaces changed. Re-run `/gen-test-flows` when User Flows / ACs / edges changed materially.
3. Regenerate **only** tasks that are not `implemented` or `verified` in `tasks_tracking.json`. Preserve `implemented` and `verified` tasks and their proof/notes. Keep `in_progress` only if the user confirms. Remap tasks from Implied work + Reference match + Test plan the same way as path mode. Do not rewrite `todo-adjustments.md`, `ADJUSTMENTS.md`, or verified adjustment tasks.
4. Do not implement code.

## Anti-patterns

- Do not edit app source, and do not call CreatePlan
- Do not invent scope beyond the SPEC and the IMPLEMENTATION implied work
- Do not skip `/gen-test-flows` when writing §8.3, and do not feed its sub-agent IMPLEMENTATION or the app source tree
- Do not ship a Test plan with only a single thin happy-path check, or a multi-step journey as **only** many thin isolated IT cases
- Do not list harness skills under **Guidance skills**
- Do not set `verify_implementation: false`; only the user does
- Do not use `specs/_old/` as input for new work
