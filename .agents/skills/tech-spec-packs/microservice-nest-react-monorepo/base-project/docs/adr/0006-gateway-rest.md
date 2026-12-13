# ADR 0006: REST gateway as the only external API

## Status

Accepted

## Context

Clients should not call internal gRPC services directly.

## Decision

`apps/gateway` exposes REST. It is the only public HTTP entry. Internal sync calls to domain services (e.g. `iam-service`, `merchant-service`) use gRPC with timeouts and correlation-id metadata.

## Consequences

- No business DB in the gateway
- Domain services stay reachable only via contracts
- Correlation IDs are created (or accepted) at the gateway and propagated inbound
