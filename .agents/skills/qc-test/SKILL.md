---
name: qc-test
description: >
  Creates and executes a versioned QC campaign under
  qc_test/<feature>/vX/qc_test_N/ (or qc_test/<group>/<feature>/… when the
  pack is grouped) for a named feature or user
  flow. Generates stronger flows via /qc-gen-full-test-flows (APP-SPEC + feature
  SPEC + prior test-flows.md). Writes test-flows.md, plan.md, and
  integration_test.dart. On failure, loads /enhance-and-fixbug and fail-firsts in
  that run’s dart only. QC edits stay under qc_test/ (not
  top-level stable ITs or .cursor/plans/bugfix). Use when the user invokes
  /qc-test or asks for full feature/flow QC test&fix. Formerly
  /full-feature-integration-test.
---

# QC test (integration test&fix)

Make a full feature/flow integration **test&fix** campaign for a mentioned feature or user flow, then run each flow and fix until green.

```
/qc-test create a real goal
/qc-test working calendar
/qc-test plan draft
```

Alias: former name `/full-feature-integration-test` — treat as `/qc-test`.

Load [qc_test/README.md](../../../qc_test/README.md) when this skill runs (not always-on session context).


## Stack gate (before implement / verify)

If [ARCHITECTURE.md](../../../ARCHITECTURE.md) (or `scripts/verify.sh` / stack contracts) still says **not configured**, **stop**. Tell the user to `/use-tech-spec-pack <pack-id>` (see [README.md](../../../README.md)). Do not invent a stack.

## Two-layer IT model

| Layer | Path | Role |
| --- | --- | --- |
| Stable regression | stable regression suites (per ARCHITECTURE / tech pack) (top-level) | CI / verify / normal enhance — **do not rewrite for QC gen/exec** |
| QC campaigns | `qc_test/<feature>/v<spec-version>/qc_test_N/` or `qc_test/<group>/<feature>/v<spec-version>/qc_test_N/` | This skill — incremental trust |

Promote a QC case into a top-level stable IT only when intentionally graduating a durable invariant (not on every bug).

## Feature or flow (not feature-only)

Invoked with a feature **or** a multi-screen flow. Examples:

- `/qc-test create a real goal` → create goal, draft plan, generate / re-generate schedule, update after generated, schedule on working calendar.
- `/qc-test working calendar` → prerequisites (real goal + schedule), display today/tomorrow, complete task / last task → goal complete, edit on goal calendar then back, multi-goal in progress, etc.

Plan the **most common user flows** — not every edge path. Flow **generation** is delegated to [`/qc-gen-full-test-flows`](../qc-gen-full-test-flows/SKILL.md); this skill explores, executes, and fixes.

## Testing experience (baked into this skill)

Use these when **diagnosing failures** and when enriching the product SPEC fed to QC:

- **Complex data first:** nested sub-goals + children, optional/unfilled durations, parallel overlapping roots, multi-day durations, long names — not only one empty task.
- **Axis / zoom:** empty or default multi-day sub-goal must not blow the axis to days and zoom out; short unfilled tasks stay on a short hour range with zoom-in so cards fit. Zoom is pixels-per-hour — switching hour→day duration must grow card height and show day labels without changing zoom density.
- **Spacing:** gap between sequential roots = break-buffer minutes (not a visual min-card gap). New FAB root / sub-goal appends after last end + break; assert time offset and on-screen order.
- **Today start:** schedule/axis start for “today” is now + break buffer, not the configured workday start hour.
- **Schedule:** nested optional empty sub-goals must not hang Create schedule; offsets/parallel packing must match draft axis.
- **Harness:** `stack test command (per tech pack) -d <device> <campaign>/vX/qc_test_N/integration_test.dart` (multi-device needs `-d`); do not rely on multiple `--name` filters in one command; sandbox may block Flutter — run with full permissions. Prefer scripted campaign dart; Mobile MCP only for visual/layout risk. Campaigns must live under `qc_test/` so the integration_test plugin instruments the device.
- After a fix, re-run the campaign dart (+ coupled suites if product code changed). Do not weaken assertions to match broken UI. New durable lessons → that pack’s `experience.md` or `common-experience.md`, and when general, a bullet here.

