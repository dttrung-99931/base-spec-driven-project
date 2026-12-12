---
name: test-manual-changes
description: >
  Auto-regression for changes the user made by hand (uncommitted edits in
  lib/, test/, integration_test/). Use when the user invokes
  /test-manual-changes or asks to test / regress their manual or IDE edits.
  Inventories the working-tree diff, classifies each change unit (text style,
  spacing, colour, copy, layout, logic, behaviour, flow, screen visual), picks
  the lowest tier that proves it (widget test for style, unit for logic,
  integration journey for flows, screenshot proof for whole-screen visuals),
  writes or updates tests that pin the user's values, runs coupled regression,
  and reports. Never reverts or restyles the user's edits.
---

# Test manual changes

The user changed the app by hand (IDE, not the agent). Goal: prove those changes
work, pin them with tests, and catch regressions in coupled code, at the **lowest
tier that is enough**. The user's values are the source of truth: a test expects
what the user chose, not the old value and not the design.

Tiers and device rules: [specs/contracts/test-tiers.md](../../../../../../specs/contracts/test-tiers.md).
Done criteria: [specs/contracts/definition-of-done.md](../../../../../../specs/contracts/definition-of-done.md).
Test recipes: [flutter-comprehensive-test-skill](../flutter-comprehensive-test-skill/SKILL.md),
[flutter-testing-skill](../flutter-testing-skill/SKILL.md).

## Usage

```
/test-manual-changes                 # all uncommitted changes under lib/ test/ integration_test/
/test-manual-changes <path> [...]    # only these files
```

Run `fvm` commands with full permissions (sandbox blocks them here).

## Steps

### 1. Inventory (read-only)

```bash
git status --porcelain -- lib test integration_test
git diff HEAD --stat -- lib test integration_test
git diff HEAD -U0 -- <files> > "$SCRATCH/manual-changes.diff"
```

- Use the scratchpad for the saved diff, not the project.
- Skip generated files (`*.g.dart`, `*.freezed.dart`), `artifacts/`, `specs/` (docs-only edits get `check_specs` only), and `lib/design/` (sandbox: `test/design` only).
- **Never** `git checkout`, `git stash`, `git reset` or reformat the user's edits.

### 2. Group into change units

One unit = one intent in one widget, function or file region (for example "chip label style", "row padding", "vi copy for the editor"). Write the unit list down: file, symbol, what changed (old → new value).

### 3. Classify each unit and pick the tier

Pick the **lowest** tier that proves the change. Tier 2 and 3 are added only when lower tiers cannot see the problem.

| Change kind | How to detect in the diff | Tier | Test form |
| --- | --- | --- | --- |
| Text style | `fontSize`, `fontWeight`, `height`, `letterSpacing`, text `color` | 1 widget | Find the `Text`, assert `style` values |
| Spacing / size | `padding`, `margin`, `EdgeInsets`, `SizedBox`, `width`, `height`, `constraints`, gaps | 1 widget | Assert `getSize` and `getTopLeft` deltas, at 390 and 320 px |
| Shape / colour / icon | `BorderRadius`, `Border`, `BoxDecoration`, `Icon size`, `color`, `shadow` | 1 widget | Assert decoration / icon / colour on the owning widget |
| Copy / translation | `en.dart`, `vi.dart`, `'key'.tr`, literal strings | 1 widget | Render in `en` and `vi`; every en key exists in vi (see step 4) |
| Layout structure | Row / Column / Stack / Expanded / Flexible rewritten, wrapper added or removed | 1 widget | Pump at 390 and 320; `tester.takeException()` is null |
| Logic | controller, model, service, `util`, extension method body | 1 unit | Plain `test/` with the existing helpers |
| Widget behaviour | tap handler, callback, enable / disable, visibility rule | 1 widget | Tap via `find` and assert the callback or state |
| Cross-surface flow | navigation, sheet → save → list, Hive persistence, controller ↔ screen wiring | 2 integration | Journey in `integration_test/` (flutter-comprehensive-test-skill journey shape) |
| Whole-screen visual rework | new screen, several surfaces restyled, visible look of a full flow | 2 + proof `p` | Journey plus `fvm flutter screenshot`; Read the PNGs |
| Gesture / physics | drag, pinch, scroll physics, animation curve | 3 Mobile MCP | Only when the user asks or a gesture is the change |
| Build / config / deps | `pubspec`, `scripts/`, `analysis_options`, Android/iOS config | 0 | `verify.sh` only |

