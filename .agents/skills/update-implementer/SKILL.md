---
name: update-implementer
description: >
  Create a reviewed plan for a complex update or fix of an existing feature.
  Default inbox is specs/todo-plan.md (or path/inline arg). Writes plan-folder
  SPEC.md (raw todo), IMPLEMENTATION.md, tasks.md, tasks_tracking.json; executes
  with do (WIP=1). Updates living feature IMPLEMENTATION/SPEC when needed.
  Explicit invocation. Prefer /enhance-and-fixbug for quick checklist fixes.
disable-model-invocation: true
---

# Update Implementer

Reviewed plan for a **complex update or fix** on an existing feature. Quick checklists stay on `/enhance-and-fixbug`. Modes: `[todo]`, `do`, `respec` <slug>.

```
/update-implementer                 # specs/todo-plan.md → specs/plans/NNN-slug/ (no app source)
/update-implementer path/to.md      # alternate inbox file
/update-implementer do              # implement / verify queue (WIP=1)
/update-implementer respec <slug>   # refresh plan IMPLEMENTATION + non-verified tasks
```

Aliases for `do`: `do all`, `run all tasks`, `finish all` — still **WIP = 1** per task.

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
| Tasks | `specs/plans/NNN-slug/{tasks.md, tasks_tracking.json, progress.md}` |
| Living feature SPEC | `specs/features/<feature>/SPEC.md` |
| Living feature IMPLEMENTATION | `specs/features/<feature>/IMPLEMENTATION.md` |
| Feature change log | `specs/features/<feature>/change-log.json` |
| Templates | `specs/plans/_template/{IMPLEMENTATION.md,tasks_tracking.json,tasks.md,progress.md}` |
| Proofs | `artifacts/proofs/<feature-id>/<task-id>/` |
| Contracts | `specs/contracts/*`, `ARCHITECTURE.md` |

## Session start

Apply **session-startup loading rules** (conditional).

- **On plan / respec:** identify affected features; read living packs; explore via living `IMPLEMENTATION.md` then Grep.
- **On `do`:** read plan IMPLEMENTATION + `tasks_tracking.json` + living feature packs as needed.

## Mode: plan (`[todo]`)

1. Resolve intent: argument path or inline content if given, else `specs/todo-plan.md`. If missing/empty, stop and ask. Note `[need-work-proofs]` if present. Infer plan **slug** from `slug:` / title / ask once.
2. Identify affected living feature(s). Read their SPEC + IMPLEMENTATION + `change-log.json` (skim latest) + experience.
3. Ask **at most 1–2** questions only when the answer changes the task list significantly.
4. Pick the next free `NNN` under `specs/plans/` (skip `_template`). Create `specs/plans/NNN-slug/`.
5. Write plan `SPEC.md` as the **raw todo content** (not the 8-section product template). Frontmatter may include `status: draft`, `type: update`, `feature: <name>`.
6. Write plan `IMPLEMENTATION.md` with `status: draft` (concrete approach for **this change**), following [specs/plans/_template/IMPLEMENTATION.md](../../../specs/plans/_template/IMPLEMENTATION.md) as useful. Invoke `/qc-gen-full-test-flows` only when the change needs new/changed integration journeys against the living feature SPEC (not the raw todo SPEC).
7. Write `tasks_tracking.json`: `feature_id` = plan slug; `spec_path` = living feature SPEC when tasks cite ACs; `implementation_path` = **this plan folder’s** IMPLEMENTATION. Build tasks from the change; assign `depends_on`, `acceptance_ref`, `tier`, etc. If work proofs are required, set `requires_screenshot: true` on proof-bearing tasks.
8. Write matching `tasks.md` (no status). Write empty `progress.md` if missing.
9. Clear the inbox when it was `specs/todo-plan.md` (or the alternate path after copy).
10. **Stop.** Do not edit the app source tree. Tell the user to review plan IMPLEMENTATION and set `status: approved` before `do`.

## Mode: `do`

Same WIP=1 loop as `/spec-implementer do`, with these differences:

1. Active queue is a plan whose **plan-folder** IMPLEMENTATION is `approved` (raw plan SPEC does not need the product 8-section form).
2. On each verified task, append a change-log entry with `type: update` and `plan` = plan slug. Same-session last-entry mutability applies.
3. When paths or behavior change, **patch** the living feature `IMPLEMENTATION.md` (and living SPEC + version bump when product ACs/flows change). Do **not** replace the living IMPLEMENTATION with the plan copy.
4. Record SPEC changes in `spec_impact`; implementation-only map/path changes in `impl_impact`.
5. Leave the plan folder as history when the queue finishes.

## Mode: `respec <slug>`

1. Resolve `specs/plans/*-<slug>/`. Re-read raw plan SPEC, plan IMPLEMENTATION, living feature packs.
2. Only while plan IMPLEMENTATION is `draft`, or when the user explicitly asked to change an approved plan IMPLEMENTATION: refresh as needed.
3. Regenerate **only** non-`verified` tasks; refresh `tasks.md`. Preserve verified proof/notes.
4. Do not implement code.

## Anti-patterns

- Do not use this for brand-new features (use `/create-spec` + `/spec-implementer`)
- Do not overwrite living feature IMPLEMENTATION with the plan-folder copy
- Do not invent scope beyond the todo + clarified answers
- Do not mark `verified` without the Definition of Done
- Do not parallelize tasks under `do`
- Do not use `specs/_old/` as input for new work
