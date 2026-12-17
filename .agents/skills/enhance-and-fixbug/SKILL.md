---
name: enhance-and-fixbug
description: >
  Quick fixes of an existing feature when the user invokes /enhance-and-fixbug
  or says "fix these". For tier ≥ 1, use TDD: write/run failing tests first
  (reproduce the bug, or assert the desired enhance), then change production
  code until green. "- [ ]" defaults to tier 1. "- [ ]0" writes no new tests
  but still runs existing regression when the change may affect coupled parts.
  The tier is the highest test level that must be reached; what each tier
  means, its run target, and how proof is captured come from the active tech
  pack's test-tiers contract (specs/contracts/test-tiers.md). On the tiers that
  allow it, an optional trailing "p" requires proof screenshots (Read the PNGs
  to verify before marking done). Never imply proof unless "p" is written.
  Lower-level tests may be skipped when not needed. After the TDD loop (or
  after the code change for tier 0), run existing regression tests on
  coupled/affected parts and fix any failures. Do not plan the fix and do not
  use feature-plan-scaffold. When an item is finished, remove its checkbox
  line from the feature todo.md (or todo-common.md) and append a change-log
  entry: type `bugfix` for bugs, `update` for enhances (plan: null).
  Experience notes are agent knowledge, not a copy of a SPEC/AC change (see
  Done criteria). Also loaded in-session by /qc-test only when a campaign flow
  fails (QC mode: fail-first in that run’s campaign test file).
---

# Enhance and fix

Quick bug fixes **and** enhancements of an existing feature (or cross-feature). Say each item's tier. For **tier ≥ 1**, start with **fail-first tests** (TDD), then fix/implement until green. Tier 0 may edit production code immediately.

Runs when the user invokes `/enhance-and-fixbug` or says "fix these". Also loaded by [`/qc-test`](../qc-test/SKILL.md) **only when a campaign flow fails** (see **QC mode** below). Do not use feature-plan-scaffold. Do not invent a plan folder for quick fixes — use `/implementer` when the user wants a reviewed plan first. Fix checklists live under:

| List                   | Path                                             |
| ---------------------- | ------------------------------------------------ |
| Single feature         | `specs/fixes-and-enhancements/<feature>/todo.md` |
| Cross-feature / shared | `specs/fixes-and-enhancements/todo-common.md`    |

Prefer the paths above. Legacy `specs/_old/fixes/` may still appear for old items — finish where the user pointed. **`/qc-test` must not create or update `bugfix/`.**

## Stack gate (before implement / verify)

If [ARCHITECTURE.md](../../../ARCHITECTURE.md) (or `scripts/verify.sh` / stack contracts) still says **not configured**, **stop**. Tell the user to `/use-tech-spec-pack <pack-id>` (see [README.md](../../../README.md)). Do not invent a stack.

## QC mode (from `/qc-test`)

When this skill is loaded because a `/qc-test` campaign failed (or the item/path points at a file under `qc_test/`):

1. **Fail-first** reproduce is written or tightened **directly in that run’s campaign test file** (`qc_test/<feature>/` or `qc_test/<group>/<feature>/`, then `v…/qc_test_N/`) — do **not** require a new file under the stable regression suites.
2. Run that file with the pack’s test command; confirm fail for the right reason; fix production code until green.
3. **Noting** still applies (`change-log.json` / experience / discovery). A `todo.md` checkbox is **not required** for same-session QC (optional if already written).
4. After green, return control to `/qc-test` to resume `plan.md`.
5. See [qc_test/README.md](../../../qc_test/README.md) for the two-layer IT model.

Non-QC todos are unchanged: tier ≥ 2 still prefers the stable regression suites unless the bullet names a `qc_test/` file.

## Session start (required)

Apply **session-startup loading rules** (conditional — skip ARCH/full contracts for isolated chrome). Then:

