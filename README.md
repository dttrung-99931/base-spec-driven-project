# Base spec

**Spec-driven workflow for humans and agents**, copied into each project and kept in sync with it:

- **Agentic workflow** — `/spec-feature` · `/mirror-feature` · `/plan-feature` · `/plan-change` · `/implement` · `/verify-implementation` · `/qc-test` · `/quick-fix` · …
- **Framework-agnostic** — plug in a [tech spec pack](.agents/skills/tech-spec-packs/README.md) (`flutter-getx`, `microservice-nest-react-monorepo`, …)

```
ARCHITECTURE.md     stack / layers (stub until /base-spec init)
AGENTS.md           day-to-day agent index
README.md           setup + packs (this file stays in the base)
docs/WORKFLOW.md    human + agent development loop
specs/
  todo-plan.md      intent inbox
  plans/            plan queues (tasks_tracking.json, progress.md)
  features/         living SPEC + IMPLEMENTATION + change-log.json
  contracts/        DoD / tiers / UI / layers (pack overlays on use)
  fixes-and-enhancements/
scripts/            init + verify (stubs until /base-spec init), check_specs.py (needs python3)
qc_test/            QC campaign history
artifacts/proofs/
skills/base-spec/   the /base-spec skill (init, status, pull, push); installed on your machine
.agents/skills/     workflow skills + tech-spec-packs/
.agents/rules/      always-on rules as .md (.claude/rules symlinks here; .cursor/rules holds .mdc symlinks to each file)
```

## Quick start

### 1. Install `/base-spec` (once per machine)

```
npx skills add dttrung-99931/base-spec-driven-project --skill base-spec -g -a claude-code -a cursor
```

Without Node.js:

```
git clone https://github.com/dttrung-99931/base-spec-driven-project ~/.base-spec
~/.base-spec/install.sh
```

Needs `git` and `python3` (3.9+).

### 2. Add it to a project (once per project)

In the project folder, new or existing:

```
/base-spec init flutter-getx
```

An empty folder also gets the pack's starter app. A repo with code keeps its code, and nothing is overwritten. The project holds its own copy of the workflow, so teammates need no install. No pack for your stack: run `init` without one, or build one first in this repo with `/extract-tech-spec-pack /path/to/app --pack-id <pack-id>`.

A **tech spec pack** (`.agents/skills/tech-spec-packs/<pack-id>/`) holds a starter app, architecture, contracts, `verify.sh`, and stack skills. A project gets only the pack it uses: contracts land in `specs/contracts/`, scripts in `scripts/`, and the skills stay under the pack path.

### 3. Keep in sync

```
/base-spec status   # what differs
/base-spec pull     # get the newest base, merged with your local edits, on a new branch
/base-spec push     # send a workflow improvement from the project to a branch of the base
```

A project that was cloned from this repo before `/base-spec` existed: run `/base-spec pull` in it. It finds the version the project started from.

### 4. Choose the path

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
- New pack from an app: `/extract-tech-spec-pack` (run it in this repo)
- Tests for the sync script: `python3 -m unittest discover -s skills/base-spec/tests`