If a unit fits two rows, take the higher tier. If the kind is unclear, ask the user one question with the unit name, not a guess.

### 4. Write the tests

- Prefer the existing test file that mirrors the changed file (`test/<mirror path>_test.dart`). Create a new file beside it only when none exists.
- Name each test for the pinned value, e.g. `'chip label is 12 px w500 when selected'`.
- Use the shared harness: `pumpTargetsHost` (`test/shared/widgets/targets/targets_test_harness.dart`, widths 390 and 320, `en`/`vi`), or `plannerWidgetTest` / `pumpFeatureScreen` (`test/shared/widget_test_app.dart`).
- Copy-level checks for a text change (`find.text` in both locales):

```dart
final label = tester.widget<Text>(find.text('Learn Flutter'));
expect(label.style?.fontSize, 12);
expect(label.style?.fontWeight, FontWeight.w500);
```

- Spacing check (distance between two widgets, not absolute positions):

```dart
final chip = find.byKey(const ValueKey('<owner-widget-key>'));
final gap = tester.getTopLeft(find.descendant(of: chip, matching: find.text('<label>'))).dx -
    tester.getTopLeft(chip).dx;
expect(gap, closeTo(<expected px>, 0.5)); // state the padding and border in a comment
```

- Copy parity: every key in `lib/core/translation/en.dart` must exist in `vi.dart` for the changed strings. Check with grep; add the missing key only if the user asked, else report it.
- Integration journeys follow [examples/integration-journey.md](../flutter-comprehensive-test-skill/examples/integration-journey.md). Do not write one thin test per one-line change.
- Do not add `skip`, `@Skip`, or tags to hide a test.

### 5. Run in order, cheapest first

```bash
fvm flutter test <changed or new unit/widget test files>     # tier 1, host
bash scripts/verify.sh --fast                                 # analyze + check_specs
fvm flutter test integration_test/<file> -d <device-id>       # tier 2, device from test-tiers
```

For tier 2, resolve the device as in test-tiers (`fvm flutter devices`; Android emulator by default). If none is online and it cannot be launched, stop and tell the user: do not claim the flow passed.

Screenshot proof (only when the table says `p`): app on the device, then `fvm flutter screenshot -d <id> -o artifacts/proofs/manual-changes/<slug>/NN-<name>.png`, then Read each PNG before reporting.

### 6. Triage failures

| Failure looks like | Action |
| --- | --- |
| Old expectation still asserts the value before the user's edit | Update that expectation to the user's value, and list it under "expectations updated" |
| Exception: overflow, null check, missing widget, lost tap target | A regression in the manual change. Fix the minimal root cause, keep the user's value, and list the production edit under "production edits". If the fix needs a value change (for example the font is too big for 320 px), stop and ask |
| Flaky timing / animation | Pump with a fixed duration, not `pumpAndSettle` on infinite animations; re-run once |
| Failure outside the changed area | Note it under "pre-existing or unrelated"; do not fix it here |

Never weaken an assertion to make it green. Never delete a test.

### 7. Coupled regression

For each changed file:

```bash
grep -rln "<ClassName>\|<changed key>\|<changed string key>" test integration_test
```

Run those test files too. Run the top-level `integration_test/` files whose surface the change touches (goal calendar, overview, goals list, planner shell). Then run the full gate:

```bash
bash scripts/verify.sh
```

### 8. Report

Short, plain, in the final message:

| Unit | Kind | Tier | Tests added / updated | Result |
| --- | --- | --- | --- | --- |

Then, only when non-empty:
- **Expectations updated:** file, test name, old → new.
- **Production edits:** file, what, why (root cause). Empty means none.
- **Open:** missing vi keys, failures not caused by the change, unresolved questions.
- **Proof paths:** if any.

Verified means `verify.sh` is green and every tier-2 run you claim has a passing log. Do not claim more than that.

## Boundaries

- Do not commit, push or stash. The user decides when to commit.
- Do not write `change-log.json` or SPEC/IMPLEMENTATION edits for the user's manual change. Ask whether they want a log entry (`type: update`, `plan: null`).
- Do not change the design (`lib/design/`), `specs/contracts/*`, or approved SPECs.
- Do not restyle the user's values to match the design or an older screenshot. Report the gap instead.
