---
name: test-manual-changes
description: >
  Auto-regression for changes the user made by hand (uncommitted edits in the
  app source, tests and integration tests). Use when the user invokes
  /test-manual-changes or asks to test / regress their manual or IDE edits.
  Inventories the working-tree diff, classifies each change unit, picks the
  lowest tier that proves it, writes or updates tests that pin the user's
  values, runs coupled regression, and reports. Never reverts or restyles the
  user's edits. The active tech pack supplies the change-kind table and recipes.
---

# Test manual changes

The user changed the app by hand (IDE, not the agent). Goal: prove those changes
work, pin them with tests, and catch regressions in coupled code, at the **lowest
tier that is enough**. The user's values are the source of truth: a test expects
what the user chose, not the old value and not the design.

Tiers and device rules: [specs/contracts/test-tiers.md](../../../specs/contracts/test-tiers.md).
Done criteria: [specs/contracts/definition-of-done.md](../../../specs/contracts/definition-of-done.md).
Stack gate: if [ARCHITECTURE.md](../../../ARCHITECTURE.md) (or the contracts) still says **not configured**, stop and tell the user to `/use-tech-spec-pack <pack-id>` (see [README.md](../../../README.md)). The active pack's `skills/test-manual-changes/` (if present) holds the change-kind table, test recipes and commands for this stack. If that skill is missing, stop and say so; do not invent recipes.

## Usage

```
/test-manual-changes                 # all uncommitted changes under the app, test and integration folders
/test-manual-changes <path> [...]    # only these files
```

## Steps

### 1. Inventory (read-only)

Use `git status --porcelain` and `git diff HEAD --stat` limited to the app source, test and integration folders the pack names. Save the diff to a scratch file, not into the project.

- Skip generated files, `artifacts/`, and `specs/` (docs-only edits get the spec check only). Skip the design workspace unless the user asks for it.
- **Never** `git checkout`, `git stash`, `git reset` or reformat the user's edits.

### 2. Group into change units

One unit = one intent in one component, function or file region (for example "chip label style", "row padding", "translated copy for the editor"). Write the unit list down: file, symbol, what changed (old → new value).

### 3. Classify each unit and pick the tier

Pick the **lowest** tier that proves the change, using the pack's change-kind table. Tier 2 and 3 are added only when lower tiers cannot see the problem.

If a unit fits two kinds, take the higher tier. If the kind is unclear, ask the user one question with the unit name, not a guess.

### 4. Write the tests

- Prefer the existing test file that mirrors the changed file. Create a new file beside it only when none exists.
- Name each test for the pinned value, for example "chip label uses the user's size when selected".
- Use the pack's shared harness and recipes.
- Copy parity: every new or changed user-facing string must exist in every locale the app ships. Check with grep; add a missing translation only if the user asked, else report it.
- Integration journeys follow the pack's integration-journey example. Do not write one thin test per one-line change.
- Do not add skip markers or tags to hide a test.

### 5. Run in order, cheapest first

1. The changed unit / widget test files.
2. The quick verify gate (`bash scripts/verify.sh --fast`).
3. Integration tests for tier 2, with the device resolved as in test-tiers.

If a tier-2 device is not online and cannot be started, stop and tell the user: do not claim the flow passed.

Screenshot proof only when the change kind says so (`p`): run the app on the device, capture numbered PNGs under `artifacts/proofs/manual-changes/<slug>/`, and Read each PNG before reporting.

### 6. Triage failures

| Failure looks like | Action |
| --- | --- |
| Old expectation still asserts the value before the user's edit | Update that expectation to the user's value, and list it under "expectations updated" |
| Error: overflow, null check, missing element, lost tap target | A regression in the manual change. Fix the minimal root cause, keep the user's value, and list the production edit under "production edits". If the fix needs a value change, stop and ask |
| Flaky timing / animation | Pump with a fixed duration, not a settle wait on infinite animations; re-run once |
| Failure outside the changed area | Note it under "pre-existing or unrelated"; do not fix it here |

Never weaken an assertion to make it green. Never delete a test.

### 7. Coupled regression

For each changed file, search the tests and integration tests for the changed class, key or string key. Run those test files too. Run the integration files whose surface the change touches. Then run the full gate: `bash scripts/verify.sh`.

### 8. Report

Short, plain, in the final message:

| Unit | Kind | Tier | Tests added / updated | Result |
| --- | --- | --- | --- | --- |

Then, only when non-empty:
- **Expectations updated:** file, test name, old → new.
- **Production edits:** file, what, why (root cause). Empty means none.
- **Open:** missing translations, failures not caused by the change, unresolved questions.
- **Proof paths:** if any.

Verified means `verify.sh` is green and every tier-2 run you claim has a passing log. Do not claim more than that.

## Boundaries

- Do not commit, push or stash. The user decides when to commit.
- Do not write `change-log.json` or SPEC/IMPLEMENTATION edits for the user's manual change. Ask whether they want a log entry (`type: update`, `plan: null`).
- Do not change the design workspace, `specs/contracts/*`, or approved SPECs.
- Do not restyle the user's values to match the design or an older screenshot. Report the gap instead.
