---
name: enhance-and-fixbug
description: >
  Quick fixes of an existing feature when the user invokes /enhance-and-fixbug
  or says "fix these". For tier ≥ 1, use TDD: write/run failing tests first
  (reproduce the bug, or assert the desired enhance), then change production
  code until green. "- [ ]" defaults to tier 1 (unit/widget ceiling). "- [ ]0"
  writes no new tests but still runs existing regression when the change may
  affect coupled parts.     "- [ ]2" must reach integration (default: Android
    emulator already online); optional device suffixes 2a/2m/2w/2ar select the
  run target. If no matching device is online, stop and tell the user — never
  launch an emulator from the agent shell.
  "- [ ]3" must reach Mobile MCP. On tiers 2 and 3 only, an optional trailing
  "p" requires proof screenshots via flutter screenshot (Read the PNGs to
  verify before marking done). Never imply proof unless "p" is written.
  Lower-level tests may be skipped when not needed. After the TDD loop (or
  after the code change for tier 0), run existing regression tests on
  coupled/affected parts and fix any failures. Do not plan the fix and do not
  use feature-plan-scaffold. When an item is finished, remove its checkbox
  line from the feature todo.md (or todo-common.md) and append a change-log
  entry: type `bugfix` for bugs, `update` for enhances (plan: null).
  Experience notes are agent knowledge, not a copy of a SPEC/AC change (see
  Done criteria). Also loaded in-session by /qc-test only when a campaign flow
  fails (QC mode: fail-first in that run’s qc_test_N/integration_test.dart).
---

# Enhance and fix

Quick bug fixes **and** enhancements of an existing feature (or cross-feature). Say each item's tier. For **tier ≥ 1**, start with **fail-first tests** (TDD), then fix/implement until green. Tier 0 may edit production code immediately.

Runs when the user invokes `/enhance-and-fixbug` or says "fix these". Also loaded by [`/qc-test`](../qc-test/SKILL.md) **only when a campaign flow fails** (see **QC mode** below). Do not use feature-plan-scaffold. Do not invent a plan folder for quick fixes — use `/implementer` when the user wants a reviewed plan first. Fix checklists live under:

| List | Path |
| --- | --- |
| Single feature | `specs/fixes-and-enhancements/<feature>/todo.md` |
| Cross-feature / shared | `specs/fixes-and-enhancements/todo-common.md` |

Prefer the paths above. Legacy `specs/_old/fixes/` or historical `.cursor/plans/bugfix/` may still appear for old items — finish where the user pointed. **`/qc-test` must not create or update `bugfix/`.** Do not write new QC trackers under `.cursor/plans/`.


## Stack gate (before implement / verify)

If [ARCHITECTURE.md](../../../ARCHITECTURE.md) (or `scripts/verify.sh` / stack contracts) still says **not configured**, **stop**. Tell the user to `/use-tech-spec-pack <pack-id>` (see [README.md](../../../README.md)). Do not invent a stack.

## QC mode (from `/qc-test`)

When this skill is loaded because a `/qc-test` campaign failed (or the item/path points at `qc_test/.../integration_test.dart`):

1. **Fail-first** reproduce is written or tightened **directly in that run’s** `integration_test.dart` (`qc_test/<feature>/` or `qc_test/<group>/<feature>/`, then `v…/qc_test_N/`) — do **not** require a new file under top-level stable stable regression suites (per ARCHITECTURE / tech pack).
2. Run that dart (`stack test command (per tech pack) -d <device> qc_test/.../integration_test.dart`); confirm fail for the right reason; fix production code until green.
3. **Noting** still applies (`change-log.json` / experience / discovery). A `todo.md` checkbox is **not required** for same-session QC (optional if already written).
4. After green, return control to `/qc-test` to resume `plan.md`.
5. See [qc_test/README.md](../../../qc_test/README.md) for the two-layer IT model.

Non-QC todos are unchanged: tier 2 still prefers top-level stable regression suites (per ARCHITECTURE / tech pack) unless the bullet names an `qc_test/` dart.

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

| Item intent | `type` | Typical signal |
| --- | --- | --- |
| **Bug** — current behavior is wrong / broken / regresses | `bugfix` | “does not…”, “broken”, “incorrect”, QC fail reproduce |
| **Enhance** — desired new or changed behavior / chrome | `update` | “replace…”, “add…”, “show… instead”, polish, AC change |

QC mode fail-fix → `bugfix`. Direct prompt work with no plan skill uses the same table (`plan: null`). `/implementer` still owns planned `update` entries with a plan slug.

## Done criteria (per item)

When the item’s tests (+ proof if `p`) and regression are green:

