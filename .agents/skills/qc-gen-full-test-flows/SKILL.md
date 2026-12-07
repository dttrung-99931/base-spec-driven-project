---
name: qc-gen-full-test-flows
description: >
  Spawn a senior-QC sub-agent that reads APP-SPEC.md (whole-app context) plus an
  abstract feature SPEC.md and optional prior qc_test
  test-flows.md history, then returns stronger integration test flows (primary
  journey, side variants, intercept, overflow). No IMPLEMENTATION, app source tree (per ARCHITECTURE), ARCH,
  or top-level integration_test/*.dart. Used by /spec-implementer when planning
  and by /qc-test before execute&fix;
  may be invoked standalone with a feature SPEC path. Does not execute tests.
disable-model-invocation: true
---

# QC gen full test flows

Generate **integration / real-user test flows** from product SPECs (+ prior QC campaign flows when present). Does **not** write unit/widget plans (that is `/spec-implementer`). Does **not** run the app or fix bugs.

**Before spawning the QC sub-agent:** main agent must Read the active tech pack’s UI/UX mindset skill (e.g. `tech-spec-packs/<pack>/skills/qc-mindset-*/SKILL.md`) when present for UI/UX mindset (clipping/overflow, legibility, gesture/scroll, interactive controls). Paste that mindset into the sub-agent prompt. SPEC ACs + Flow quality still win for scope — use the mindset to enrich expects on **touched** UI (long labels, drag/scroll, secondary actions), not to invent screens or a full every-control audit outside the feature SPEC.

```
/qc-gen-full-test-flows specs/features/<name>/SPEC.md
/qc-gen-full-test-flows specs/plans/NNN-slug/SPEC.md
```

The feature SPEC path is that pack’s `SPEC.md`. A pack is `specs/features/<name>/` or `specs/features/<group>/<name>/` (the folder that contains `SPEC.md`). The invocation example is the flat default. The campaign folder mirrors the pack: `qc_test/<name>/` or `qc_test/<group>/<name>/`.

Also invoked by:

- `/spec-implementer <path-to-SPEC>` before writing `IMPLEMENTATION.md` §8.3
- `/qc-test` before writing the campaign `test-flows.md` / `plan.md`

## Inputs (required + optional history)

| File                                                                                                   | Role                                                                                                                                                                   |
| ------------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [specs/APP-SPEC.md](../../../specs/APP-SPEC.md)                                                        | Whole-app product context — **always**                                                                                                                                 |
| Feature (or plan) `SPEC.md`                                                                            | Feature under test — path from the invocation                                                                                                                          |
| Prior `test-flows.md` under the campaign folder (`qc_test/<feature>/` or `qc_test/<group>/<feature>/`) | **When present** — all runs under the **current** SPEC `version:` folder; if this is the first run of a **new** version, also the **last** run of the previous version |

Do **not** use [docs/PRD/](../../../docs/PRD/overview.md) (legacy, unsynced).

Campaign history layout: [qc_test/README.md](../../../qc_test/README.md) (load when collecting prior flows).

## Hard isolation

1. **Context = APP-SPEC + feature SPEC + prior `test-flows.md` only** (when history exists). Pass those contents (or instruct the sub-agent to Read **only** those paths). Do **not** attach `IMPLEMENTATION.md`, `app source tree (per ARCHITECTURE)`, `ARCHITECTURE.md`, feature experience packs, `common-experience.md`, **top-level stable regression suites (per ARCHITECTURE / tech pack)**, prior `plan.md`, or prior campaign `integration_test.dart`.
2. Sub-agent persona: **senior QC** + UI/UX mindset from the active tech pack’s UI/UX mindset skill (e.g. `tech-spec-packs/<pack>/skills/qc-mindset-*/SKILL.md`) when present, testing as a user would from the SPECs (+ prior campaign flows).
3. Sub-agent must **not** invent controller/widget/file names. Prefer SPEC language (screens, flows, entities, ACs). No Dart / finders / `RenderFlex` API jargon in the output — product-language expects only.
4. Main agent may **not** “helpfully” enrich the QC prompt with codebase hints. Exception: paste **pack UI/UX mindset** (UI/UX only — not stack testing skill examples / codebase).
5. **Authority:** Feature SPEC ACs and flows win for the feature under test. APP-SPEC supplies vocabulary, shell navigation, and cross-feature handoffs — do not invent scope that appears in neither file. Prior flows are coverage memory — do not weaken them; go deeper or elsewhere. UI/UX mindset sharpens expects; it does not expand product scope.

## Stronger-than-prior (when history exists)

When prior `test-flows.md` files are provided, the new output **must**:

1. Go **deeper** and/or cover **more detail** than previous runs (not a near-duplicate happy path).
2. Use **different / richer fixtures** or take a **different direction** / expanded scope where ACs allow.
3. Explicitly list **What’s new vs prior** and **Carried expectations** (brief).
4. Still cover most common User Flows + ACs — not every edge.

First run for a feature/version (no history): same quality rules as below without the “vs prior” section.

## How to spawn

Use the Task / sub-agent tool with a prompt that:

- States the QC role and isolation rules above.
- Pastes the **UI/UX mindset** from the active tech pack’s UI/UX mindset skill (e.g. `tech-spec-packs/<pack>/skills/qc-mindset-*/SKILL.md`) when present (main agent Read that skill first).
- Includes (or allows Read of) **`specs/APP-SPEC.md`**, the feature/plan `SPEC.md`, and any resolved prior `test-flows.md` paths.
- Asks for the **Output format** below.
- Pastes the **Flow quality** rules (copy from this skill). Do not point the sub-agent at other skills that pull in codebase examples (stack testing skills, etc.).
- When history exists, pastes the **Stronger-than-prior** rules.

## Flow quality (required)

Same shape as [Integration journeys](../../../specs/contracts/test-tiers.md#integration-journeys) — **generate only**, do not execute (execution belongs to [`/qc-test`](../qc-test/SKILL.md)):

1. **Primary journey (≥1)** — real-user path with **complex, realistic data** (nested/multi-item/multi-day/long labels where the SPEC allows — not one empty row). Mid-journey mutations users actually do. Assert **UI + model**. Natural exit from the SPEC.
2. **Helpers** — name reusable steps for **this** domain (`createParent(…)`, `assertItemVisible`, …) as _conceptual_ steps; no Dart.
3. **Side variants** — same journey with divergences (re-do after edits/deletes, alternate paths). Do not ship only thin one-action cases.
4. **Intercept** — when the journey hands off to another feature/surface named in the feature SPEC or APP-SPEC, deep-check matching names/fields/hierarchy for **that** handoff only.
5. At least one **long-string / overflow** expectation on touched UI when lists/titles exist (align with pack UI/UX mindset zero-clipping / legibility).
6. When the journey uses drag, scroll, sheets, or secondary controls named by the SPEC, include brief expects from the UI/UX mindset (gesture completeness, scroll clears chrome, controls tappable / double-tap safe) — product language, not Flutter APIs.
7. Cover **most common** user flows from feature SPEC User Flows + ACs — not every edge. Use APP-SPEC for realistic entry/prerequisites. Edge cases in SPEC may appear as brief expects inside a journey when critical.
8. Map each flow to **AC-ids** it asserts (feature SPEC ids).

## Output format (return to main agent)

Plain markdown only (no files required unless the user asked to save). `/qc-test` saves this under the campaign folder that mirrors the pack, as `v<version>/qc_test_N/test-flows.md`.

```markdown
# QC integration flows — <Feature Title>

