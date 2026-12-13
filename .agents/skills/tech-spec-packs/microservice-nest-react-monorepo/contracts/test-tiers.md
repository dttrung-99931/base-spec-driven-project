# Test Tiers

Shared by plan tasks (`tier` on each task) and enhance-and-fixbug checklist tokens. The tier is the **highest** test level that must be reached — not a mandate to write every lower level. Skip lower levels when they add nothing useful.

| Tier | Ceiling (BE or FE)                              | Notes                                                                     |
| ---- | ----------------------------------------------- | ------------------------------------------------------------------------- |
| 0    | Code only                                       | No new tests; still regress coupled parts when the change may affect them |
| 1    | BE integration **or** FE feature integration    | Default when unspecified. Docker (BE) or mocked HTTP (FE). Unit / component tests are optional below the ceiling when cheap and useful |
| 2    | BE service/gateway e2e **or** FE Playwright e2e | Few critical flows                                                        |
| 3    | — not defined on this stack                     | If a todo says `3`, ask which of 0–2 was meant                            |

Tier meaning is stack-specific: each tech pack defines it. The core skills only say "highest level that must be reached".

## Backend

| Level       | Location                                                                      | Command                                                      |
| ----------- | ----------------------------------------------------------------------------- | ------------------------------------------------------------ |
| Unit        | Colocated `*.spec.ts` (mock repository/ports with `Test.createTestingModule`) | `pnpm turbo run test` / `pnpm --filter @repo/<pkg> test`     |
| Integration | `apps/<svc>/test/integration/*.int-spec.ts` (Testcontainers / compose)        | `pnpm --filter @repo/<svc> test:int`                         |
| E2E         | `apps/<svc>/test/e2e/*.e2e-spec.ts`                                           | `pnpm --filter @repo/<svc> test:e2e`                         |
| Contract    | `packages/contracts` protos + event Zod                                       | `pnpm contracts:lint` (+ `contracts:breaking` when relevant) |

## Frontend (`apps/web`)

| Level               | Location                                                                | Command                                 |
| ------------------- | ----------------------------------------------------------------------- | --------------------------------------- |
| Unit                | Colocated `*.spec.ts` (mappers/models/utils; no React)                  | `pnpm --filter @repo/web test` (Vitest) |
| Component           | Colocated `*.test.tsx` (RTL; hooks/services mocked)                     | same Vitest run                         |
| Feature integration | `apps/web/test/integration/*.int-spec.tsx` (mocked HTTP / fake service) | `pnpm --filter @repo/web test:int`      |
| E2E                 | `apps/web/test/e2e/*.e2e-spec.ts` (Playwright)                          | `pnpm --filter @repo/web test:e2e`      |

## Pyramid

Many unit (and FE component) tests, some integration tests, few e2e. Bug fix: write a failing test that reproduces it first, then fix. New behavior gets a test at the tier’s level (or lower when that covers it more cheaply). Tests must not depend on order.

## Proof (`p` / `requires_screenshot`)

- enhance-and-fixbug: trailing `p` only on tier **2** (Playwright / UI flows), e.g. `2p`. Ignore `p` on tiers 0 and 1.
- plan tasks: set `"requires_screenshot": true` on the task.
- Screenshot proof is **separate** from automated Playwright e2e — use proof when visuals must be inspected.

**Output:** `artifacts/proofs/{group-or-feature-id}/{task-slug-or-id}/NN-<short-name>.png`

Inspect each PNG with the native **Read** tool. Fix visuals before marking verified.

## Default verify gate

`bash scripts/verify.sh` runs lint + typecheck + unit (+ FE Vitest unit/component via turbo `test`) + `contracts:lint`. It does **not** run BE/FE integration or e2e by default. Run them explicitly when the task tier requires them (tier ≥ 1 → `test:int`, tier 2 → `test:e2e`):

```bash
pnpm --filter @repo/<service> test:int
pnpm --filter @repo/<service> test:e2e
pnpm --filter @repo/web test:int
pnpm --filter @repo/web test:e2e
```

Stack testing guidance: `.agents/skills/tech-spec-packs/microservice-nest-react-monorepo/skills/`.