1. Resolve the todo source:
   - **Feature list:** `<feature>` from `specs/fixes-and-enhancements/<feature>/todo.md` (or the bullet text).
   - **Common list:** path is `todo-common.md` — identify **all affected features** from the bullet (and `app source tree (per ARCHITECTURE)shared` if named). Prefer putting single-feature work in that feature’s `todo.md` instead.
2. Read living knowledge packs **when first touching each affected feature in this session** (skip if already loaded) — prefer the `feature-<name>` skill; pack is a fast overview; then Grep if needed. A pack is the folder that contains `SPEC.md`: `specs/features/<feature>/` or `specs/features/<group>/<feature>/`. The group folder has no `SPEC.md`. The leaf name is the feature slug. Search both shapes; if two packs share the same leaf name, stop and ask. These files sit beside that `SPEC.md`:
   - `SPEC.md`
   - `IMPLEMENTATION.md`
   - `change-log.json` (skim latest entries)
   - `experience.md`
3. **Classify the item** (same Bug vs Enhance split as Testing below) — this sets the change-log `type`. The checkbox is an explicit human product ask:
   - **Bug** that restores SPEC compliance: fix code to match the SPEC. Do not rewrite the SPEC unless the checkbox itself says the SPEC or an AC is wrong.
   - **Enhance**, or any checkbox that changes desired product behavior: update living SPEC and IMPLEMENTATION to match the ask. Bump living SPEC `version` when ACs, flows, or scope change. Summarize that doc delta in the reply, then implement. Do not stop because the ask conflicts with the current approved AC.
   - **QC mode** (below): fail-fix toward the current SPEC. Do not rewrite the SPEC from a QC failure. If the failure implies a product change, stop and ask.

## Change-log type (required)

Do **not** default every `/enhance-and-fixbug` item to `bugfix`. Pick by intent:

| Item intent                                              | `type`   | Typical signal                                         |
| -------------------------------------------------------- | -------- | ------------------------------------------------------ |
| **Bug** — current behavior is wrong / broken / regresses | `bugfix` | “does not…”, “broken”, “incorrect”, QC fail reproduce  |
| **Enhance** — desired new or changed behavior / chrome   | `update` | “replace…”, “add…”, “show… instead”, polish, AC change |

QC mode fail-fix → `bugfix`. Direct prompt work with no plan skill uses the same table (`plan: null`). `/implementer` still owns planned `update` entries with a plan slug.

## Done criteria (per item)

When the item’s tests (+ proof if `p`) and regression are green:

1. **Delete the task line** from the todo file (do **not** mark `[v]`). In **QC mode** with no todo line, skip this step and return to `/qc-test`.
2. **Append** a change-log entry (`plan: null`, `tier` from the checkbox, `type` from **Change-log type** above). Feature todo → that feature’s log; `todo-common.md` → each **affected** feature’s log (same entry; note `todo-common` in `notes`). Put SPEC/AC changes in `spec_impact`; implementation-only map/path changes in `impl_impact`. Same-session edits of that unfinished entry use the last-entry mutability rule.
3. **Update** `IMPLEMENTATION.md` for each affected feature when paths moved — keep Entry / Tests / Coupled current. Append navigation/lookalike lessons under `experience.md` `## Source discovery` (brief, rule + `Ex:`). Skip pure chrome with no map change.
4. **Experience — not a SPEC mirror.** Product ACs and flow changes go only in the living SPEC (`version:` bump) and `change-log.json` `spec_impact` (step 5). Do **not** copy that change into `experience.md`.
   Add a note when it helps the next agent and is not already an AC: a recurring mistake, a best practice, or feature knowledge that is easy to get wrong (lookalike surface, hidden caller, a flag that must not be cleared on the wrong path). One or two lines: behavior rule, then `Ex:` of the mistake or the case that taught it. Feature-local → that feature’s `experience.md`; cross-cutting / `todo-common.md` → `specs/features/common-experience.md`. Lookalike path lessons go under `## Source discovery`. Extend an existing note instead of adding a near-duplicate. Skip when the SPEC already says the same thing.
