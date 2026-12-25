# Spec-driven project starter

**Spec-driven base project** — harness for humans and agents: 

- **Agentic workflow** — `/spec-feature` · `/mirror-feature` · `/plan-feature` · `/plan-change` · `/implement` · `/verify-implementation` · `/qc-test` · `/quick-fix` · …
- **Framework-agnostic** — plug in a [tech spec pack](.agents/skills/tech-spec-packs/README.md) (`flutter-getx`, `microservice-nest-react-monorepo`, …)

```
ARCHITECTURE.md     stack / layers (stub until /use-tech-spec-pack)
AGENTS.md           day-to-day agent index
README.md           first-init + packs
docs/WORKFLOW.md    human + agent development loop
specs/
  todo-plan.md      intent inbox
  plans/            plan queues (tasks_tracking.json, progress.md)
  features/         living SPEC + IMPLEMENTATION + change-log.json
  contracts/        DoD / tiers / UI / layers (pack overlays on use)
  fixes-and-enhancements/
scripts/            init + verify (stubs until /use-tech-spec-pack), check_specs.py (needs python3)
qc_test/            QC campaign history
artifacts/proofs/
.agents/skills/     workflow skills + tech-spec-packs/
.agents/rules/      always-on rules as .md (.claude/rules symlinks here; .cursor/rules holds .mdc symlinks to each file)
```

## Quick start

### 1. Plug in a tech spec pack

A **tech spec pack** is a reusable stack bundle under
`.agents/skills/tech-spec-packs/<pack-id>/`. It is:

- **`base-project/`** — portable app tree (base shell + one template feature)
- **PACK_STRUCTURE meta** — `ARCHITECTURE.md`, `contracts/`, `scripts/`, `skills/`,
  `common-experience.md` (stack-general lessons only), `SKILL.md`, `MANIFEST.md`
  (authored for the pack schema; not a dump of source product specs)

**A — Use an existing pack** (see Available Tech Spec Packs below).

**B — Extract from an app repo**, then plug in:

```
/extract-tech-spec-pack /path/to/existing-app --pack-id <pack-id>
/use-tech-spec-pack <pack-id>
```

`/use-tech-spec-pack <pack-id>` materializes the pack into the harness:

| From pack | Into project |
| --- | --- |
| `base-project/*` | repo root (app tree: `lib/`, `pubspec.yaml`, platforms, …) |
| `ARCHITECTURE.md` | `ARCHITECTURE.md` |
| `contracts/*` | `specs/contracts/` |
| `scripts/init.sh`, `verify.sh` | `scripts/` |
| `common-experience.md` | `specs/features/common-experience.md` |

Preserves harness-owned files (`AGENTS.md`, this `README.md`, `docs/`, product `specs/`,
`.agents/`, `.cursor/`, …). Stack skills stay under
`.agents/skills/tech-spec-packs/<pack-id>/skills/` (see that pack’s `SKILL.md`).

### 2. Choose the path

Write intent in `specs/todo-plan.md`.

- **New feature** — `/spec-feature` then `/plan-feature`. Two reviews: approve `specs/features/<feature>/SPEC.md`, then its `IMPLEMENTATION.md`. Then `/implement`, which ends with an independent `/verify-implementation` check of every AC. Product SPECs can be drafted before a pack; do not run `/implement` until a tech spec pack is plugged in.
- **Existing behavior** — `/mirror-feature`. Writes SPEC, then IMPLEMENTATION, for a feature that is already built. Same two reviews, then done. Add `with-tests` to plan tests that lock today's behavior.
- **Change** — `/plan-change`. One review of `SPEC-DELTA.md` and `IMPLEMENTATION.md` in `specs/plans/NNN-slug/`, then `/implement`. The delta merges into the feature SPEC when the work is done. Use this for a complex change to an existing feature, and for repo work that is not a feature (app icon, enable a platform). No new feature folder unless that work changes a feature.
- **Quick checkbox fix** — `/quick-fix`.

Verify / init: [docs/WORKFLOW.md](docs/WORKFLOW.md).

## Available Tech Spec Packs

| Pack | Notes |
| --- | --- |
| `flutter-getx` | Flutter + GetX; see pack `MANIFEST.md` / `base-project/` |
| `microservice-nest-react-monorepo` | NestJS microservices + React (Vite, Turborepo monorepo); see pack `MANIFEST.md` / `base-project/` |
| _(more)_ | Extract or hand-author per schema below |

- Schema: [.agents/skills/tech-spec-packs/PACK_STRUCTURE.md](.agents/skills/tech-spec-packs/PACK_STRUCTURE.md)
- Pack index: [.agents/skills/tech-spec-packs/README.md](.agents/skills/tech-spec-packs/README.md)
- First-init skills: `/extract-tech-spec-pack`, `/use-tech-spec-pack` (not listed in AGENTS.md)