app_spec: specs/APP-SPEC.md
spec: <feature-or-plan SPEC path>
spec_version: <from living SPEC frontmatter when known>
prior_runs: <paths or none>

## What’s new vs prior

- …

## Carried expectations

- …

## Primary journey: <title>

- **ACs:** AC-1, AC-2, …
- **Fixture:** <complex realistic data outline>
- **Steps:** 1. … 2. … (act as user; concrete inputs)
- **Mutations:** …
- **Expect (UI + model):** …
- **Exit / handoff:** …

## Side variant: <title>

- **ACs:** …
- **Divergence from primary:** …
- **Steps / Expect:** …

## Intercept (if any)

- **Coupled surface:** …
- **Deep-check:** …

## Overflow / long-string

- …

## Out of scope for IT (notes for implementer)

- <edges better as unit/widget, if obvious from SPEC only>
```

Omit “What’s new / Carried” sections when there is no prior history.

## Anti-patterns

- Skipping Read of the active tech pack’s UI/UX mindset skill (e.g. `tech-spec-packs/<pack>/skills/qc-mindset-*/SKILL.md`) when present before spawn
- Omitting `specs/APP-SPEC.md` from the QC context
- Reading or citing `app source tree (per ARCHITECTURE)`, IMPLEMENTATION, `docs/PRD/`, or top-level stable regression suites (per ARCHITECTURE / tech pack)
- Feeding prior `plan.md` or dart into the QC sub-agent
- Only happy-path / empty fixtures
- Near-duplicate of a prior campaign when history was provided
- Many thin one-action flows as the only coverage
- Inventing product scope beyond APP-SPEC + feature SPEC (including forcing a full every-control UI audit the SPEC never requires)
- Executing tests, writing `tasks_tracking.json`, or marking tasks verified
- Writing Dart / Flutter finder code in the output