## When to run

User names a **feature or flow** and invokes this skill / asks for a full QC / integration test&fix plan.

Do **not** use this for:

- New-feature implementation plans → [`/create-spec`](../create-spec/SKILL.md) + [`/spec-implementer`](../spec-implementer/SKILL.md)
- Common changes → [`/implementer`](../implementer/SKILL.md)
- Standalone checkbox bug lists with no QC campaign → [enhance-and-fixbug](../enhance-and-fixbug/SKILL.md) (still use enhance **inside** this skill when a campaign flow fails)

## Output files (campaign only)

| File | Owner | Purpose |
| --- | --- | --- |
| `qc_test/<feature>/v<version>/qc_test_N/test-flows.md` | Agent (from QC gen) | Product-language flows; history for next gen |
| `qc_test/<feature>/v<version>/qc_test_N/plan.md` | Agent | Execute checklist, `[v]` status, coupled parts |
| `qc_test/<feature>/v<version>/qc_test_N/integration_test.dart` | Agent | Runnable campaign IT |

Slug/feature folder: lowercase snake_case (`plan_draft`, `working_calendar`). The campaign folder mirrors the pack: `qc_test/<feature>/` or `qc_test/<group>/<feature>/`, then `v<version>/qc_test_N/`. The group folder has no campaign files. Flat paths below are the default. Search both shapes; if two campaigns share the same leaf name, stop and ask.  
`version` = the living pack `SPEC.md` frontmatter `version:` (fallback `0.0.1`). The pack is `specs/features/<feature>/` or `specs/features/<group>/<feature>/` (the folder that contains `SPEC.md`; search both, and stop if two packs share the leaf name).  
`N` = next integer under that version folder (`qc_test_1`, `qc_test_2`, …).

**Do not** write QC outputs under `.cursor/plans/requirements/`, `.cursor/plans/{slug}-integration-test.plan.md`, or `.cursor/plans/bugfix/`. Those paths are **legacy** for QC. Do not write under `~/.cursor/plans/`. Do not use CreatePlan for QC artifacts.

## Workflow

```
Task Progress:
- [ ] 1. Resolve feature slug + SPEC version; create next qc_test_N folder
- [ ] 2. Explore screens/controllers/entry routes (execution only; no top-level integration_test/*.dart scan)
- [ ] 3. Collect prior test-flows.md → /qc-gen-full-test-flows → write test-flows.md + plan.md
- [ ] 4. Author integration_test.dart for this campaign
- [ ] 5. Execute each flow; on fail → load enhance-and-fixbug (reproduce in this dart); mark [v] when green
- [ ] 6. Handoff: campaign paths, what passed/fixed
```

### 1 — Resolve run folder

1. Map the user phrase to a feature slug (and living pack path). Multi-screen flows still pick a primary feature folder or a snake_case flow name under `qc_test/`.
2. Read living SPEC `version:` (or plan SPEC if that is the source of truth for this run).
3. Create the next run under the campaign folder that mirrors the pack (`qc_test/<feature>/v<version>/qc_test_N/` or `qc_test/<group>/<feature>/v<version>/qc_test_N/`). `N = max existing + 1` in that version folder (start at 1).

### 2 — Explore

Map how a user reaches and uses the feature/flow (for **execution** later — do **not** feed this into the QC sub-agent):

- Prerequisites, routes / shell tabs / app-bar actions
- Controllers, builders, shared widgets
- Edge data known to break things (nested items, optional durations, multi-day, overlaps, long strings)

**Do not** scan top-level stable regression suites (per ARCHITECTURE / tech pack) for “existing coverage to reuse” when planning QC campaigns.

### 3 — Generate flows via `/qc-gen-full-test-flows`