1. **Delete the task line** from the todo file (do **not** mark `[v]`). In **QC mode** with no todo line, skip this step and return to `/qc-test`.
2. **Append** a change-log entry (`plan: null`, `tier` from the checkbox, `type` from **Change-log type** above). Feature todo → that feature’s log; `todo-common.md` → each **affected** feature’s log (same entry; note `todo-common` in `notes`). Put SPEC/AC changes in `spec_impact`; implementation-only map/path changes in `impl_impact`. Same-session edits of that unfinished entry use the last-entry mutability rule.
3. **Update** `IMPLEMENTATION.md` for each affected feature when paths moved — keep Entry / Tests / Coupled current. Append navigation/lookalike lessons under `experience.md` `## Source discovery` (brief, rule + `Ex:`). Skip pure chrome with no map change.
4. **Experience — not a SPEC mirror.** Product ACs and flow changes go only in the living SPEC (`version:` bump) and `change-log.json` `spec_impact` (step 5). Do **not** copy that change into `experience.md`.
   Add a note when it helps the next agent and is not already an AC: a recurring mistake, a best practice, or feature knowledge that is easy to get wrong (lookalike surface, hidden caller, a flag that must not be cleared on the wrong path). One or two lines: behavior rule, then `Ex:` of the mistake or the case that taught it. Feature-local → that feature’s `experience.md`; cross-cutting / `todo-common.md` → `specs/features/common-experience.md`. Lookalike path lessons go under `## Source discovery`. Extend an existing note instead of adding a near-duplicate. Skip when the SPEC already says the same thing.
5. When product ACs/flows change, bump living SPEC `version:` and record the change in `spec_impact`. Summarize the SPEC/IMPLEMENTATION delta in the reply when those docs change.

Canonical tier / device / proof rules: [specs/contracts/test-tiers.md](../../../specs/contracts/test-tiers.md). The sections below stay as the operational cheat sheet for checkbox tokens.

The number on the checkbox is the tier. After `]`, parse: **tier digits** → **optional device letters** (tier 2 only; see below) → **optional trailing `p`** (tiers 2 and 3 only; proof). No number means tier 1. Do not raise it because the wording sounds like behavior, and do not lower it because the wording sounds like copy. Another screen is in scope only when the bullet names it. Never imply proof unless `p` is written on the token.

```
- [ ]0 Add some padding to the goals calendar
- [ ]  Change a value the controller owns
- [ ]2 Change some behavior
- [ ]2w Run this integration on web
- [ ]2p Integration + proof screenshots
- [ ]3p Mobile MCP + proof screenshots
```

- `- [ ]0` is tier 0
- `- [ ]` and `- [ ]1` are tier 1
- `- [ ]2`, `- [ ]2a`, `- [ ]2m`, `- [ ]2w`, `- [ ]2ar` are tier 2 (device from suffix; see below)
- `- [ ]2p`, `- [ ]2ap`, `- [ ]2mp`, `- [ ]2wp`, `- [ ]2arp` are tier 2 + proof
- `- [ ]3` is tier 3
- `- [ ]3p` is tier 3 + proof

`p` is valid only on tiers **2** and **3**. Do not treat `0p` / `1p` as proof — ignore a trailing `p` on those tiers (or treat as the tier without proof).

A list can mix tiers.

## Tiers

The tier is the **highest test level that must be reached**, not a mandate to write every lower level.

| Tier | Ceiling (must reach) |
|------|----------------------|
| 0 | Code only — no new tests; still regress coupled parts when needed |
| 1 | Unit and/or widget (default when no number) |
| 2 | Integration — normally top-level stable regression suites (per ARCHITECTURE / tech pack); **QC mode** uses `qc_test/.../integration_test.dart` by path |
| 3 | Mobile MCP on the running app |

**Skip lower levels when they are not needed.** Examples:

- Behavior bug best covered by an integration flow → tier 2 may be integration only (skip unit/widget).
- Pure controller logic → tier 1 may be unit only (skip widget).
- Pure UI copy/layout → tier 1 may be widget only (skip unit).
- Visual-only on device → tier 3 may be Mobile MCP only if lower levels add nothing useful.

Still write a lower-level test when it clearly fits and is cheap (e.g. a small pure helper). Prefer the thinnest set that reaches the tier ceiling.

**Tier 3.** Reach Mobile MCP. Follow the emulator skill (`test_view_interact_with_flutter_app_on_emulator`). One Mobile MCP session covers every tier-3 item, then close the flutter process. Do not use the e2e-testing MCP unless the user asks. Add integration / unit / widget only when useful.

## Tier 2 device target

Only for tier 2. Parse the token after `]`: digits = tier; optional letters = device; optional trailing `p` = proof (strip `p` before resolving device). Unit/widget under `test/` stay on the host (no `-d`). Integration: `stack test command (per tech pack) -d <id> integration_test/...` **or**, in QC mode / when the bullet names it, `stack test command (per tech pack) -d <id> qc_test/.../integration_test.dart`.

