# Architecture & System Boundaries

Human-owned. Agents must not modify this file unless explicitly instructed.

## 1. Tech Stack

- **Monorepo:** pnpm workspaces + Turborepo (`apps/*`, `packages/*`), TypeScript `strict`
- **Backend:** NestJS microservices — REST at the gateway; gRPC between services; Redis broker for events
- **Data:** One database per service; Prisma schema per service
- **Frontend:** Vite + React 19 + Tailwind CSS 4; TanStack Router / Query / Form; axios; `@packages/ui` (shadcn / Base UI)
- **Validation:** Shared Zod in `@packages/validation-schemas` → `@packages/nest-dto` (BE) and `@packages/api-types` (gateway + web)
- **Tests (BE):** Jest (unit / integration / e2e); Testcontainers for integration; `buf` for proto contracts
- **Tests (FE):** Vitest + Testing Library (unit / component / feature-integration); Playwright e2e

Coding conventions after the app tree is present (via `/use-tech-spec-pack`): root README in `base-project/`, ADRs under `docs/adr/`.

## 2. Directory & Layer Map

```
apps/
  gateway/              # REST entry → gRPC; JWT auth
  iam-service/          # users, login/register, JWT
  merchant-service/     # template vertical (merchant applications)
  web/                  # Vite React SPA
packages/
  validation-schemas/   # shared Zod (BE + FE)
  nest-dto/             # nestjs-zod DTOs + HTTP/RPC pipes (BE only)
  contracts/            # .proto + event Zod (BE only)
  api-types/            # z.infer public REST types (gateway + web)
  common/               # logger, filters, correlation ID, health, shutdown
  config/               # env validation schemas
  ui/                   # shared React UI atoms
  eslint-config/, tsconfig/
infra/                  # docker-compose (Postgres × services, Redis)
tools/generators/       # pnpm gen:service scaffold
docs/adr/               # stack ADRs
specs/                  # harness plans, contracts, features (after plug-in)
scripts/                # init.sh, verify.sh
artifacts/proofs/       # gitignored verify logs / screenshots
```

### Backend service layout

```
apps/<service>/src/modules/<feature>/
  <feature>.controller.ts   # validate transport DTO + map to/from model
  models/
  mappers/
  <feature>.service.ts      # models only
  <feature>.repository.ts   # Prisma only
  <feature>.service.spec.ts
```

Dependencies point inward: controller → service → repository.

### Frontend feature layout

```
apps/web/src/features/<feature>/
  pages/, components/, hooks/, models/, mappers/
  services/   # *.service.ts (interface + singleton) + *.service.impl.ts
```

Layer flow: `@packages/validation-schemas` + `@packages/api-types` → mapper → models → services → hooks → pages/components.

### Frontend testing

| Type                | Files                                      | Command                            |
| ------------------- | ------------------------------------------ | ---------------------------------- |
| Unit                | Colocated `*.spec.ts`                      | `pnpm --filter @apps/web test`     |
| Component           | Colocated `*.test.tsx`                     | same Vitest run                    |
| Feature integration | `apps/web/test/integration/*.int-spec.tsx` | `pnpm --filter @apps/web test:int` |
| E2E                 | `apps/web/test/e2e/*.e2e-spec.ts`          | `pnpm --filter @apps/web test:e2e` |

Helpers: `apps/web/src/test/`. Detail: [specs/contracts/test-tiers.md](specs/contracts/test-tiers.md).

Layer rules (detail: [specs/contracts/architecture-layers.md](specs/contracts/architecture-layers.md)):

1. One database per service. Services talk only through contracts (gRPC or events).
2. FE talks only to the gateway over REST; never import `@packages/contracts` or `@packages/nest-dto`.
3. Validate at the gateway (`HttpZodValidationPipe`) and again on domain gRPC (`RpcZodValidationPipe`); services see models only.
4. Import existing shapes from shared packages — do not re-declare wire/request types inline.
5. Event consumers must be idempotent. Every outbound call has a timeout; retry only idempotent calls.
6. Env via `@packages/config` (backend) or `VITE_*` (web). Log via common logger + correlation ID — no `console.log`.

## 3. Bootstrap (local)

```bash
bash scripts/init.sh          # pnpm install + copy missing .env from .env.example
docker compose -f infra/docker-compose.yml up -d
pnpm turbo run build
pnpm --filter @apps/iam-service prisma:migrate
pnpm --filter @apps/merchant-service prisma:migrate
pnpm --filter @apps/iam-service dev
pnpm --filter @apps/merchant-service dev
pnpm --filter @apps/gateway dev
pnpm --filter @apps/web dev
```

Default admin (from `apps/iam-service/.env.example`): `admin@example.com` / `admin123`.

New backend service: `pnpm gen:service <name>` (copies `tools/generators/service`, adds `packages/config` env schema). Then wire contracts/proto, Prisma, gateway client, and tests. Never scaffold a service by hand.

Add a UI atom: `make add-comp name=<component>`.

## 4. Human-Controlled Zones

Agents must **not** change without explicit instruction:

- This file (`ARCHITECTURE.md`)
- `specs/contracts/*`
- An approved `specs/plans/*/SPEC.md` (`status: approved`) — propose deltas in `progress.md` instead
- Prisma migrations; changes to `packages/contracts`, `packages/api-types`, `packages/validation-schemas`, or `packages/nest-dto`
- New dependencies; deleting files

Agents **may** implement feature modules, gateway routes, web features, tests, and task progress in `feature_list.json` / `progress.md` according to an approved plan SPEC. Agents **may** update living `specs/features/<name>/` when merging a finished plan or recording applied fixes.

Never commit secrets; `.env` is gitignored.

## 5. Spec & Harness

- Living feature knowledge: `specs/features/<name>/…`
- Cross-cutting lessons: `specs/features/common-experience.md`
- Active plans: `specs/plans/NNN-slug/…`
- Fix lists: `specs/fixes-and-enhancements/`
- Intent inbox: `specs/todo-plan.md`
- Cross-cutting rules: `specs/contracts/`
- How to run the loop: [AGENTS.md](AGENTS.md), [docs/WORKFLOW.md](docs/WORKFLOW.md)

## 6. Stack skills (this tech pack)

After `/use-tech-spec-pack microservice-nest-react-monorepo`, load stack skills from:

`.agents/skills/tech-spec-packs/microservice-nest-react-monorepo/skills/`

Skill index: `.agents/skills/tech-spec-packs/microservice-nest-react-monorepo/SKILL.md`.
