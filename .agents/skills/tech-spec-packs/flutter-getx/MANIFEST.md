# MANIFEST — flutter-getx

| Field | Value |
| --- | --- |
| pack_id | `flutter-getx` |
| stack_tags | flutter, getx, hive_ce, shadcn_ui, fvm |
| source_kind | Flutter GetX product app (stripped extract; anonymized) |
| extracted_at | 2026-03-12 |
| template_feature | `settings` |
| base_project | [`base-project/`](base-project/) (package `flutter_getx_base`) |

## Included

- `base-project/` — git-aware app tree: platforms, `lib/core`, `lib/config`, `lib/shared`, minimal `home` shell, **settings** template (+ settings-related tests)
- Authored `ARCHITECTURE.md` + `contracts/*` (PACK_STRUCTURE schema; not a dump of source product specs)
- Authored pack `scripts/init.sh`, `verify.sh`
- Authored `common-experience.md` — **stack-general** lessons only (filtered from source common-experience; no product-domain notes)
- Stack skills: flutter-comprehensive-test-skill, flutter-testing-skill, clean-ui-ux, qc-mindset-mobile-ui-ux, shadcn-ui-flutter, prepare-release

## Excluded

- Other product features (goals, calendar, overview, plan_draft, planner, breaks, working_calendar UI)
- Source product `specs/` (living SPECs, plans, fix todos), QC campaign history
- Product-domain common-experience bullets (e.g. Daily goal span, working-weekday schedule pins)
- `e2e-testing`, `feature-*` skills, harness-core workflow skills
- `lib/design/`, release/demo seeds
- Gitignored / build artifacts (`.dart_tool`, `build`, `.git`)
- Machine-local absolute paths

## Notes

- Settings soft-deps on breaks/calendar were thinned: time helpers live in `core/utils/time_of_day_utils.dart`; breaks editor navigation removed in the pack template.
- Shared goal/break Hive boxes remain open in `HiveService` for stack continuity; product feature UI was stripped.
- On `/use-tech-spec-pack`, `common-experience.md` → `specs/features/common-experience.md`.
