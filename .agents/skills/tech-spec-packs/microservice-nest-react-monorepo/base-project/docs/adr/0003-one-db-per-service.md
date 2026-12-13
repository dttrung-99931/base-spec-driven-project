# ADR 0003: One database per service + Prisma

## Status

Accepted

## Context

Shared tables couple services and break independent deployability.

## Decision

Each service owns its Postgres database and Prisma schema. Only the repository layer touches Prisma.

## Consequences

- No cross-service SQL or Prisma imports
- Cross-service data moves through gRPC or events
- Migrations live under each service's `prisma/`
