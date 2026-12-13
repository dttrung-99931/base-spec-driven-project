# ADR 0007: Shared validation-schemas + nest-dto double validation

## Status

Accepted

## Context

REST and gRPC boundaries need one Zod source usable by FE forms and BE Nest controllers. Gateway alone is not enough: domain services can be called outside the gateway and must stay safe.

## Decision

- `@packages/validation-schemas` owns shared Zod schemas (BE + FE).
- `@packages/nest-dto` wraps those schemas with nestjs-zod `createZodDto` and exports `HttpZodValidationPipe` / `RpcZodValidationPipe`.
- `@packages/api-types` exports `z.infer` types for gateway/FE typing (no schema ownership).
- Gateway validates REST with nest-dto; iam/merchant validate gRPC payloads again with the same DTOs, then map to internal models.
- Event Zod stays in `@packages/contracts` (BE only).

## Consequences

- Schema changes happen once in validation-schemas and flow to nest-dto / api-types / FE.
- Web must not import nest-dto or contracts.
- Controllers own DTO↔model mapping; services stay model-only.