5. When product ACs/flows change, bump living SPEC `version:` and record the change in `spec_impact`. Summarize the SPEC/IMPLEMENTATION delta in the reply when those docs change.

Canonical tier / proof rules: [specs/contracts/test-tiers.md](../../../specs/contracts/test-tiers.md) (from the active tech pack). This skill stays stack-neutral: it defines the checkbox token and the TDD loop; the pack defines what each tier means and how to run it.

The number on the checkbox is the tier. After `]`, parse: **tier digit** → **optional pack suffix** (a pack may define extra letters, e.g. a run target; see the pack contract) → **optional trailing `p`** (proof). No number means tier 1. Do not raise it because the wording sounds like behavior, and do not lower it because the wording sounds like copy. Another screen is in scope only when the bullet names it. Never imply proof unless `p` is written on the token.

```
- [ ]0 Add some padding to the product list header
- [ ]  Change a value the service owns
- [ ]1 Change some behavior
- [ ]2 Fix a flow that needs the full stack
- [ ]2p Same, plus proof screenshots
```

- `- [ ]0` is tier 0
- `- [ ]` and `- [ ]1` are tier 1
- `- [ ]2`, `- [ ]3` are higher tiers, **if the active pack defines them**. A pack with no tier 3 (this repo) rejects `3`: ask the user which defined tier they meant.
- `p` after a tier is proof. Valid only on the tiers the pack allows (see its contract). Ignore a trailing `p` elsewhere.

A list can mix tiers.

## Tiers

The tier is the **highest test level that must be reached**, not a mandate to write every lower level. Core meaning:

| Tier | Ceiling (must reach)                                                         |
| ---- | ---------------------------------------------------------------------------- |
| 0    | Code only — no new tests; still regress coupled parts when needed            |
| 1+   | Defined by the active tech pack (`specs/contracts/test-tiers.md`); default is 1 |

**Skip lower levels when they are not needed.** Examples:

- Behavior bug best covered by a higher-level flow → write only that level (skip the lower ones).
- Pure logic → the lowest level that exercises it is enough.
- Pure UI copy/layout → the cheapest level that can assert it.

Still write a lower-level test when it clearly fits and is cheap (e.g. a small pure helper). Prefer the thinnest set that reaches the tier ceiling.

**Run targets.** Commands, environments (e.g. Docker, a browser, a device), and what to do when a target is missing come from the pack contract and the pack's skills. If the required target is unavailable, **stop** and tell the user. Do not fall back to a lower or different target.

## Proof (`p`)

Only when the token ends with `p` on a tier that allows it. Never run proof unless `p` is written.

**Output path:** `artifacts/proofs/$group/$task/`

- `$group` — feature folder name (from `…/<feature>/todo.md`), or `common` when the item is from `todo-common.md`.
- `$task` — short filesystem-safe kebab-case slug from that checkbox line’s text (drop the `- [ ]…` token; truncate if very long).

Create the directory if missing. Write PNGs there (gitignored via `artifacts/*`). Prefer the **test-proof** skill for the capture + Read loop; the capture command comes from the active tech pack.

1. Finish the item’s TDD loop + regression first.
2. Put the fixed UI on screen the way the pack says (app running).
3. Capture as many numbered shots as needed (`01-…`, `02-…`) for multi-screen / multi-state fixes. Pass PNGs to **Read** as-is.
4. **Read** each PNG and verify the fix looks done (overflow, wrong state, unfinished UI). If not, fix code, re-capture, re-check.
5. Show the proof images to the user. Do **not** remove the todo line until proof passes that visual check.
6. Do not write new tests solely for proof.

## Testing (TDD)

**Tier ≥ 1 is fail-first.** Do **not** change production code for the item until the new tests have failed for the right reason. Tier 0 skips new tests and may edit code immediately. **Do not mark the item finished while any test you ran is failing** — including regression. If the token has `p`, also complete Proof (`p`) before removing the line.

