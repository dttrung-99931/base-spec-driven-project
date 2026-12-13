# ADR 0001: pnpm workspaces + Turborepo

## Status

Accepted

## Context

We need a NestJS microservices template that stays consistent across services and is friendly to coding agents.

## Decision

Use pnpm workspaces with Turborepo for `apps/*` and `packages/*`.

## Consequences

- Affected-only lint/typecheck/test via Turborepo
- Shared packages versioned in-repo with `workspace:*`
- Agents must add services through `pnpm gen:service` (Nest CLI–based template under `tools/generators/service`), not by copying ad hoc or running raw `nest new` into `apps/`
- `gen:service` also adds a Zod env schema under `packages/config` and wires the app `env.ts` to it; each service owns `.env.example` / `.env` (no shared root runtime env)
