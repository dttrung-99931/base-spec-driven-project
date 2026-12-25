# How we develop (humans + agents)

Short how-to. Agent index: [AGENTS.md](../AGENTS.md). Setup and sync with the base: `/base-spec`.

**`docs/` vs `specs/`:** `docs/` = human background. `specs/` = harness material (contracts, feature packs, plans, fix todos). Agents follow `specs/contracts/` and [ARCHITECTURE.md](../ARCHITECTURE.md).

## 1. Ownership

| Artifact | Owner | Agents may |
| --- | --- | --- |
| `specs/todo-plan.md` | Human | Read; clear after successful `/spec-feature` or `/plan-change` |
| `specs/todo-concerns.md` | Human | Read; add concerns noticed while working. Move an item to `fixes-and-enhancements/` or a plan adjustment when it is ready; do not implement from it directly |
| `specs/plans/NNN-slug/todo-adjustments.md` | Human writes asks | Create the note when the queue finishes; clear it back to the note after a successful adjust |
| Living `specs/features/<name>/SPEC.md` while `draft` | Agent drafts, human reviews | Rewrite via `/spec-feature` (or `respec`) |
| Living SPEC when `approved` | Human | Edit when explicitly instructed, including a finished-plan adjust or a `/quick-fix` checkbox that changes product behavior. A plan changes it only through `--merge`, when finished |
| Living `IMPLEMENTATION.md` while `draft` | Agent drafts, human reviews | Rewrite via `/plan-feature` (or `respec`) |
| Living IMPLEMENTATION when `approved` | Human | Update from the code when a plan is finished. Mid-flight: propose a delta in `progress.md` |
| `specs/plans/NNN-slug/REQUEST.md` | Human | The raw ask. Do not edit |
| Change-plan `SPEC-DELTA.md` + `IMPLEMENTATION.md` | Agent drafts, human approves both in IMPLEMENTATION | Rewrite via `/plan-change` (or `respec`) while `draft` |
| `SPEC-NEXT.md`, `spec-lock.json`, `verification.json` | Script and evaluator | Never edit by hand, except the other-section edits in `SPEC-NEXT.md` that the delta lists |
| `specs/features/<name>/change-log.json` | Agent | Append-only (`feature-impl` / `update` / `bugfix`); last entry editable in the session that wrote it |
| `specs/features/<name>/todo.md` | Agent drafts; human may add | Feature-level follow-ups as `- [ ]` bullets, in up to four sections, keeping only those with content: **Notes for SPEC** and **Notes for IMPLEMENTATION** (written before those docs exist), **Open decisions** (questions and deferred work), and **Scale system** (how the feature grows later: current state, steps, trigger for each). Template: `specs/features/_template/todo.md`. The file can exist before the pack has a `SPEC.md`, to hold notes for a feature that is not specified yet. Tick only when done and verified |
| `specs/features/todo-cross-feature.md` | Agent writes; human may edit | Record what a feature mocks or lacks because another feature is not built (one section per trigger feature). On the trigger feature's finish, move the entries into the dependent plan's `todo-adjustments.md` |
| `ARCHITECTURE.md`, `specs/contracts/*` | Human | Not edit unless instructed |
| `tasks_tracking.json`, `progress.md`, app code, tests | Agent (per task) | Update one task at a time |
| `artifacts/proofs/` | Generated | Create; gitignored |

A feature pack is the folder that contains `SPEC.md`. Default is `specs/features/<name>/`. When the inbox or the user names a group, the pack is `specs/features/<group>/<name>/`. The group folder has no `SPEC.md`. The leaf name stays the feature slug. Flat paths in the table above are that default.

## 2. New feature

