# NestJS + React microservice monorepo

Opinionated template for NestJS microservices with a Vite React web app. Backend services talk over gRPC/events; browsers talk REST to the gateway.

## Docs map (start here)

| Doc                                                                         | Purpose            |
| --------------------------------------------------------------------------- | ------------------ |
| [`ARCHITECTURE.md`](../ARCHITECTURE.md) (pack / project root after plug-in) | Stack architecture |
| [`docs/adr/`](docs/adr/)                                                    | ADRs               |

Harness contracts and workflow live under `specs/` and `AGENTS.md` after `/use-tech-spec-pack microservice-nest-react-monorepo`.

## Layout

- `apps/gateway` — REST entry; JWT auth; gRPC to IAM + merchant
- `apps/iam-service` — users, login/register, JWT, admin seed
- `apps/merchant-service` — merchant applications + admin approve/reject (template feature)
- `apps/web` — Vite React SPA
- `packages/validation-schemas` — shared Zod (BE + FE)
- `packages/nest-dto` — nestjs-zod DTOs + pipes (BE only)
- `packages/contracts` — protos + event schemas (backend only)
- `packages/api-types` — public REST `z.infer` types (gateway + web)
- `packages/common`, `packages/config`, `packages/ui`

## Bootstrap

Prefer pack scripts after plug-in:

```bash
bash scripts/init.sh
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

## Common commands

```bash
pnpm turbo run lint typecheck test
pnpm contracts:lint
pnpm gen:service <name>   # Nest CLI scaffold → apps/<name>-service + packages/config env schema
pnpm --filter @packages/<service> prisma:generate   # if the service uses Prisma
pnpm --filter @packages/<service> dev               # nest start --watch
bash scripts/verify.sh
```

After `gen:service`: confirm `packages/config/src/schemas/<name>-service.ts` (generator adds it), then wire contracts/proto, Prisma, gateway gRPC client, and tests. Copy `apps/<name>-service/.env.example` → `.env` for local runs.
