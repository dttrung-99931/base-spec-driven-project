# Test Tiers

Shared by plan tasks (`tier` on each task) and enhance-and-fixbug checklist tokens. The tier is the **highest** test level that must be reached — not a mandate to write every lower level. Skip lower levels when they add nothing useful.

| Tier | Ceiling                         | Notes                                                                     |
| ---- | ------------------------------- | ------------------------------------------------------------------------- |
| 0    | Code only                       | No new tests; still regress coupled parts when the change may affect them |
| 1    | Unit and/or widget              | Default when unspecified                                                  |
| 2    | `integration_test/` on a device | Default device = Android emulator                                         |
| 3    | Mobile MCP on the running app   | Add lower tests only when useful                                          |

## Tier 2 device suffixes

| Token / device                  | Target              | If missing                                                                                                  |
| ------------------------------- | ------------------- | ----------------------------------------------------------------------------------------------------------- |
| `2` / `2a` / `android-emulator` | Android emulator    | Launch via `fvm flutter emulators` + `--launch <id>` (prefer phone AVD); stop only if no AVD / launch fails |
| `2ar` / `android-device`        | Real Android device | Stop; tell the user to connect a real device — never launch an emulator                                     |
| `2m` / `macos`                  | macOS               | Stop if unavailable                                                                                         |
| `2w` / `web`                    | Web (Chrome)        | Stop if unavailable                                                                                         |

Resolve id with `fvm flutter devices` once per tier token in a chat; reuse that device id for later device work on the same token (re-list only if the token changes or that device is gone). Unit/widget under `test/` stay on the host (no `-d`).

## Proof (`p` / `requires_screenshot`)

- enhance-and-fixbug: trailing `p` only on tiers **2** and **3** (e.g. `2p`, `2ap`, `3p`).
- First plan implementation: if the plan changes visible UI, set `"requires_screenshot": true` on one proof task. Non-UI work stays `false`. `work_proofs` / `[need-work-proofs]` also forces that proof.
- Same-session adjustment: small UI tweak (copy, alignment, spacing, color, a single class) stays `false` — `scripts/verify.sh` and existing tests are enough. Big change (new screen, layout restructure, new flow, several surfaces) or an explicit screenshot / proof / visual-check ask is `true`.

**Output:** `artifacts/proofs/{group-or-feature-id}/{task-slug-or-id}/NN-<short-name>.png`

```bash
fvm flutter screenshot -d <device-id> -o artifacts/proofs/<group>/<task>/01-<short-name>.png
```

Inspect each PNG with the native **Read** tool. Fix visuals before marking verified.

## Integration journeys

When tier 2 covers a **new or changed feature screen**, do **not** treat ACs as N thin one-action integration cases. Prefer a primary journey + side variants + intercept coverage shaped to the implementation.

Stack testing skills: `.agents/skills/tech-spec-packs/flutter-getx/skills/`.
