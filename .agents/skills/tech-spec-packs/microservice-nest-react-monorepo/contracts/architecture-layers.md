# Architecture Layers Contract

Normative rules for every feature on this NestJS + Vite React monorepo stack.

## Backend layers

| Layer          | Location                      | May depend on                    | Must not                                |
| -------------- | ----------------------------- | -------------------------------- | --------------------------------------- |
| Controller     | `apps/<svc>/src/modules/<f>/` | nest-dto pipes, mappers, service | Prisma, repository, other apps          |
| Service        | same module                   | models, repository, ports        | transport DTOs, Prisma client directly  |
| Repository     | same module                   | Prisma                           | business rules belonging in the service |
| Model / mapper | `models/`, `mappers/`         | domain shapes                    | HTTP/gRPC wire types as the service API |

## Frontend layers

| Layer            | Location                                            | May depend on                                   | Must not                                            |
| ---------------- | --------------------------------------------------- | ----------------------------------------------- | --------------------------------------------------- |
| Page / component | `apps/web/src/features/<f>/pages`, `components`     | hooks, models, `@repo/ui`                       | axios directly, `@repo/contracts`, `@repo/nest-dto` |
| Hook             | `…/hooks`                                           | service interface, TanStack Query/Form          | concrete HTTP details beyond the service            |
| Service          | `…/services` (`*.service.ts` + `*.service.impl.ts`) | `@repo/api-types`, axios shared client, mappers | pages/hooks importing the impl type                 |
| Model / mapper   | `…/models`, `…/mappers`                             | Zod/`z.infer` from shared packages              | re-declared inline wire shapes                      |

## Package audience

| Package                         | Audience      | Rule                               |
| ------------------------------- | ------------- | ---------------------------------- |
| `@repo/validation-schemas`      | BE + FE       | Shared Zod source of truth         |
| `@repo/nest-dto`                | BE only       | Web must never import              |
| `@repo/contracts`               | BE only       | Web must never import              |
| `@repo/api-types`               | Gateway + web | Public REST `z.infer` types        |
| `@repo/common` / `@repo/config` | BE            | Logger, filters, env schemas       |
| `@repo/ui`                      | FE            | Shared atoms; dedupe React in Vite |

## Rules

1. **Unidirectional dependency (BE):** controller → service → repository. Services never import controllers.
2. **Double validation:** gateway uses `HttpZodValidationPipe`; domain gRPC controllers use `RpcZodValidationPipe`; then map DTO → model. Services see models only.
3. **One DB per service:** never query another service’s tables or import its app code. Talk via gRPC or events.
4. **FE → gateway only:** REST via axios (`VITE_API_URL`). Prefer existing `@repo/api-types` / `@repo/validation-schemas` shapes.
5. **Events:** publish facts that already happened; consumers must be idempotent. Event Zod in `@repo/contracts` must match publish payloads (including `correlationId`).
6. **Timeouts / retries:** every outbound call has a timeout; retry only idempotent calls.
7. **Env:** backend schemas under `packages/config/src/schemas/` + colocated `.env.example`; web uses `VITE_*` only.
8. **ESLint boundary:** an app may import `packages/*`, never another `apps/*`.

See also: [ARCHITECTURE.md](../../ARCHITECTURE.md).
