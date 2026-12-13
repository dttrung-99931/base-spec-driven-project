# ADR 0004: Zod at boundaries

## Status

Accepted

## Context

Invalid input and bad env config fail late and confuse agents.

## Decision

Validate all external input with Zod DTOs. Validate environment with `@packages/config` at startup (fail fast).

## Consequences

- Controllers parse with Zod before calling services
- `process.env` is not read outside `@packages/config` / service env modules
