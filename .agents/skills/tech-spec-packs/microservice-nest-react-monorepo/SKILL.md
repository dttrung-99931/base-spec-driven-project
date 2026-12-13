---
name: microservice-nest-react-monorepo
description: >
  Tech spec pack for NestJS microservices + Vite React (pnpm, Turborepo, Prisma,
  gRPC, shared Zod). Load when this pack is plugged in or when implementing /
  verifying on this stack. Points at pack ARCHITECTURE, contracts, scripts,
  base-project/, and skills/.
---

# Tech pack: microservice-nest-react-monorepo

## Stack

NestJS microservices + Vite React SPA. pnpm + Turborepo, Prisma per service, gateway REST → gRPC, Redis events, shared Zod packages. See [ARCHITECTURE.md](ARCHITECTURE.md).

## Activate

```
/use-tech-spec-pack microservice-nest-react-monorepo
```

Copies `base-project/*` → harness root, then overlays `ARCHITECTURE.md`,
`contracts/*`, pack `scripts/*`, and `common-experience.md` →
`specs/features/common-experience.md`.

## Template in `base-project/`

- Root package: `base-microservice-nestjs-project` (`@packages/*` workspaces)
- Template feature: **merchant-application** (submit + admin approve/reject)
- Hard deps kept: **auth / IAM**, gateway JWT, **home** shell, admin applications UI
- Apps: `gateway`, `iam-service`, `merchant-service`, `web`

## Skills (this pack)

| Skill                   | When to load                                                      |
| ----------------------- | ----------------------------------------------------------------- |
| `nestjs-best-practices` | Nest modules, DI, guards, Prisma, testing, microservices patterns |
| `frontend-design`       | Distinctive / intentional web UI work                             |
| `ui-design`             | `/ui-design`: the `design/` React workspace, its rules and commands |

Path: `.agents/skills/tech-spec-packs/microservice-nest-react-monorepo/skills/<name>/`

## Verify / IT

```bash
bash scripts/init.sh
bash scripts/verify.sh
bash scripts/verify.sh --fast
# BE when tier requires (Docker):
pnpm --filter @apps/iam-service test:int
pnpm --filter @apps/merchant-service test:int
pnpm --filter @apps/gateway test:e2e
# FE Vitest unit/component are in verify `test`; int / Playwright when tier requires:
pnpm --filter @apps/web test
pnpm --filter @apps/web test:int
pnpm --filter @apps/web test:e2e   # first time: pnpm --filter @apps/web exec playwright install chromium
```

Manifest: [MANIFEST.md](MANIFEST.md).
