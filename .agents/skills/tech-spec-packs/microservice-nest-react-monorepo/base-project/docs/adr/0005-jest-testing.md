# ADR 0005: Jest for the test pyramid

## Status

Accepted

## Context

NestJS relies on decorator metadata. Vitest needs an SWC plugin to match that behavior.

## Decision

Use Jest (Nest default) for unit, integration (Testcontainers), and e2e tests.

## Consequences

- Colocated `*.spec.ts` unit tests
- `test/integration/*.int-spec.ts` and `test/e2e/*.e2e-spec.ts`
- Switching to Vitest requires verifying decorator metadata first
