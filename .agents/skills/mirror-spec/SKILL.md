---
name: mirror-spec
description: >
  Document behavior that already exists in the app as a living feature pack.
  Writes a product SPEC, then a reference-match IMPLEMENTATION and plan queue.
  Does not rebuild the screen. Use when the user says mirror a feature or
  mirror specs for screens that are already implemented. Explicit invocation
  (/mirror-spec).
disable-model-invocation: true
---

# Mirror spec

Turn screens and flows that already exist into a living feature pack. Follow `/create-spec` for the SPEC, then `/spec-implementer` path mode for the plan. Do not rebuild the app.

```
/mirror-spec <feature>                  # one feature, group from the name when given
/mirror-spec <group>/<feature> ...      # several packs in one pass, one at a time
```

Requires explicit invocation. New product intent stays on `/create-spec`. A change to an existing feature stays on `/implementer`. A bug or enhance checklist stays on `/enhance-and-fixbug`.

## Session start

Apply session-startup loading rules. Read `ARCHITECTURE.md` and the affected feature packs before writing. Read the existing screen and its rules so the SPEC matches what the app does. Keep file paths, controllers, and libraries out of `SPEC.md`.

## Phase 1 — SPEC

For each named feature, one at a time:

1. Resolve the pack: `specs/features/<group>/<feature>/` when the user names a group, otherwise `specs/features/<feature>/`. The leaf folder is the feature slug. If two packs share that leaf name, stop and ask.
2. If that pack already has a SPEC, stop. Use `/create-spec respec` or `/implementer`.
3. Write `SPEC.md` with `status: draft`, `version: 0.0.1`, and `source: mirror of the existing <screen>`. Set `work_proofs: true` only when the user marked `[need-work-proofs]`.
4. Fill all 8 sections from `specs/plans/_template/SPEC.md`. Product language only. Describe the behavior the screen has now, including a gap a visitor can see. Do not invent a better flow.
5. Create `change-log.json` as `{ "entries": [] }` when it is missing.
6. Do not clear `specs/todo-plan.md` unless this mirror was the only intent in that file.

Stop. Do not write `IMPLEMENTATION.md`, a plan folder, or app source. Ask the user to set `status: approved`.

## Phase 2 — plan

Run only after that feature’s SPEC is `approved`. Follow `/spec-implementer` path mode:

1. Invoke `/qc-gen-full-test-flows` on that SPEC only. Embed the flows under IMPLEMENTATION §8.3.
2. Write living `IMPLEMENTATION.md` with `status: draft`. It is a reference match: tasks lock the current screen. They do not rebuild it. Tests here pass from the start, so set each task's `red` to `n/a: mirrors existing behavior`.
3. **Guidance skills.** List the guideline and best-practice skills that match the surfaces this implementation will touch, each with why. Leave the list empty when none fit. Do not name a fixed set. Do not list harness skills (`test-proof`, the feature pack, `/qc-gen-full-test-flows`, `/create-spec`, `/spec-implementer`, this skill).
4. Create the next `specs/plans/NNN-<slug>/` with `tasks_tracking.json` and `progress.md`.

Stop. Do not edit the app source tree. Do not run `/spec-implementer do` unless the user says to approve the implementation and finish. Ask the user to review Guidance skills and set IMPLEMENTATION `status: approved`.

## Anti-patterns

- Do not put file paths or test plans in `SPEC.md`
- Do not set IMPLEMENTATION `status: approved` unless the user says to
- Do not omit the Guidance skills section. An empty list is valid when no guideline skill fits
- Do not load a guidance skill during the plan pass; listing it is enough until `do`
- Do not call CreatePlan or write a parallel plan file
