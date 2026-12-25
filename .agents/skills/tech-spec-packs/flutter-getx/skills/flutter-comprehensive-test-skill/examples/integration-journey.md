# Integration journey (feature IT shape)

Portable pattern for any feature domain. Contract (this repo): [Integration journeys](../../../../../../../specs/contracts/test-tiers.md#integration-journeys). Harness rules (binding, `pumpWidget`, device): [integration.md](integration.md).

Do **not** ship N thin one-action ITs as the only tier-2 coverage for a new feature screen. Prefer **one primary journey** + **side variants** that reuse helpers, plus an **intercept** assert when the flow hands off to another feature.

**Mental model (domain-agnostic):** act as a real user. Build a **complex, realistic fixture** for *this* feature (nested or multi-entity data a user would enter — not one empty row). Perform **mid-journey mutations** that feature actually supports (edit, reorder/move, resize if applicable, expand/collapse if applicable, add/delete). Assert **UI + model**. Take the feature’s **natural exit**, then deep-check only the **handoff** into the next surface (matching labels/fields the journey produced) — leave that other feature’s full journey to its own suite.

Product-specific fixture outlines belong in the feature plan / living SPEC (in this repo: planner `_template` Test Notes exemplar), not hard-coded here.

## Structure

```dart
// integration_test/<feature>_integration_test.dart
//
// Name helpers for *your* domain (examples only — rename to match the feature):
//   Future<void> openFeature(WidgetTester tester) async { ... }
//   Future<void> createParent(WidgetTester tester, String name, List<String> children) async { ... }
//   Future<void> assertItemVisible(WidgetTester tester, {required String name, ...}) async { ... }
//   Future<void> assertHandoffMatches(WidgetTester tester, ExpectedSnapshot expected) async { ... }

void main() {
  // LiveTestWidgetsFlutterBinding + fullyLive — see integration.md

  testWidgets('primary journey: build, mutate, exit, handoff', (tester) async {
    await openFeature(tester);

    // Complex fixture via helpers — not one empty row
    await createParent(tester, 'Parent A', ['Child A1', 'Child A2', /* … */]);
    await createParent(tester, 'Parent B', ['Child B1', 'Child B2', /* … */]);
    // …more realistic nested / multi-entity data for this domain…

    // Mid-journey mutations users actually do on *this* screen
    // (edit, move/reorder, resize, expand/collapse, add/delete — only what exists)
    // Assert UI + model after mutations

    // Natural exit for this feature (save / submit / generate / …)
    // Assert handoff on the coupled surface only (fields this journey owns)
    await assertHandoffMatches(tester, expectedFromFixture);
  });

  group('side variants', () {
    testWidgets('diverge mid-flow then complete again', (tester) async {
      // Reuse createParent / assert helpers; change order/delete/add; re-check handoff
    });
  });
}
```

## Rules of thumb

| Do | Do not |
| --- | --- |
| One primary `testWidgets` that walks the real user path | One IT per AC / one gesture each |
| Helpers named for **this** domain’s create + assert | Copy-paste full gesture blocks |
| Assert UI **and** model | Model-only green that hides snap-back |
| Deep-check **intercept** display/data for this handoff | Re-test the other feature’s full journey here |
| Side variants that reuse the same helpers | Parallel thin cases as the only coverage |
| Pull concrete fixture ideas from the feature SPEC / plan | Bake another product’s entities into this example |

Unit/widget still cover edge logic and isolated chrome. Empty/skip paths may stay as small helpers called from a variant when product-critical — not as a substitute for the primary journey.
