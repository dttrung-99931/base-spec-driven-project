---
feature_id: NNN-slug
status: draft
verify_implementation: true   # the user may set false to skip the independent check
spec: specs/plans/NNN-slug/SPEC.md
---

# Implementation: <Title>

Repo-concrete plan for the approved product SPEC. May name files, controllers / services / handlers, patterns, and test paths. Human sets `status: approved` before `/spec-implementer do`.

---

## Guidance skills

List the guideline and best-practice skills that fit the surfaces this plan will touch. Leave the list empty when none fit. Do not list harness skills.

Before `do`, load each skill below if it is not already loaded this session.

- `{skill-name}` — {why this plan needs it}

---

## Cross-feature

One line per thing this feature mocks or lacks because another feature (or part of one) is not built yet. When the queue finishes, `/spec-implementer` turns each line into an entry in `specs/features/todo-cross-feature.md`. Leave the list empty when none.

- `{trigger-feature-slug}` — {what is mocked or missing here} → {what the trigger must provide}

---

## 1. Approach

Brief how + build order in this repo (layers to touch, reuse vs new, sequencing). Not product flows (those stay in SPEC).

- {Module / layer plan}
- {Reuse existing patterns}
- {Build order}

---

## 2. Scope mapped / Non-Goals

Map SPEC In-Scope / Out-of-Scope to implementation boundaries:

- **In:** …
- **Out:** …

---

## Spec delta (change to a living feature only)

Omit for a new feature and for a repo task. The ACs this change adds, modifies, or removes in the living SPEC. Approving this plan approves this delta. `do` applies it to the living SPEC and may not change any other AC.

**ADDED**

- **AC-n (<Scenario Name>):** Given …, When …, Then …

**MODIFIED**

- **AC-n** — before: … → after: …

**REMOVED**

- **AC-n** — why

---

## 3. Codebase map (paths to reuse / gaps)

- {Existing files/patterns to reuse}
- {Gaps between SPEC and current code}

---

## 4. Interface & data (repo-concrete)

- **Entry points / screens:** …
- **Controllers / services:** …
- **Models / storage fields:** …
- **Error cases:** …

---

## 5. Implied work (each line → task)

Companions a bullet-only build would leave broken (**each line becomes a `tasks_tracking.json` task**):

- localization strings (all locales)
- …

When the feature is a **UI remake**, **inline edit**, or **list sync after persist**, also consider only what clearly applies:

- Lifecycle (unfocus/save, flush when switching edit target)
- UI-only state after reload (expand/zoom/selection)
- Empty / zero-duration / narrow width / large text scale
- Scroll-into-view for create/edit off-canvas
- Shared reload/save callers

---

## 6. Reference match (remake only)

Omit for greenfield. Trigger when the requirement says remake, “same as …”, “like v1”, or names a sibling to match.

| Surface                     | Reference          | Must match           |
| --------------------------- | ------------------ | -------------------- |
| {root / child / header / …} | `{path or component}` | {behaviors + chrome} |

Each row → a task and/or a Test plan case.

---

## 7. Affected features

Named suites to re-run on `do` (regression):

- `overview` — `<path to the suite, per the tech pack>`
- …

---

## 8. Test plan

Follow [Integration journeys](../../contracts/test-tiers.md#integration-journeys). Do **not** turn each AC into its own thin one-action IT. Use the scripted test level the active tech pack names for the tier; manual/MCP inspection only when visual-only risk needs it.

### 8.1 Unit (implementer-authored)

1. {Packer edge / pure logic / validation that does not need a running app}

### 8.2 Component (implementer-authored)

1. {Isolated chrome / empty-error-loading states / selectors that do not need a full journey}

### 8.3 Integration flows (from `/qc-gen-full-test-flows`)

Paste QC output here. Prefer **one** (or few) primary journey task(s) with multiple `acceptance_ref` values.

**Primary journey** (required for a new/changed screen at tier 2)

1. Fixture outline — realistic nested / multi-item / multi-day data (not one empty row).
2. Mutation beats — mid-journey user actions.
3. Exit / handoff — natural completion + assert **UI + model**.

**Side variants** (reuse journey helpers)

1. {divergence}
2. {optional}

**Intercept** (when the journey hands off to another feature)

1. Coupled surface: `{name}` — deep-check matching names/durations/hierarchy for **this** handoff only.

### 8.4 Journey shape / intercept / proofs

- Overflow / long-string check on touched UI.
- **Regression:** re-run suites listed in §7; fix failures in the same pass.
- **Reference match** (only if §6 exists): assert or journey per table row.
- **Work proofs** (only if requirement has `[need-work-proofs]` or a task sets `requires_screenshot`): capture under `artifacts/proofs/<feature-id>/<task-id>/`, **Read** PNGs, fix visuals before `implemented`.

---

## 9. Exit criteria

Done when: {one line — Test plan buckets green; reference match walked; proofs when marked; §7 regression suites pass; `/verify-implementation` passes every AC, unless turned off}.
