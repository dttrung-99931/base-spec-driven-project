---
name: create-spec
description: >
  Draft an abstract, framework-agnostic product SPEC.md under specs/plans/NNN-slug/
  from specs/todo-plan.md (or a path arg). Modes: draft [path], respec <slug>.
  No app source tree (per ARCHITECTURE) edits; no IMPLEMENTATION.md. Explicit invocation (/create-spec). Prefer
  this over legacy /planner draft for new work. Pair with /spec-implementer after
  human approves SPEC.
disable-model-invocation: true
---

# Create Spec

Product-only plan SPEC for this repo. Modes: `draft` [path], `respec` <slug>.

```
/create-spec draft              # specs/todo-plan.md → specs/plans/NNN-slug/SPEC.md
/create-spec draft path/to.md   # alternate inbox
/create-spec respec <slug>      # regenerate draft SPEC after human edits / intent change
```

Requires explicit invocation. Does **not** write `IMPLEMENTATION.md`, `feature_list.json`, or app source. Implementation planning is `/spec-implementer`. Bug lists use **enhance-and-fixbug**.

**One product artifact:** abstract `SPEC.md`. Raw intent preserved as `plan.md`. Do **not** write `.cursor/plans/{slug}.plan.md`.

## Paths

| Role | Path |
| --- | --- |
| Raw intent inbox (user) | `specs/todo-plan.md` (default) |
| Plan package | `specs/plans/NNN-slug/{SPEC.md, plan.md}` (IMPLEMENTATION + feature_list come later) |
| Template | [specs/plans/_template/SPEC.md](../../../specs/plans/_template/SPEC.md) |
| Living feature knowledge | `specs/features/<feature>/` |
| Common experience | `specs/features/common-experience.md` |
| Contracts | `specs/contracts/*`, `ARCHITECTURE.md` |
| Archived (ignore) | `specs/_old/` |

## Session start

Apply **session-startup loading rules** (conditional). Draft/respec implies ARCH + affected feature packs for naming/consistency — not for stuffing code paths into SPEC.

- **On `draft` / `respec`:** identify affected features; read their knowledge packs. Prefer the matching `feature-<name>` skill when available.

## Work proofs marker (`[need-work-proofs]`)

Optional. User places a literal line in the **todo plan** (usually under the title):

```md
# My feature
[need-work-proofs]
```

Note presence in `plan.md` / handoff. `/spec-implementer` turns this into screenshot tasks — do **not** invent Test Notes inside SPEC.

## Core rules

1. **Zero implementation details:** No framework/widget/state/storage library names. Describe *what* / *why*, never *how* coded.
2. **Generic types only:** e.g. `String (Nullable)`, `ISO-8601 Timestamp` — not `String?` / `Future<void>`.
3. **Completeness:** All **8** sections from the template. Never skip UI states (Loading, Empty, Populated, Error) or Given-When-Then ACs.
4. **No codebase / implied-work / test-plan sections** in SPEC — those belong in `IMPLEMENTATION.md`.

## Living SPEC version (semver)

Living packs use frontmatter `version:` (e.g. `0.0.1`). Plan SPECs under `specs/plans/` may start at `0.0.1`. When an agent **merges product changes into** `specs/features/<feature>/SPEC.md` (or the user asks to bump after a living SPEC edit), auto-bump:

| Bump | When |
| --- | --- |
| **PATCH** | AC wording / edge note that affects QC interpretation (not typos/formatting-only) |
| **MINOR** | New/changed flow, AC, rule, or UI state |
| **MAJOR** | Breaking product reshape / remove of core flows |

Skip bump for formatting-only edits. Note a behavior-driven bump in that feature’s `applied-fixes-and-improvements.md`. New QC runs under `qc_test/<feature>/v<version>/` key off this version.

## Mode: `draft` [path]

1. Resolve inbox: argument path if given, else `specs/todo-plan.md`. If missing or empty (only header / no intent), stop and ask the user to write intent. Note whether `[need-work-proofs]` is present. Infer **slug** from a `slug: …` line, the title, or ask once if ambiguous.
2. Once-per-chat globals if not done yet; then **always** read living knowledge for affected features (product consistency: routes, entity names, overlapping ACs).
3. Ask **at most 1–2** questions only when the answer changes scope significantly. Otherwise state assumptions under **Assumptions**.
4. Pick the next free `NNN` under `specs/plans/` (skip `_template`). Create `specs/plans/NNN-slug/`.
5. Copy the full inbox content to `plan.md`.
6. Write `SPEC.md` with `status: draft`, `version: 0.0.1`, and `source: specs/plans/NNN-slug/plan.md`, following [specs/plans/_template/SPEC.md](../../../specs/plans/_template/SPEC.md):
   - **1. Goal & Scope** (In-Scope, Out-of-Scope, Assumptions)
   - **2. User Flows**
   - **3. UI States & Layout** (ASCII wireframe + Loading/Empty/Populated/Error)
   - **4. Data Contract**
   - **5. Business Rules**
   - **6. Edge Cases & Error Handling**
   - **7. Navigation**
   - **8. Acceptance Criteria** (`AC-1`… Given-When-Then)
7. Before saving: scan and strip framework jargon / Dart types / architecture assumptions.
8. **Clear the inbox file** used for draft (rewrite `specs/todo-plan.md` to the short header-only template, or empty the alternate path after confirming copy is in `plan.md`).
9. **Stop.** Do not edit `app source tree (per ARCHITECTURE)`. Do not write `IMPLEMENTATION.md` or `feature_list.json`. Tell the user to review SPEC and set `status: approved`, then run `/spec-implementer specs/plans/NNN-slug/SPEC.md`.

While `status: draft`, this mode (and `respec`) may rewrite SPEC.md. After `approved`, never edit SPEC.md unless the user explicitly instructs.

## Mode: `respec <slug>`

1. Resolve `specs/plans/*-<slug>/` (or `NNN-slug`). Re-read `plan.md` + current SPEC. **Always** re-read living knowledge for affected features (same as draft).
2. Only while SPEC is `draft`, or when the user explicitly asked to change an approved SPEC: refresh all **8** product sections as needed.
3. Do not create or regenerate `IMPLEMENTATION.md` / `feature_list.json` (that is `/spec-implementer respec`).
4. Do not implement code.

## Anti-patterns

- Do not call CreatePlan or write under `~/.cursor/plans/` for new product plans
- Do not write a parallel `.cursor/plans/{slug}.plan.md`
- Do not invent scope beyond the todo + clarified answers
- Do not put file paths, controller names, storage boxes, or test plans in SPEC
- Do not implement `app source tree (per ARCHITECTURE)` in draft/respec
- Do not use `specs/_old/` as input for new work
- Do not use legacy scaffold sections (Objective / Implied Work / Test Notes) — those are for `/planner` + `SPEC.scaffold-legacy.md` only