**Why reproduce first:** a failing test forces the agent to recreate the bug (or missing enhance) successfully. Once reproduced, the agent sees a clear picture and scenario of the issue and can find the real cause — instead of only reading production code and guessing.

| Case                   | Fail-first behavior                                                                                                                              |
| ---------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Bug** (tier ≥ 1)     | Write a test at the tier’s level that **reproduces the reported bug** and fails for the right reason. Only then diagnose and fix production code until it passes. |
| **Enhance** (tier ≥ 1) | Write tests that assert the **desired new behavior** first (they must fail against current code). Then implement until they pass.                |
| **Tier 0**             | No new tests; edit code; still run coupled regression when needed.                                                                               |

Per item (one at a time):

1. Choose which levels are needed, as long as the tier ceiling is met. Tier 0: skip to step 5 (edit code), then regression.
2. **Write** only those tests for this change (tier ≥ 1). Open an existing test file only to match its harness or add a case for **this** item.
3. **Run** them and confirm they **fail for the right reason** (bug reproduced, or enhance not yet present). Set up the run target first per the pack contract. If they already pass, the assertion is wrong or the bug is gone — stop and re-check before coding.
4. **Diagnose** from the failure, then change **production code** only. Re-run until the new tests are green. Do **not** weaken or rewrite the new test to match a still-broken outcome.
5. **Regression (all tiers, including 0):** From the files you changed, list **coupled parts** that could break (shared components, services, models, routes, i18n keys, other features that import or call the same code). Run **existing** test files for those parts — do not write a full new suite survey. In QC mode also run the active campaign test file. Skip regression when the change is strictly local and nothing else shares it.
6. **If regression fails, fix it too** — adjust production code (or the original fix) until regression passes. Re-run the failed file(s) and your fix tests (if any). Do not weaken or delete regression tests to get green unless the test is wrong and the product behavior is correct.
7. **Living SPEC version:** if the fix changes product ACs / flows in that pack’s `SPEC.md`, bump frontmatter `version:` (PATCH/MINOR/MAJOR per `/create-spec` living SPEC version rules) and record it in `change-log.json` `spec_impact`.
8. **Proof (only if the token has `p`):** Follow Proof (`p`).

Stack-specific rules (strings/i18n files, test locations, helpers) live in the active tech pack's `skills/`. Do not read comprehensive testing skills first; do not re-audit the whole repo.

**Tier 0.** Do not write new tests. Still run existing regression tests when the change may impact coupled/shared parts; skip regression only when the edit is strictly local.

## Examples

**`- [ ]0` "Add padding to the list header."** Enhance. Change the code. No new test. Skip regression if the padding is local to that component. Remove the line; append `type: update`.

**`- [ ]0` "Rename a shared helper used by two features."** Enhance/refactor. Change the code. No new test. Regression: run existing tests of both features that use the helper. Append `type: update`.

**`- [ ]` / `- [ ]1` "A computed total ignores the discount."** Bug. Write a test at the tier-1 level that fails because the discount is ignored; then fix production code until green. Regression: existing tests of coupled code if shared logic changed. Append `type: bugfix`.

**`- [ ]2` "Creating an item does not redirect after save."** Bug. Write a tier-2 test per the pack that reproduces it. If the run target is missing, stop and tell the user. Fix until green, then regression on coupled features. Append `type: bugfix`.

**`- [ ]2` "Order card: replace status badge with time text."** Enhance (AC change). Fail-first assert the desired UI; implement; append `type: update` (+ SPEC version in `spec_impact` when ACs change).

**QC mode:** `/qc-test` campaign fails on a flow in `qc_test/<feature>/v0.0.1/qc_test_2/`. Load this skill; tighten the fail-first assertion in **that** campaign test file; fix product code; append `type: bugfix`; return to `/qc-test`. Do not add a parallel case under the stable regression suites unless graduating a durable CI invariant.

**`- [ ]2p` "… and show proof."** Same TDD as tier 2, then capture proof per the pack into `artifacts/proofs/$group/$task/`, Read PNGs, fix if visuals fail, show shots before removing the line.
