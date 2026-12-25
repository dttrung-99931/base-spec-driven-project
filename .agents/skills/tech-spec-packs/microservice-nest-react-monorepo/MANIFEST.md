# MANIFEST — microservice-nest-react-monorepo

| Field            | Value                                                                                                        |
| ---------------- | ------------------------------------------------------------------------------------------------------------ |
| pack_id          | `microservice-nest-react-monorepo`                                                                                               |
| stack_tags       | nestjs, vite, react, prisma, grpc, turborepo, pnpm                                                           |
| source_kind      | NestJS + Vite React microservice monorepo starter (git-aware extract)                                        |
| extracted_at     | 2026-12-03                                                                                                   |
| template_feature | `merchant-application`                                                                                       |
| base_project     | [`base-project/`](base-project/) (root package `base-microservice-nestjs-project`, workspaces `@packages/*`) |

## Included

- `base-project/` — git-aware monorepo: `apps/gateway`, `apps/iam-service`, `apps/merchant-service`, `apps/web` (auth, home, merchant-application, admin-merchant-applications), `packages/*`, `infra/`, `tools/generators/`, root tooling, `docs/adr/`, BE unit/integration/e2e tests
- FE test pyramid on `@apps/web`: Vitest unit (`*.spec.ts`) + component (`*.test.tsx`) + feature-int (`test/integration/*.int-spec.tsx`) + Playwright e2e (`test/e2e/*.e2e-spec.ts`); auth samples included
- Authored `ARCHITECTURE.md` + `contracts/*` (PACK_STRUCTURE schema; not a dump of source product specs)
- Authored pack `scripts/init.sh`, `verify.sh`
- Authored `common-experience.md` — **header stub only** (source had no `specs/features/common-experience.md`; no product-domain notes invented)
- `base-project/design/` — Turborepo design monorepo shell: root holds only turbo (no app), starter app `apps/web/` (React + Vite, no feature screens), root `design` script, ESLint ignore `design/**`
- Stack skills: `nestjs-best-practices`, `frontend-design`, `ui-design`

## Excluded

- Source product docs: `docs/prd/`, `docs/ddd/`, `docs/source-arch/` (restructured into pack `ARCHITECTURE.md`)
- Source `AGENTS.md` and `.agents/` inside `base-project/` (skills live under pack `skills/`)
- Source `.cursor/plans/` product plans; `skills-lock.json`
- `contracts/domain-invariants.md` (merchant approve/reject rules are product ACs, not stack invariants)
- Harness-core workflow skills (`spec-feature`, `mirror-feature`, `plan-*`, `implement`, `verify-implementation`, `gen-test-flows`, `qc-test`, `quick-fix`, `test-proof`, extract/use meta)
- Gitignored / build artifacts (`node_modules`, `dist`, `.env`, `.git`)
- Machine-local absolute paths

## Notes

- Package/display names were already portable (`@packages/*`, `base-microservice-nestjs-project`); no rename.
- Auth + IAM kept as hard deps so login and role redirects still work with the merchant template.
- Admin merchant-application pages kept as part of the same vertical.
- FE tests: Vitest + Testing Library + Playwright (see contracts `test-tiers.md`); default verify runs FE unit/component via turbo `test`.
- On `/use-tech-spec-pack`, `common-experience.md` → `specs/features/common-experience.md`.