**Do not hand-write primary journeys.** Always generate them with [qc-gen-full-test-flows](../qc-gen-full-test-flows/SKILL.md).

1. Resolve product SPEC path (plan SPEC named by user, else the living pack `SPEC.md`, else product-only stub under the run folder).
2. Collect prior `test-flows.md` under that campaign folder: all runs in the current `v<version>/`; if this is the first run of a new version, also the last run of the previous version folder. Search both shapes when the group is unknown.
3. Spawn QC with **APP-SPEC + feature SPEC + prior test-flows only** (no lib / IMPLEMENTATION / ARCH / PRD / top-level stable regression suites (per ARCHITECTURE / tech pack) / plan.md / dart).
4. Save QC markdown as `test-flows.md`. Write `plan.md` with frontmatter todos + checkboxes from primary / side / intercept / overflow. Add a short **Coupled parts** list from explore (not in the QC prompt).

```yaml
---
name: {Feature or flow} QC test&fix
overview: Campaign qc_test_N for {slug} @ v{version}; run and fix until green.
todos:
  - id: flow-kebab
    content: Short flow title
    status: pending
isProject: false
---
```

```markdown
- [ ] **{Flow title}** — Act as user: {steps}. Expect: {outcome}. ACs: …
```

**How to write tests:** stack testing skills under the active tech pack `skills/` (see pack SKILL.md / ARCHITECTURE) journey examples. Prefer scripted device tests; Mobile MCP only for visual/layout risk.

### 4 — Author `integration_test.dart`

Write the campaign dart in the run folder. Run with:

`stack test command (per tech pack) -d <device> <campaign>/v<version>/qc_test_N/integration_test.dart`

### 5 — Execute; on fail load enhance-and-fixbug

For each unchecked `plan.md` flow, in order:

1. Run the campaign dart (or the named test covering that flow).
2. **If it fails:** load and follow [`/enhance-and-fixbug`](../enhance-and-fixbug/SKILL.md) **only now** (QC mode):
   - Fail-first reproduce is written/adjusted **directly in this run’s** `integration_test.dart` (not under top-level stable stable regression suites (per ARCHITECTURE / tech pack)).
   - Fix production code + noting (`change-log.json` / experience / discovery) per enhance-and-fixbug.
   - Re-run the campaign dart until green; then mark the flow `[v]` / todo `completed`.
   - If the fix affects other parts, re-run coupled regression as enhance requires.
3. Do not weaken assertions to match broken UI.
4. On pass with no bug: mark the flow `[v]` and move on.
5. **Do not** create or update `.cursor/plans/bugfix/`.

Do not mark the campaign done while any planned flow or required regression is red.

If a new failure mode will recur across features, add one bullet under **Testing experience** here (and `common-experience.md` when AGENTS.md applies).

### 6 — Handoff

Tell the user:

- Campaign folder: `qc_test/<feature>/v<version>/qc_test_N/` or `qc_test/<group>/<feature>/v<version>/qc_test_N/`
- Which flows passed; which bugs were fixed via enhance-and-fixbug (in this dart)
- How to refine: edit SPEC (bump version when product changes) → re-run `/qc-test` for a stronger campaign → or re-run failed flows

## Anti-patterns

- Hand-writing primary IT flows instead of calling `/qc-gen-full-test-flows`
- Feeding explore/`app source tree (per ARCHITECTURE)` / PRD / top-level stable regression suites (per ARCHITECTURE / tech pack) into the QC sub-agent
- Writing QC plans under `.cursor/plans/` or using `bugfix/`
- Only happy-path / empty fixtures
- Many thin isolated one-action ITs as the only coverage
- Schedule/handoff green without intercept detail when that exit is in scope
- Feature-only plans when the user named a multi-screen **flow**
- Plan with no execute-and-fix pass
- Greenwashing tests
- Skipping coupled / affected-part reruns after a fix
- Pointing new-feature work here — use **create-spec** + **spec-implementer**