| Token | Target | If missing |
|-------|--------|------------|
| `2` (default) | Android **emulator** (not a real device) | **Stop**; tell the user no Android emulator is online — do **not** launch one |
| `2a` | Android **emulator** | Same as `2` |
| `2ar` | Android **real device** only (USB/wireless — never an emulator) | **Stop**; tell the user to connect a real Android device |
| `2m` | macOS | **Stop**; tell the user macOS is unavailable |
| `2w` | Web (Chrome) | **Stop**; tell the user no web device is available |

Same mapping with `p` (`2p`, `2ap`, `2arp`, `2mp`, `2wp`). Do **not** fall back to another platform (e.g. no macOS/Chrome for `2`). Regression `integration_test/` uses the same device target.

### Resolve device (exact)

**Same chat, same token:** If this conversation already resolved a device id for this tier token (`2`, `2a`, `2ar`, `2m`, `2w` — `p` does not change the target) and that check or a later run on it succeeded, **reuse that id**. Do **not** list devices again. Pass `-d <remembered-id>` for the next integration test, screenshot, or other work on that target (`/enhance-and-fixbug`, `/qc-test`, or any other device run).

Re-list only when this chat has no successful id for this token yet, the token’s target changed (for example `2` → `2w`), or a later command fails because that device is gone.

**1. List running devices** (only when reuse does not apply):

```bash
stack CLI (see ARCHITECTURE / scripts) devices
```

Match the token:

| Token | Accept a line that… |
|-------|---------------------|
| `2` / `2a` | has `• emulator-` **or** ends with `(emulator)` and is `android-*` |
| `2ar` | is `android-*` and is **not** an emulator (no `(emulator)` / no `emulator-` id) |
| `2m` | `macos` |
| `2w` | `chrome` (or another web device) |

Use that device id (middle column, e.g. `emulator-5554`) for `-d`.

**2. No match for the token:** **stop immediately** and tell the user which target is missing (e.g. “no Android emulator online for tier `2` — please start one in your terminal, then say when ready”). Do **not** run any emulator launch command from the agent shell (agent shells kill the AVD on exit). Do not poll, boot, or fall back to another platform.

## Proof (`p`)

Only when the token ends with `p` on tier **2** or **3**. Never run proof unless `p` is written.

**Output path:** `artifacts/proofs/$group/$task/`

- `$group` — feature folder name (e.g. `plan_draft` from `…/plan_draft/todo.md`), or `common` when the item is from `todo-common.md`.
- `$task` — short filesystem-safe kebab-case slug from that checkbox line’s text (drop the `- [ ]…` token; truncate if very long). Example: `- [ ]2p Hide day mode in goal calendar` → `hide-day-mode-in-goal-calendar`.

Create the directory if missing. Write PNGs there (gitignored via `artifacts/*`). Prefer the **test-proof** skill for the capture + Read loop.

1. Finish the item’s TDD loop + regression first (and for tier 3, Mobile MCP verification of the fix).
2. Land the fixed UI on the **same device** as the item (tier 2 table; tier 3: the emulator/device already used for Mobile MCP). App must be running on that device.
3. Capture with CLI (prepare-release style — not Mobile MCP as the camera):

```bash
screenshot capture (per tech pack / ARCHITECTURE) -d <device-id> -o artifacts/proofs/$group/$task/01-<short-name>.png
```

4. Take as many shots as needed for multi-screen / multi-state fixes (number them `01-…`, `02-…`). Pass PNGs to **Read** as-is (no quality downsample for normal device shots).
5. **Read** each PNG and verify the fix looks done (overflow stripes, wrong state, unfinished UI). If not, fix code, re-land UI, re-capture, re-check.
6. Show the proof images to the user. Do **not** remove the todo line until proof passes that visual check.
7. Do not write new tests solely for proof. MCP may still navigate for tier 3; capture the file with `flutter screenshot`.

## Strings

A new or changed string goes in both `app source tree (per ARCHITECTURE)core/translation/en.dart` and `app source tree (per ARCHITECTURE)core/translation/vi.dart`.

## Testing (TDD)

**Tier ≥ 1 is fail-first.** Do **not** change production code for the item until the new tests (or tier-3 MCP reproduction) have failed for the right reason. Tier 0 skips new tests and may edit code immediately. **Do not mark the item finished while any test you ran is failing** — including regression. If the token has `p`, also complete Proof (`p`) before removing the line.

**Why reproduce first:** a failing test forces the agent to recreate the bug (or missing enhance) successfully. Once reproduced, the agent sees a clear picture and scenario of the issue and can find the real cause — instead of only reading production code and guessing.

