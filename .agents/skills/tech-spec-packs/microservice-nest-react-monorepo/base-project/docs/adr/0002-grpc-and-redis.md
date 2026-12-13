# ADR 0002: gRPC sync + Redis async

## Status

Accepted

## Context

Services need typed request/response calls and decoupled async notifications.

## Decision

- Synchronous internal calls use gRPC with contracts in `packages/contracts`
- Asynchronous events use Redis pub/sub (`task.created` as the first example)
- Consumers must be idempotent (keyed by `eventId`)

## Consequences

- Proto changes go through `buf lint` / `buf breaking`
- Outbound Redis publish uses timeouts from `@packages/common`
- Gateway (REST) and notifications worker are deferred but fit this model
