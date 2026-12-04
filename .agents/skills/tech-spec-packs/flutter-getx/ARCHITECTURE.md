# Architecture & System Boundaries

Human-owned. Agents must not modify this file unless explicitly instructed.

## 1. Tech Stack

- **Language / Runtime:** Dart / Flutter (see `.fvmrc`)
- **State / DI / Routing:** GetX (`Widget → Controller → Service`)
- **Storage:** local-first `hive_ce` boxes; `get_storage` for small settings
- **Models:** `freezed` + DTO adapters; services return `Either<AppError, T>`
- **UI:** `shadcn_ui` via `lib/shared/widgets`; GetX translations (`en.dart` / `vi.dart`)
- **Notifications / sound:** `flutter_local_notifications`, `timezone`, `audioplayers`

Coding conventions: project README after the app tree is present (via `/use-tech-spec-pack`).

## 2. Directory & Layer Map

```
lib/
  config/          # routes, app_config, assets
  core/            # base classes, constants, translation, utils
  features/<name>/ # screens, controllers, services, dtos, models, *route.dart
  shared/          # cross-feature widgets and services
  app.dart, global.dart, global_controller.dart, main_*.dart
specs/             # features knowledge, plans, fixes-and-enhancements, contracts, todo-plan
scripts/           # init.sh, verify.sh
artifacts/proofs/  # gitignored screenshots / verify logs
docs/              # human docs — not agent contracts
```

Layer rules (detail: [specs/contracts/architecture-layers.md](specs/contracts/architecture-layers.md)):

1. Screens depend on controllers and models — never on Hive or concrete service impls.
2. Controllers depend on abstract services and models; map DTO → model at the boundary.
3. Services own persistence / I/O and return `Either<AppError, T>`.
4. Shared code lives in `lib/shared/`; feature-local widgets stay under `features/<name>/`.

## 3. Human-Controlled Zones

Agents must **not** change without explicit instruction:

- This file (`ARCHITECTURE.md`)
- `specs/contracts/*`
- An approved living or plan `SPEC.md` / `IMPLEMENTATION.md` (`status: approved`) — propose deltas in `progress.md` instead
- Hive / storage schema migrations and generated adapters
- Database / remote migration files

Agents **may** implement peripheral wiring, controllers, screens, DTOs, tests, and task progress in `tasks_tracking.json` / `progress.md` according to an approved plan. Agents **may** update living `specs/features/<name>/` when a plan changes the feature, and append `change-log.json`.

## 4. Spec & Harness

- Living feature knowledge: `specs/features/<name>/{SPEC.md, IMPLEMENTATION.md, change-log.json, experience.md}`
- Cross-cutting lessons: `specs/features/common-experience.md`
- Active plans: `specs/plans/NNN-slug/{tasks_tracking.json, tasks.md, progress.md}` (update plans also hold raw `SPEC.md` + plan `IMPLEMENTATION.md`)
- Fix lists: `specs/fixes-and-enhancements/`
- Intent inbox: `specs/todo-plan.md`
- Cross-cutting rules: `specs/contracts/`
- How to run the loop: [AGENTS.md](AGENTS.md), [docs/WORKFLOW.md](docs/WORKFLOW.md)

## 5. Stack skills (this tech pack)

After `/use-tech-spec-pack flutter-getx`, load Flutter testing/UI skills from:

`.agents/skills/tech-spec-packs/flutter-getx/skills/`

Skill index: `.agents/skills/tech-spec-packs/flutter-getx/SKILL.md`.
