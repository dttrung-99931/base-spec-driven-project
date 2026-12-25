---
name: spec-feature
description: >
  Draft an abstract, framework-agnostic product SPEC.md under
  specs/features/<feature>/ from specs/todo-plan.md (or a path arg). Modes:
  [path] (default; the word draft is optional), respec <feature>. No app source edits; no IMPLEMENTATION.md; no
  plan folder. Explicit invocation (/spec-feature). Pair with /plan-feature
  after human approves SPEC.
disable-model-invocation: true
---

# Create Spec

Product-only living SPEC for a **new** feature. Modes: `[path]` (draft, the default) and `respec` <feature>.

```
/spec-feature                          # specs/todo-plan.md → specs/features/<feature>/SPEC.md
/spec-feature @docs/PRD/<feature>.md   # from a PRD or any other file; that file is only read
/spec-feature respec <feature>   # regenerate draft SPEC after human edits / intent change
```

Requires explicit invocation. Does **not** write `IMPLEMENTATION.md`, plan folders, `tasks_tracking.json`, or the app source tree. Implementation planning is `/plan-feature`. Common changes use `/plan-change`. Bug lists use **quick-fix**.

**One product artifact:** abstract `SPEC.md` in the feature pack. Do **not** write a plan-folder `plan.md`.

## Paths

| Role                     | Path                                                                    |
| ------------------------ | ----------------------------------------------------------------------- |
| Raw intent inbox (user)  | `specs/todo-plan.md` (default)                                          |
| Living product SPEC      | `specs/features/<feature>/SPEC.md`                                      |
| Template                 | [specs/plans/_template/SPEC.md](../../../specs/plans/_template/SPEC.md) |
| Living feature knowledge | `specs/features/<feature>/`                                             |
| Common experience        | `specs/features/common-experience.md`                                   |
| Contracts                | `specs/contracts/*`, `ARCHITECTURE.md`                                  |
| Archived (ignore)        | `specs/_old/`                                                           |

A feature pack is the folder that contains `SPEC.md`. Default is `specs/features/<feature>/`. Create `specs/features/<group>/<feature>/` only when the inbox or the user names a group. The group folder has no `SPEC.md`. The leaf folder name is the feature slug. Find an existing pack by searching both shapes; if two packs share the same leaf name, stop and ask. Flat paths below are the default shape.

## Session start

Apply **session-startup loading rules** (conditional). Draft/respec implies ARCH + affected feature packs for naming/consistency — not for stuffing code paths into SPEC.

- **On `draft` / `respec`:** identify affected features; read their knowledge packs. Prefer the matching `feature-<name>` skill when available.

## Work proofs marker (`[need-work-proofs]`)

Optional. User places a literal line in the **todo plan** (usually under the title):

```md
# My feature

[need-work-proofs]
```

When present, set frontmatter `work_proofs: true` on the feature SPEC (there is no `plan.md` to carry it). `/plan-feature` turns this into screenshot tasks — do **not** invent Test Notes inside SPEC.

## Core rules

1. **Zero implementation details:** No framework/component/state/storage library names. Describe _what_ / _why_, never _how_ coded.
2. **Generic types only:** e.g. `String (Nullable)`, `ISO-8601 Timestamp` — not `String?` / `Future<void>`.
3. **Completeness:** All **8** sections from the template. Never skip UI states (Loading, Empty, Populated, Error) or Given-When-Then ACs.
4. **No codebase / implied-work / test-plan sections** in SPEC — those belong in `IMPLEMENTATION.md`.

## Living SPEC version (semver)

Living packs use frontmatter `version:` (e.g. `0.0.1`). When an agent **merges product changes into** `specs/features/<feature>/SPEC.md` (or the user asks to bump after a living SPEC edit), auto-bump:

| Bump      | When                                                                              |
| --------- | --------------------------------------------------------------------------------- |
| **PATCH** | AC wording / edge note that affects QC interpretation (not typos/formatting-only) |
| **MINOR** | New/changed flow, AC, rule, or UI state                                           |
| **MAJOR** | Breaking product reshape / remove of core flows                                   |

Skip bump for formatting-only edits. Note a behavior-driven bump in that feature’s `change-log.json` (`spec_impact`). New QC runs sit under the campaign folder that mirrors the pack (`qc_test/<feature>/` or `qc_test/<group>/<feature>/`) and key off this version.

## Mode: `[path]` (draft, the default)

`/spec-feature draft [path]` means the same.

1. Resolve inbox: argument path if given, else `specs/todo-plan.md`. If missing or empty (only header / no intent), stop and ask the user to write intent. Note whether `[need-work-proofs]` is present. Infer the **feature slug** from a `slug: …` line, the title, or ask once if ambiguous. The pack is `specs/features/<group>/<feature>/` when the inbox or the user names a group; otherwise `specs/features/<feature>/`.
2. If that pack already has an **approved** SPEC, stop — use `respec` only when the user asks, or `/plan-change` for a change to an existing feature. Search both pack shapes before treating the feature as new.
3. Once-per-chat globals if not done yet; then **always** read living knowledge for affected features (product consistency: routes, entity names, overlapping ACs). If the feature's own pack folder already has a `todo.md`, read its **Notes for SPEC** section and fold those notes into the SPEC. Leave its other sections alone.
4. Ask **at most 1–2** questions only when the answer changes scope significantly. Otherwise state assumptions under **Assumptions**.
5. Ensure that pack folder exists. Write `SPEC.md` with `status: draft`, `version: 0.0.1`, and `work_proofs: true` when marked, following [specs/plans/_template/SPEC.md](../../../specs/plans/_template/SPEC.md):
   - **1. Goal & Scope** (In-Scope, Out-of-Scope, Assumptions)
   - **2. User Flows**
   - **3. UI States & Layout** (ASCII wireframe + Loading/Empty/Populated/Error)
   - **4. Data Contract**
   - **5. Business Rules**
   - **6. Edge Cases & Error Handling**
   - **7. Navigation**
   - **8. Acceptance Criteria** (`AC-1`… Given-When-Then)
6. Before saving: scan and strip framework jargon / language-specific types / architecture assumptions.
7. If missing, create empty `change-log.json` as `{ "entries": [] }`.
   After the SPEC is saved, remove the **Notes for SPEC** section from that `todo.md` (only notes you folded in), and delete the file if no section is left. Say in the summary which notes moved.
8. **Clear the inbox** only when the intent came from `specs/todo-plan.md`: rewrite it to the short header-only template. Never edit or empty another input file, such as a PRD; set the SPEC's `source:` to its path instead.
9. **Stop.** Do not edit the app source tree (per ARCHITECTURE). Do not create a plan folder. Do not write `IMPLEMENTATION.md` or `tasks_tracking.json`. Tell the user to review SPEC and set `status: approved`, then run `/plan-feature` with that pack’s `SPEC.md`.

While `status: draft`, this mode (and `respec`) may rewrite SPEC.md. After `approved`, never edit SPEC.md unless the user explicitly instructs.

## Mode: `respec <feature>`

1. Resolve that pack’s `SPEC.md` (flat or one group). Re-read living knowledge for affected features (same as draft).
2. Only while SPEC is `draft`, or when the user explicitly asked to change an approved SPEC: refresh all **8** product sections as needed.
3. Do not create or regenerate `IMPLEMENTATION.md` / plan tasks (that is `/plan-feature` or `/plan-change`).
4. Do not implement code.

## Anti-patterns

- Do not call CreatePlan for new product plans
- Do not create `specs/plans/NNN-slug/` from this skill
- Do not invent scope beyond the todo + clarified answers
- Do not put file paths, controller names, storage boxes, or test plans in SPEC
- Do not implement the app source tree in draft/respec
- Do not use `specs/_old/` as input for new work
