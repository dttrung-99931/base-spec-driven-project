# Test Tiers

Shared by plan tasks (`tier` on each task) and enhance-and-fixbug checklist tokens. The tier is the **highest** test level that must be reached — not a mandate to write every lower level. Skip lower levels when they add nothing useful.

| Tier | Ceiling                         | Notes                                                                     |
| ---- | ------------------------------- | ------------------------------------------------------------------------- |
| 0    | Code only                       | No new tests; still regress coupled parts when the change may affect them |
| 1    | Unit and/or widget              | Default when unspecified                                                  |
| 2    | `integration_test/` on a device | Default device = Android emulator                                         |
| 3    | Mobile MCP on the running app   | Add lower tests only when useful                                          |

Skip lower levels when they are not needed: a flow-only bug may be integration only; pure controller logic unit only; pure copy/layout widget only; visual-only on device Mobile MCP only.

## Test locations and commands

| Level       | Location                                                       | Command                                                                                                                        |
| ----------- | -------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| Unit/widget | `test/` (host, no `-d`)                                        | `fvm flutter test <file>`                                                                                                      |
| Integration | `integration_test/`                                            | `fvm flutter test -d <device-id> integration_test/<file>.dart` or `bash scripts/verify.sh --integration <file> -d <device-id>` |
| QC campaign | `integration_test/qc_test/<feature>/v<version>/qc_test_N/integration_test.dart` | `fvm flutter test -d <device-id> <that file>` (must live under `integration_test/qc_test/` so the device test runner picks it up)                |

Regression prefers `test/...` and top-level `integration_test/...` (plus the active QC campaign file). The sandbox may block Flutter: run with full permissions. Do not rely on multiple `--name` filters in one command.

## Choosing a tier when none is given

Applies to an enhance, update or bug fix when the user gives no tier. Pick by how big the change is:

- **Tier 0 or 1 (default):** logic, copy, spacing, color, a single widget, or a bug that a unit or widget test can reproduce.
- **Tier 2:** a behavior change across screens, a navigation or gesture flow, a re-layout, moved or added or removed widgets, persistence or scheduling changes, or a bug a widget test cannot reproduce.
- **Tier 3 plus a proof screenshot:** a new screen, a big visual change, or an explicit visual-check ask. This waives the usual `p` suffix.
- **When unsure,** go one tier up.
- **Report the tier** in the final message: which one and why. If you stayed below the size's tier, give the reason.
- **An explicit tier from the user wins.** Say in the report what was skipped as a result.

For a cross-layout UI change, apply this to the other layout too (rule `ui-cross-layout-regression`). Run time limits: rule `test-time-limits`.

## Tier 2 device suffixes

| Token / device                  | Target              | If missing                                                                                                  |
| ------------------------------- | ------------------- | ----------------------------------------------------------------------------------------------------------- |
| `2` / `2a` / `android-emulator` | Android emulator    | **Stop** and tell the user no emulator is online; the user starts one in their terminal (`fvm flutter emulators --launch <id>`, prefer phone AVD). Never launch one from the agent shell (the AVD is killed when that shell exits) |
| `2ar` / `android-device`        | Real Android device | Stop; tell the user to connect a real device — never launch an emulator                                     |
| `2m` / `macos`                  | macOS               | Stop if unavailable                                                                                         |
| `2w` / `web`                    | Web (Chrome)        | Stop if unavailable                                                                                         |

Resolve id with `fvm flutter devices` once per tier token in a chat; reuse that device id for later device work on the same token (re-list only if the token changes or that device is gone). Match: `2`/`2a` → line with `• emulator-` or ending `(emulator)` and `android-*`; `2ar` → `android-*` that is not an emulator; `2m` → `macos`; `2w` → `chrome`. Use the middle-column id for `-d`. Never fall back to another platform. Unit/widget under `test/` stay on the host (no `-d`).

## Tier 3: Mobile MCP

Reach Mobile MCP on the running app. Follow the emulator skill (`test_view_interact_with_flutter_app_on_emulator`). One Mobile MCP session covers every tier-3 item; close the flutter process afterwards. Do not use the e2e-testing MCP unless the user asks. For a bug, reproduce via Mobile MCP first (fail-first).

## Proof (`p` / `requires_screenshot`)

- enhance-and-fixbug: trailing `p` only on tiers **2** and **3** (e.g. `2p`, `2ap`, `3p`). Ignore `0p` / `1p`.
- First plan implementation: if the plan changes visible UI, set `"requires_screenshot": true` on one proof task. Non-UI work stays `false`. `work_proofs` / `[need-work-proofs]` also forces that proof.
- Same-session adjustment: small UI tweak (copy, alignment, spacing, color, a single class) stays `false` — `scripts/verify.sh` and existing tests are enough. Big change (new screen, layout restructure, new flow, several surfaces) or an explicit screenshot / proof / visual-check ask is `true`.

**Output:** `artifacts/proofs/{group-or-feature-id}/{task-slug-or-id}/NN-<short-name>.png`

```bash
fvm flutter screenshot -d <device-id> -o artifacts/proofs/<group>/<task>/01-<short-name>.png
```

Land the fixed UI on the **same device** as the item (tier 3: the device used for Mobile MCP), app running; capture with the CLI, not Mobile MCP as the camera. Inspect each PNG with the native **Read** tool. Fix visuals (overflow, wrong state, unfinished UI) before marking verified.

## Strings

A new or changed user-facing string goes in both `en.dart` and `vi.dart` under the app’s translation folder (see ARCHITECTURE.md).

## Integration journeys

When tier 2 covers a **new or changed feature screen**, do **not** treat ACs as N thin one-action integration cases. Prefer a primary journey + side variants + intercept coverage shaped to the implementation.

Stack testing skills: `.agents/skills/tech-spec-packs/flutter-getx/skills/`.
