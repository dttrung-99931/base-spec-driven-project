---
name: implementer
description: >
  Common change: a reviewed plan that is not a new feature. Default inbox is
  specs/todo-plan.md (or path/inline arg). Writes plan-folder SPEC.md (raw
  todo), IMPLEMENTATION.md, tasks_tracking.json; executes with do
  (WIP=1). Patches a living feature only when the change affects one. No
  feature folder for repo tasks (app icon, enable a platform, tooling).
  Explicit invocation. Prefer /enhance-and-fixbug for quick checklist fixes.
disable-model-invocation: true
---

# Implementer

**Common change.** Reviewed plan for work that is not a new feature: a complex change to an existing feature, or a repo task (app icon, enable a platform, tooling). Quick checklists stay on `/enhance-and-fixbug`. New features use `/create-spec` + `/spec-implementer` (two reviews). Modes: `[todo]`, `do`, `respec` <slug>.

```
/implementer                 # specs/todo-plan.md → specs/plans/NNN-slug/ (no app source)
/implementer path/to.md      # alternate inbox file
/implementer do              # implement / verify queue (WIP=1)
/implementer respec <slug>   # refresh plan IMPLEMENTATION + non-verified tasks
```

Aliases for `do`: `do all`, `run all tasks`, `finish all` — still **WIP = 1** per task.

One review: set `status: approved` on the plan-folder `IMPLEMENTATION.md`, then `do`.

Requires explicit invocation. New features use `/create-spec` + `/spec-implementer`.

## Stack gate (before implement / verify)

If [ARCHITECTURE.md](../../../ARCHITECTURE.md) (or `scripts/verify.sh` / stack contracts) still says **not configured**, **stop** before `do`. Tell the user to `/use-tech-spec-pack <pack-id>` (see [README.md](../../../README.md)). Do not invent a stack. Drafting the plan may proceed before a pack is plugged.

## Paths

| Role | Path |
| --- | --- |
| Raw intent inbox (default) | `specs/todo-plan.md` |
| Plan folder | `specs/plans/NNN-slug/` |
| Plan SPEC (raw todo) | `specs/plans/NNN-slug/SPEC.md` |
| Plan IMPLEMENTATION | `specs/plans/NNN-slug/IMPLEMENTATION.md` |
| Tasks | `specs/plans/NNN-slug/{tasks_tracking.json, progress.md}` |
| Same-session adjustments | `specs/plans/NNN-slug/ADJUSTMENTS.md` (only after a same-session adjust request) |
| Living feature SPEC (when a feature is affected) | `specs/features/<feature>/SPEC.md` |
| Living feature IMPLEMENTATION (when a feature is affected) | `specs/features/<feature>/IMPLEMENTATION.md` |
| Feature change log (when a feature is affected) | `specs/features/<feature>/change-log.json` |
| Templates | `specs/plans/_template/{IMPLEMENTATION.md,tasks_tracking.json,progress.md}` |
| Proofs | `artifacts/proofs/<feature-id>/<task-id>/` |
| Contracts | `specs/contracts/*`, `ARCHITECTURE.md` |

## Session start

Apply **session-startup loading rules** (conditional).

- **On plan / respec:** if the todo names living feature(s), read their packs and explore via living `IMPLEMENTATION.md` then Grep. A repo task with no feature skips feature packs.
- **On `do`:** read plan IMPLEMENTATION + `tasks_tracking.json`. Load living feature packs only when the plan affects them.

## Mode: plan (`[todo]`)

1. Resolve intent: argument path or inline content if given, else `specs/todo-plan.md`. If missing/empty, stop and ask. Note `[need-work-proofs]` if present. Infer plan **slug** from `slug:` / title / ask once.
2. If the todo names living feature(s), read their SPEC + IMPLEMENTATION + `change-log.json` (skim latest) + experience. If it is a repo task with no feature, do **not** create `specs/features/<name>/`.
3. Ask **at most 1–2** questions only when the answer changes the task list significantly.
4. Pick the next free `NNN` under `specs/plans/` (skip `_template`). Create `specs/plans/NNN-slug/`.
5. Write plan `SPEC.md` as the **raw todo content** (not the 8-section product template). Frontmatter may include `status: draft`, `type: update`, and `feature: <name>` when a feature is affected. Omit `feature` for a repo task.
6. Write plan `IMPLEMENTATION.md` with `status: draft` (concrete approach for **this change**), following [specs/plans/_template/IMPLEMENTATION.md](../../../specs/plans/_template/IMPLEMENTATION.md) as useful. Invoke `/qc-gen-full-test-flows` only when the change needs new/changed integration journeys against a living feature SPEC (not the raw todo SPEC).
7. Write `tasks_tracking.json`: `feature_id` = plan slug; `implementation_path` = **this plan folder’s** IMPLEMENTATION. `spec_path` = the living feature SPEC when tasks cite that feature’s ACs; otherwise the plan `SPEC.md`. Leave `acceptance_ref` empty when the SPEC has no `AC-n` lines. Assign `depends_on`, `tier`, etc. This is the first implementation queue: if the plan changes visible UI, set `requires_screenshot: true` on one proof-bearing task (also when `work_proofs` / `[need-work-proofs]`). Non-UI work stays `false`. Do not set it on every task.
8. Write empty `progress.md` if missing.
9. Clear the inbox when it was `specs/todo-plan.md` (or the alternate path after copy).
10. **Stop.** Do not edit the app source tree. Tell the user to review plan IMPLEMENTATION and set `status: approved` before `do`.