| Case | Fail-first behavior |
| --- | --- |
| **Bug** (tier ≥ 1) | Write unit/widget/integration (and/or Mobile MCP for tier 3) that **reproduces the reported bug** and fails for the right reason. Only then diagnose and fix production code until that test passes. |
| **Enhance** (tier ≥ 1) | Write tests that assert the **desired new behavior** first (they must fail against current code). Then implement until they pass. |
| **Tier 0** | No new tests; edit code; still run coupled regression when needed. |

Per item (WIP = 1):

1. Choose which levels (unit / widget / integration / Mobile MCP) are needed, as long as the tier ceiling is met. Tier 0: skip to step 5 (edit code), then regression.
2. **Write** only those tests for this change (tier ≥ 1). Open an existing test file only to match its harness or add a case for **this** item.
3. **Run** them and confirm they **fail for the right reason** (bug reproduced, or enhance not yet present). For tier 2: resolve device from the token above first. For tier 3: reproduce via Mobile MCP (add lower tests only when useful). If they already pass, the assertion is wrong or the bug is gone — stop and re-check before coding.
4. **Diagnose** from the failure, then change **production code** only. Re-run until the new tests are green. Do **not** weaken or rewrite the new test to match a still-broken outcome.
5. **Regression (all tiers, including 0):** From the files you changed, list **coupled parts** that could break (shared widgets, controllers, models, routes, translation keys, other features that import or call the same code). Run **existing** test files for those parts — do not write a full new suite survey. Prefer `test/...` and top-level `integration_test/...` (and the active `qc_test/.../integration_test.dart` when in QC mode). Skip regression when the change is strictly local and nothing else shares it.
6. **If regression fails, fix it too** — adjust production code (or the original fix) until regression passes. Re-run the failed file(s) and your fix tests (if any). Do not weaken or delete regression tests to get green unless the test is wrong and the product behavior is correct.
7. **Living SPEC version:** if the fix changes product ACs / flows in that pack’s `SPEC.md`, bump frontmatter `version:` (PATCH/MINOR/MAJOR per `/create-spec` living SPEC version rules) and record it in `change-log.json` `spec_impact`.
8. **Proof (only if token has `p` on tier 2 or 3):** Follow Proof (`p`).

Do not read the comprehensive or testing skills first; do not re-audit the whole repo.

**Tier 0.** Do not write new tests. Still run existing regression tests when the change may impact coupled/shared parts; skip regression only when the edit is strictly local.

## Examples

**`- [ ]0` "Add padding to the goals calendar."** Enhance. Change the code. No new test. Skip regression if the padding is local to that widget. Remove the line; append `type: update`.

**`- [ ]0` "Rename a shared duration helper used by draft and calendar."** Enhance/refactor. Change the code. No new test. Regression: run existing draft/calendar tests that cover that helper. Append `type: update`.

**`- [ ]` / `- [ ]1` "A controller start time ignores the parent window."** Bug. Write a unit test that fails because the start ignores the parent; then fix production code until green. Widget optional if UI is untouched. Regression: existing calendar/planner tests if shared controller code changed. Append `type: bugfix`.

**`- [ ]2` "Creating an item on the tree does not snap past a break."** Bug. Write an integration test on Android emulator that fails by reproducing the overshoot; if no emulator online, stop and tell the user. Skip unit/widget if flow-only. Fix until green, then regression on existing goal-calendar/tree files if shared scheduling logic changed. Append `type: bugfix`.

**`- [ ]2` "Past-due goal card: replace elapsed bar with time range text."** Enhance (AC change). Fail-first assert desired UI; implement; append `type: update` (+ SPEC version in `spec_impact` when ACs change).

**QC mode:** `/qc-test` campaign fails on `qc_test/plan_draft/v0.0.1/qc_test_2/integration_test.dart`. Load this skill; tighten fail-first assert in **that** dart; fix product code; append `type: bugfix`; return to `/qc-test`. Do not add a parallel case under top-level stable regression suites (per ARCHITECTURE / tech pack) unless graduating a durable CI invariant.

**`- [ ]2p` "… and show proof."** Same TDD as tier 2, then land the fixed UI on that emulator, `flutter screenshot` into `artifacts/proofs/$group/$task/`, Read PNGs, fix if visuals fail, show shots before removing the line.

**`- [ ]2w` "… on web."** Same TDD ceiling as tier 2; run on Chrome. Stop if web is unavailable.

**`- [ ]2ar` "… on a phone."** Same TDD ceiling as tier 2; run on a connected real Android device. Stop if none connected.

**`- [ ]3` "The day label overlaps the first card on a phone."** Reproduce the overlap with Mobile MCP first (fail-first). Add lower tests only if useful. Fix until MCP (and any new tests) confirm the fix. Regression: same as tier 2 for code paths you touched.

**`- [ ]3p` "… with proof."** Same TDD as tier 3, then `flutter screenshot` into `artifacts/proofs/$group/$task/`, Read/verify PNGs, show the user before removing the line.
