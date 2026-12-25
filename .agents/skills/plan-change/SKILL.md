---
name: plan-change
description: >
  Plan a change that is not a new feature: a complex change to an existing
  feature, or repo work (app icon, enable a platform, tooling). Default inbox
  is specs/todo-plan.md (or a path or inline text). Writes a plan folder with
  REQUEST.md, SPEC-DELTA.md (which ACs change), IMPLEMENTATION.md, and
  tasks_tracking.json. Plans only; /implement builds. Explicit invocation.
  Prefer /quick-fix for small fixes.
disable-model-invocation: true
---

# Plan change

Plan a change to an existing feature, or repo work that belongs to no feature. One review, then `/implement`. No app source is written here, and the living SPEC stays as it is until the change is finished.

```
/plan-change                 # specs/todo-plan.md → specs/plans/NNN-slug/
/plan-change @path/to.md     # from another file; that file is only read
/plan-change respec <slug>   # refresh the plan + tasks not built yet
```

Order: **`/plan-change`** → `/implement` → `/verify-implementation`. New features use `/spec-feature` + `/plan-feature`. Small fixes use `/quick-fix`. A feature with no SPEC yet: run `/mirror-feature` first, so that the change has ACs to build and check against.

Drafting a plan may proceed before a tech pack is plugged in; `/implement` may not.

## Files in the plan folder

| File | Holds | Who |
| --- | --- | --- |
| `REQUEST.md` | The raw ask | From the user's inbox |
| `SPEC-DELTA.md` | What changes in the feature SPEC | Agent drafts, user approves |
| `IMPLEMENTATION.md` | How the change is built. Its `status: approved` covers the delta too | Agent drafts, user approves |
| `SPEC-NEXT.md` | The feature SPEC with the delta applied. Written by `/implement`, deleted after the merge | Script |
| `tasks_tracking.json`, `progress.md` | The queue and its log | Agent |

A feature pack is the folder that contains `SPEC.md`: `specs/features/<feature>/` or `specs/features/<group>/<feature>/`. The group folder has no `SPEC.md`. The leaf name is the feature slug. Flat paths in the table are the default. Resolve an existing pack by finding its `SPEC.md` (search both shapes; if two packs share the same leaf name, stop and ask). Write `IMPLEMENTATION.md`, `change-log.json`, and `experience.md` beside that `SPEC.md`.

## Session start

Apply **session-startup loading rules** (conditional). If the todo names living features, read their packs and explore via their `IMPLEMENTATION.md`, then Grep. A repo task with no feature skips feature packs.

## Mode: plan (`[todo]`)

1. Resolve intent: argument path or inline content if given, else `specs/todo-plan.md`. If missing/empty, stop and ask. Note `[need-work-proofs]` if present. Infer plan **slug** from `slug:` / title / ask once.
2. If the todo names living feature(s), resolve each pack (flat or one group) and read its SPEC + IMPLEMENTATION + `change-log.json` (skim latest) + experience. If it is a repo task with no feature, do **not** create a feature pack.
3. Ask **at most 1–2** questions only when the answer changes the task list significantly.
4. Pick the next free `NNN` under `specs/plans/` (skip `_template`). Create `specs/plans/NNN-slug/`.
5. Write `REQUEST.md` with the **raw todo content**, unedited. Frontmatter: `feature: <name>` when a feature is affected; omit it for a repo task.
6. **Write `SPEC-DELTA.md`** when the change alters product behavior of a living feature, from [the template](../../../specs/plans/_template/SPEC-DELTA.md). List the ACs it adds, modifies, or removes, and what changes in the other SPEC sections. Give a modified AC in full, with a `> Before:` line. Set `base_version` to the SPEC's current `version`. Do **not** edit the living SPEC. No delta for a repo task or a change with no product effect. A plan has one delta for one SPEC: when ACs of two features change, write one plan per feature.
7. Write plan `IMPLEMENTATION.md` with `status: draft` and `verify_implementation: true` (concrete approach for **this change**), following [specs/plans/\_template/IMPLEMENTATION.md](../../../specs/plans/_template/IMPLEMENTATION.md) as useful. Fill **Guidance skills** the same way as `/plan-feature`: list the guideline and best-practice skills that fit the surfaces this change will touch; empty when none fit. Invoke `/gen-test-flows` only when the change needs new/changed integration journeys against a living feature SPEC plus its `SPEC-DELTA.md` (not `REQUEST.md`). When a living feature will mock or lack something from a feature that is not built, add a brief **Cross-feature** note as `/plan-feature` does.
8. Write `tasks_tracking.json`: `type` = `"change"`; `feature_id` = plan slug; `implementation_path` = **this plan folder’s** IMPLEMENTATION. `spec_path` = the living feature SPEC when a feature is affected; otherwise the plan `REQUEST.md`, with `acceptance_ref` empty. Tasks may cite ACs that the delta adds, and every AC the delta adds or modifies must be cited. Set `schema_version: 2` and `ac_scope: "listed"` (this plan answers only for the ACs its tasks cite, including those in the delta). Assign `depends_on`, `tier`, `verify`, etc. This is the first implementation queue: if the plan changes visible UI, set `requires_screenshot: true` on one proof-bearing task (also when `work_proofs` / `[need-work-proofs]`). Non-UI work stays `false`. Do not set it on every task.
9. Write empty `progress.md` if missing.
10. Clear the inbox only when the ask came from `specs/todo-plan.md`. Never edit or empty another input file.
11. **Stop.** Do not edit the app source tree. Tell the user to review `SPEC-DELTA.md` and `IMPLEMENTATION.md` (including **Guidance skills**). Setting `status: approved` in IMPLEMENTATION approves both. Then run `/implement`.

## Mode: `respec <slug>`

1. Resolve `specs/plans/*-<slug>/`. Re-read `REQUEST.md`, `SPEC-DELTA.md`, plan IMPLEMENTATION, `todo-adjustments.md` and `ADJUSTMENTS.md` if present, and any living feature packs the plan names.
2. Only while plan IMPLEMENTATION is `draft`, or when the user explicitly asked to change an approved plan IMPLEMENTATION: refresh it and `SPEC-DELTA.md` as needed, including **Guidance skills** when the surfaces changed.
3. Regenerate **only** tasks that are not `implemented` or `verified` in `tasks_tracking.json`. Preserve their proof/notes. Do not rewrite `todo-adjustments.md`, `ADJUSTMENTS.md`, or verified adjustment tasks.
4. Do not implement code.

## Anti-patterns

- Do not use this for brand-new features
- Do not edit the living SPEC or IMPLEMENTATION, and do not edit app source
- Do not create a feature pack for a repo task that changes no feature
- Do not invent scope beyond the todo and the clarified answers
- Do not hide a behavior change in IMPLEMENTATION: if an AC changes meaning, it belongs in `SPEC-DELTA.md`
- Do not list harness skills under **Guidance skills**
- Do not use `specs/_old/` as input for new work
