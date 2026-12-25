---
name: mirror-feature
description: >
  Document a feature that already exists in the app: write its SPEC.md from
  current behavior, then its IMPLEMENTATION.md from current code. By default it
  stops there, with no plan and no tasks. With "with-tests" it also plans tests
  that lock the current behavior, for /implement to write. Never changes the
  app. Explicit invocation (/mirror-feature).
disable-model-invocation: true
---

# Mirror feature

Write down a feature that is already built, so that later changes have a SPEC to start from.

```
/mirror-feature <feature>                  # SPEC.md + IMPLEMENTATION.md, then done
/mirror-feature <group>/<feature> ...      # several features, one at a time
/mirror-feature <feature> with-tests       # also plan tests that lock today's behavior
```

Use `with-tests` when the feature has few tests and a refactor or a big change is coming. It also works later, on a feature that is already mirrored.

New product intent is `/spec-feature`. Changing the feature is `/plan-change`. Fixing it is `/quick-fix`.

## Session start

Apply session-startup loading rules. Read `ARCHITECTURE.md` and the affected feature packs before writing. Read the existing screen and its rules so the SPEC matches what the app does.

## Phase 1: SPEC

For each named feature, one at a time:

1. Resolve the pack: `specs/features/<group>/<feature>/` when the user names a group, otherwise `specs/features/<feature>/`. The leaf folder is the feature slug. If two packs share that leaf name, stop and ask.
2. If that pack already has an approved SPEC, skip to the first phase that is missing. If nothing is missing, stop and point the user at `/plan-change`.
3. Write `SPEC.md` with `status: draft`, `version: 0.0.1`, and `source: mirror of the existing <screen>`. Set `work_proofs: true` only when the user marked `[need-work-proofs]`.
4. Fill all 8 sections from `specs/plans/_template/SPEC.md`. Product language only. Describe the behavior the screen has now, including a gap a visitor can see. Do not invent a better flow.
5. Create `change-log.json` as `{ "entries": [] }` when it is missing.
6. Do not clear `specs/todo-plan.md` unless this mirror was the only intent in that file.

Behavior that looks like a bug: describe what the app does now, and add a `- [ ]` line to `specs/fixes-and-enhancements/<feature>/todo.md`. Do not write the SPEC as if it were fixed.

**Stop.** Ask the user to review and set `status: approved`.

## Phase 2: IMPLEMENTATION

Run after that feature's SPEC is `approved`. Write `IMPLEMENTATION.md` beside it with `status: draft` and `verify_implementation: true`, from the code as it is: approach, codebase map, interface and data, coupled features, and the tests that exist today. It describes; it does not plan. Leave out the sections of the template that only serve a build (Guidance skills, Implied work, Reference match, Exit criteria).

**Stop.** Ask the user to review and set `status: approved`. Without `with-tests` the feature is now mirrored: do not create a plan folder or tasks.

## Phase 3: test plan (`with-tests` only)

Run after both documents are `approved`.

1. Invoke `/gen-test-flows` on that SPEC only. Show the user the flows, and add them with the unit and component tests to IMPLEMENTATION **§8 Test plan**. List fitting **Guidance skills** for testing. This edit needs the user's review: set `status: draft` again.
2. Create the next `specs/plans/NNN-<slug>/` with `progress.md` and `tasks_tracking.json`: `type: "mirror"`, `ac_scope: "all"`, `schema_version: 2`. Each task writes tests and runs them. No task changes the app.

**Stop.** Ask the user to review the test plan, set `status: approved`, then run `/implement`. Its **Mirror plans** section holds the rules for these tasks.

## Anti-patterns

- Do not put file paths, controllers, libraries, or test plans in `SPEC.md`
- Do not edit app source, and do not improve the behavior while describing it
- Do not create a plan or tasks unless the user said `with-tests`
- Do not set `status: approved` unless the user says to
- Do not call CreatePlan