1. Write intent in `specs/todo-plan.md`.
2. `/spec-feature` (or `/spec-feature @docs/PRD/<feature>.md`, which leaves the PRD as it is) → review the pack `SPEC.md` (`specs/features/<name>/`, or `specs/features/<group>/<name>/` when the inbox names a group) → set `status: approved`.
3. `/plan-feature specs/features/<name>/SPEC.md` → review living IMPLEMENTATION, including **Guidance skills** → set `status: approved`.
4. `/implement` runs all tasks one after another and reports once at the end (`/implement one` runs a single task and reports). Each task is test-first and ends as `implemented`. Then `/verify-implementation` has a fresh sub-agent, which has not seen the build, grade every AC against real test runs and the running app. Failures go back for a fix, up to 3 rounds; passes become `verified`. Your report lists the verdict per AC. To skip this check for a small change or a prototype, set `verify_implementation: false` in the IMPLEMENTATION frontmatter when you approve it (default `true`). Each built task appends `change-log.json` (`type: feature-impl`). When every task is closed, copy `.agents/skill-templates/feature-<leaf>/SKILL.md` to `.agents/skills/feature-<leaf>/SKILL.md` (`<leaf>` is the folder that contains `SPEC.md`) and point it at that pack. Leave an existing skill in place. Skip the copy if the queue stopped on `blocked`.
5. Mid-flight changes: the agent proposes a delta in `progress.md` and blocks the task. You edit the document (SPEC for a new feature, `SPEC-DELTA.md` for a change), or have it redone with `/spec-feature respec` and/or `/plan-feature respec`.
6. Adjust a finished plan: write the asks in `specs/plans/NNN-slug/todo-adjustments.md` (created when the queue finishes), then tell the agent to adjust that plan. This can be a later chat. The agent reads that file and does not invent asks from the chat. If the file is only the note, it stops. The ask is an explicit product request and its own approval: the agent writes a spec delta for the batch, shows it to you, implements in the same turn, and merges it into the SPEC when the asks are done. Do not stop because the ask conflicts with the current approved AC. `ADJUSTMENTS.md` records shipped concerns, one heading each. `progress.md` gets one pointer only: `### YYYY-MM-DD — adjustments at ADJUSTMENTS.md`. Each tweak re-runs the full plan gate, and `/verify-implementation` grades the ACs it touches. A small UI tweak does not capture screenshots; a big change or an explicit proof ask does. The original UI queue still has one proof task. After a successful adjust, the inbox returns to the note.

Cross-feature follow-ups: when a feature is built before another feature it depends on (for example product detail shows a mock available quantity until inventory exists), the plan notes it in IMPLEMENTATION under **Cross-feature**, and when the queue finishes `/implement` adds an entry to `specs/features/todo-cross-feature.md` under the trigger feature. When the trigger feature is implemented and every task is closed, the agent moves its entries into each dependent plan's `todo-adjustments.md`, tells you briefly, and asks whether to adjust now. If you say no, nothing else happens; adjust later. A change plan does the same. `/spec-feature` and `/quick-fix` do not use this file.

Product SPECs can be drafted before a tech pack; do not run `/implement` until a pack is in place (`/base-spec init <pack-id>`).

## 2a. UI design (`/ui-design`, optional, first step)

Design comes before the SPEC. Flow: draft the PRD feature → `/ui-design` → look at the UI, adjust → once you are happy, `/ui-design update-prd` → the PRD feature doc now matches the design → write or update the SPEC later (`/spec-feature`, `/plan-change`).

- `/ui-design <description>` designs from a description.
- `/ui-design @docs/PRD/<actor>/<feature>.md [notes]` designs a new feature from its PRD draft.
- `/ui-design @<SPEC.md> [notes]` changes an existing feature. The agent also reads its IMPLEMENTATION, experience, and prior design notes.
- `/ui-design update-prd @<design-notes or PRD>` is run only when you say the design is okay. It shows the delta, then writes the design decisions into the PRD.

Each iteration updates the feature's `design-notes.md` (feature intent, screens and states, behavior, notes and decisions, changes, PRD/SPEC impact, integration), so the information stays beside the UI code. The skill is standalone: `/spec-feature`, `/plan-feature`, `/plan-change`, and `/mirror-feature` do not read it, and you point them at the notes yourself. Where the workspace lives and how it runs comes from the tech pack's `skills/ui-design/` (for `nestjs-react`, the React project in `design/`; a Flutter pack would use `lib/design/`).

## 2b. Existing feature (`/mirror-feature`)

For a feature that is built but has no SPEC. `/mirror-feature <name>` writes the SPEC from current behavior; you approve it. It then writes IMPLEMENTATION from current code; you approve it. That is all: no plan, no tasks, no app edits.

`/mirror-feature <name> with-tests` adds a plan whose tasks only write tests that lock today's behavior; run it with `/implement`. A real bug it finds goes to `specs/fixes-and-enhancements/`, not into the code. Use it before a refactor or a big change.

## 3. Change to an existing feature (`/plan-change`)

One review, for a complex change to an existing feature or for repo work that is not a feature (app icon, enable a platform, tooling). Small fixes stay on `/quick-fix`.

