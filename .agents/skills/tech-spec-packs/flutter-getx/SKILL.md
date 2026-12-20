---
name: flutter-getx
description: >
  Tech spec pack for Flutter + GetX (+ hive_ce, shadcn_ui, FVM). Load when this
  pack is plugged in or when implementing/verifying on this stack. Points at
  pack ARCHITECTURE, contracts, scripts, base-project/, and skills/.
---

# Tech pack: flutter-getx

## Stack

Flutter + GetX, `hive_ce`, `shadcn_ui`, FVM. See [ARCHITECTURE.md](ARCHITECTURE.md).

## Activate

```
/use-tech-spec-pack flutter-getx
```

Copies `base-project/*` → harness root, then overlays `ARCHITECTURE.md`,
`contracts/*`, pack `scripts/*`, and `common-experience.md` →
`specs/features/common-experience.md`.

## Template in `base-project/`

- Package: `flutter_getx_base`
- Template feature: **settings** (working hours, language, sound, notifications)
- Minimal **home** shell opens Settings and persists config via `WorkingCalendarService`

## Skills (this pack)

| Skill | When to load |
| --- | --- |
| `flutter-comprehensive-test-skill` | Feature unit / widget / integration journey design |
| `flutter-testing-skill` | Dart widget / integration / golden helpers |
| `clean-ui-ux` | Building or changing UI |
| `qc-mindset-mobile-ui-ux` | Mobile UI/UX QC audit |
| `shadcn-ui-flutter` | Adding/extending shadcn-style shared widgets |
| `prepare-release` | Store screenshots / release graphics |
| `ui-design` | `/ui-design`: the `lib/design/` sandbox, run and overflow-gate commands, porting |
| `test-manual-changes` | `/test-manual-changes`: Flutter change-kind table, widget / unit / journey recipes, commands |
| `flutter-web-drive` | Run the app or design sandbox in a browser (Playwright MCP) and drive Flutter web (fallback only) |
| `flutter-ui-design` | Art direction, tokens, states and rendered proof for Flutter UI design (routes into `ui-design` for `/ui-design`) |
| `flutter-mobile-test-on-macos` | Check the mobile layout with no emulator: macOS integration test at phone size + render-to-PNG proof (backup; `/autowork`, cross-layout checks) |
| `flutter-fix-and-verify` | QC lessons; tiers, devices, Mobile MCP, proof, strings, commands are in `contracts/test-tiers.md` |

Path: `.agents/skills/tech-spec-packs/flutter-getx/skills/<name>/`

## Verify / IT

```bash
bash scripts/init.sh          # Shell required_permissions: ["all"]
bash scripts/verify.sh
bash scripts/verify.sh --fast
bash scripts/verify.sh --integration integration_test/settings_integration_test.dart -d <device>
```

Run time limits (rule `test-time-limits`): per-test timeout flag is `fvm flutter test <file> --timeout 30s`.

Manifest: [MANIFEST.md](MANIFEST.md).
