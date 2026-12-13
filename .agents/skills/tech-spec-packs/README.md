# Tech spec packs

Pluggable stack bundles for this harness. First-init only — see root [README.md](../../../README.md).

A pack is **`base-project/`** (portable app tree) **+ PACK_STRUCTURE meta** (ARCHITECTURE,
contracts, scripts, skills, stack-general `common-experience.md`). Schema:
[PACK_STRUCTURE.md](PACK_STRUCTURE.md).

## Meta skills

| Skill | Purpose |
| --- | --- |
| [`extract-tech-spec-pack`](extract-tech-spec-pack/SKILL.md) | Build a pack from an existing app repo |
| [`use-tech-spec-pack`](use-tech-spec-pack/SKILL.md) | Plug `<pack-id>`: `base-project/` + ARCHITECTURE / contracts / scripts / common-experience |

## Available packs

| Pack | Stack |
| --- | --- |
| [`flutter-getx`](flutter-getx/SKILL.md) | Flutter + GetX (+ hive_ce, shadcn_ui, FVM) |
| [`microservice-nest-react-monorepo`](microservice-nest-react-monorepo/SKILL.md) | NestJS microservices + React (Vite, Turborepo monorepo) |

Future examples: … — add via extract or hand-author.

## Rules

- Stack skills live under `<pack-id>/skills/` — **not** at harness `.agents/skills/` root.
- Do not list extract/use under AGENTS.md “day-to-day”; humans use README.
- Extract: git-aware `base-project/` (base + one template feature); **author** PACK_STRUCTURE
  meta from source discovery — do **not** dump source product `specs/`. Filter
  `common-experience.md` to **stack-general** lessons only (no app-domain notes).