1. Write the change in `specs/todo-plan.md`.
2. `/plan-change` → review `SPEC-DELTA.md` (which ACs are added, modified, or removed) and `IMPLEMENTATION.md` in the plan folder → set `status: approved` in IMPLEMENTATION. That approves both.
3. `/implement`. It builds and checks against `SPEC-NEXT.md` (the feature SPEC with the delta applied) and appends `change-log.json` (`type: update`).
4. When every task is closed, the delta merges into the feature SPEC and the version goes up. The feature's IMPLEMENTATION is updated from the code. If a task is `blocked`, nothing merges and the SPEC keeps describing what exists.
5. To adjust afterwards, write in that plan's `todo-adjustments.md` and ask. Each batch gets its own delta (`SPEC-DELTA-2.md`, …) and its own merge.

```
specs/plans/012-filter-by-date/
  REQUEST.md           what you asked
  SPEC-DELTA.md        what changes in the feature SPEC      ← review
  IMPLEMENTATION.md    how it will be built                  ← review, approve
  SPEC-NEXT.md         SPEC + delta, only while building
  tasks_tracking.json  verification.json  progress.md
```

`specs/features/` says what the product does now. `specs/plans/` says what was asked and when. If the feature SPEC was edited in the same place while a plan was running, the merge stops and asks you.

## 3a. Manual edits (`/test-manual-changes`)

Use it after you edit the app by hand (IDE) and want those edits pinned by tests before you commit. The agent inventories the uncommitted diff, groups it into change units, writes the lowest-tier test that proves each one, runs coupled regression, and reports. It does not change your values and does not commit.

```
/test-manual-changes                 # all uncommitted changes
/test-manual-changes <path> [...]    # only these files
```

## 4. Bug / enhancement list

Checklists in `specs/fixes-and-enhancements/<feature>/todo.md` or `todo-common.md`.

```
/quick-fix
```

On done: remove the todo line; append `change-log.json` with `plan: null` and `type` by intent — `bugfix` when correcting broken behavior, `update` for enhances / desired-new-behavior (same rule as harness-core). Do not default every quick-fix item to `bugfix`. A bug that restores SPEC compliance fixes code only, unless the checkbox says the SPEC is wrong. An enhance (or any checkbox that changes desired product behavior) updates living SPEC and IMPLEMENTATION to match the ask, bumps SPEC `version` when ACs, flows, or scope change, summarizes that delta, then implements. Do not stop because the checkbox conflicts with the current approved AC. QC fail-fix still matches the current SPEC and does not rewrite it.

Tier tokens and proof rules: [specs/contracts/test-tiers.md](../specs/contracts/test-tiers.md).

## 5. Definition of Done

Before `"verified"` / done: [specs/contracts/definition-of-done.md](../specs/contracts/definition-of-done.md) and `/test-proof`.

| Status | Set by | Means |
| --- | --- | --- |
| `implemented` | The building agent | Gate green, tests written first, proofs read. Final status when `verify_implementation: false` |
| `verified` | The main agent, from `/verify-implementation` verdicts only | A separate evaluator passed every AC the task cites |
| `blocked` | The main agent | Needs you: missing device, unclear AC, or still failing after 3 rounds |

A task is **closed** when it is `verified`, or `implemented` in a plan with `verify_implementation: false`. Only you change that field. You can set it back to `true` later and run `/verify-implementation NNN-slug` on the finished code.

`scripts/check_specs.py` (run by `verify.sh`) rejects a `verified` task without a passing verdict. Plans without `"schema_version": 2` keep the old rules. In Claude Code, a Stop hook (`.claude/settings.json`) reminds the agent once when it edited app source and `verify.sh` has not passed since.

## 6. Commands

```bash
bash scripts/init.sh
bash scripts/verify.sh
bash scripts/verify.sh --fast
python3 scripts/check_specs.py --delta NNN-slug   # AC changes since you approved the SPEC
python3 -m unittest discover -s scripts/tests     # after editing scripts/
```

Exact stack gates come from the plugged-in tech pack’s scripts and contracts.

## 7. Folder map

`docs/` is human background (this guide, the PRD, the technical design). `specs/` is agent harness material: contracts, feature packs, plans, fix checklists. Agents skim `docs/` for context, but follow `specs/contracts/` and `ARCHITECTURE.md`.

After a fix or a plan merge, keep living docs in step: a changed entry point or test path updates the feature's `IMPLEMENTATION.md`; a recurring mistake or easy-to-miss behavior goes in `experience.md` (not a copy of an AC); finished work appends `change-log.json` by intent (`feature-impl`, `update`, `bugfix`).


See [AGENTS.md — Directory map](../AGENTS.md#directory-map).