## Mode: `do`

Same WIP=1 loop as `/spec-implementer do`, with these differences:

1. Active queue is a plan whose **plan-folder** IMPLEMENTATION is `approved` (raw plan SPEC does not need the product 8-section form).
2. When a living feature actually changes, append a change-log entry with `type: update` and `plan` = plan slug. Same-session last-entry mutability applies. A repo task that touches no feature does **not** append a change-log.
3. When paths or behavior of a living feature change, **patch** that feature’s `IMPLEMENTATION.md` (and living SPEC + version bump when product ACs/flows change). Do **not** replace the living IMPLEMENTATION with the plan copy. Do **not** create a feature pack for a repo-only task.
4. Record SPEC changes in `spec_impact`; implementation-only map/path changes in `impl_impact`.
5. When the queue finishes, leave the plan folder as history. A same-session adjustment (below) may still append tasks.

## Same-session adjustment

Only when **both** are true: this chat already finished that plan’s queue (no runnable `todo` / `in_progress`), and the user asks to adjust **that same plan** in this chat. Otherwise do not create `ADJUSTMENTS.md` — a later session or a different concern is a new `/implementer` plan (or `/enhance-and-fixbug` for a tiny checklist).

The loop is: the user adjusts, you implement, they check, they adjust again. Do not edit approved `SPEC.md` or `IMPLEMENTATION.md`. Do not rewrite a `verified` task.

Implement in this turn. Do not wait for `/implementer do`.

1. `ADJUSTMENTS.md`: one `###` heading per concern, not per request.
   - Same concern (same screen or thread): keep that heading. Append a bullet for the new ask, and extend the task-id range. If the new ask replaces an earlier bullet (weight, padding, copy), update that bullet so the entry matches the current result.
   - A different concern: append a new heading. Do not rewrite an earlier concern.
2. Append the next task ids to `tasks_tracking.json`. `notes` name the adjustment entry. Leave every `verified` task frozen. Set `requires_screenshot` here — it is not a free choice:
   - Small UI tweak (copy, alignment, spacing, color, a single class): `false`. `bash scripts/verify.sh` and existing `test_refs` are enough. Do not capture proof PNGs.
   - Big change (new screen, layout restructure, new flow, several surfaces): `true`.
   - User explicitly asks for a screenshot, proof, or visual check: `true`, even if the tweak is small.
3. Progress: if `progress.md` does not already contain `adjustments at ADJUSTMENTS.md`, append exactly one section and nothing else:

```
### YYYY-MM-DD — adjustments at ADJUSTMENTS.md
```

Later adjustments in that plan do not add another progress entry. Detail stays in `ADJUSTMENTS.md`.

4. Implement the new task now (WIP = 1). Before `verified`, re-run the **whole plan** gate, not only the new task’s tests: `bash scripts/verify.sh`, plus the plan’s existing `test_refs` and §7 affected suites (original tasks and earlier adjustments). A later adjustment does this again. Do not mark `verified` if an earlier plan test fails.

## Mode: `respec <slug>`

1. Resolve `specs/plans/*-<slug>/`. Re-read raw plan SPEC, plan IMPLEMENTATION, `ADJUSTMENTS.md` if present, and any living feature packs the plan names.
2. Only while plan IMPLEMENTATION is `draft`, or when the user explicitly asked to change an approved plan IMPLEMENTATION: refresh as needed.
3. Regenerate **only** non-`verified` tasks in `tasks_tracking.json`. Preserve verified proof/notes. Do not rewrite `ADJUSTMENTS.md` or verified adjustment tasks.
4. Do not implement code.

## Anti-patterns

- Do not use this for brand-new features (use `/create-spec` + `/spec-implementer`)
- Do not create `specs/features/<name>/` for a repo task that changes no feature
- Do not overwrite living feature IMPLEMENTATION with the plan-folder copy
- Do not invent scope beyond the todo + clarified answers
- Do not mark `verified` without the Definition of Done
- Do not parallelize tasks under `do`
- Do not use `specs/_old/` as input for new work
