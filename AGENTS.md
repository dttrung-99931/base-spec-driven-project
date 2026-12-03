# AGENTS.md — Harness index

Spec-driven repo. Human how-to: [docs/WORKFLOW.md](docs/WORKFLOW.md).
Stack & layout: [ARCHITECTURE.md](ARCHITECTURE.md). Conventions: [README.md](README.md).

## Overview

Product SPECs and plans live under `specs/`. Agents implement one task at a time (WIP = 1)
against [ARCHITECTURE.md](ARCHITECTURE.md) and `specs/contracts/*`. First-time project setup
(including tech pack) is human-owned — see [README.md](README.md).

## Directory map

| Path | Role |
| --- | --- |
| `ARCHITECTURE.md` | Stack / layers |
| `specs/todo-plan.md` | Raw intent → `/create-spec` |
| `specs/plans/` | Plan packages (SPEC, IMPLEMENTATION, feature_list, progress) |
| `specs/features/` | Living feature knowledge |
| `specs/contracts/` | DoD, test tiers, UI, layers, domain |
| `specs/fixes-and-enhancements/` | Bug / enhance checklists |
| `docs/` | Human background (WORKFLOW, …) |
| `scripts/` | `init.sh`, `verify.sh` |
| `qc_test/` | QC campaign history (`/qc-test` only) |
| `artifacts/proofs/` | Screenshots / verify logs |
| `.cursor/rules/` | Always-on harness rules |
| `.agents/skills/` | Workflow + `feature-<name>` (Cursor loads when needed) |

## Workflow

Humans + agents develop in this loop (detail: [docs/WORKFLOW.md](docs/WORKFLOW.md)):

1. **Intent** — write `specs/todo-plan.md`
2. **Product SPEC** — `/create-spec draft` → human sets `status: approved`
3. **Implementation plan** — `/spec-implementer <SPEC path>` → human approves IMPLEMENTATION
4. **Build** — `/spec-implementer do` (WIP = 1; verify via `/test-proof`)
5. **Merge knowledge** — living pack under `specs/features/<name>/`
6. **Fixes** — checklists in `specs/fixes-and-enhancements/` → `/enhance-and-fixbug`
7. **QC** — optional `/qc-test` for deeper integration campaigns

Ownership: human owns ARCHITECTURE, contracts, and **approved** SPEC/IMPLEMENTATION;
agents own `feature_list.json`, `progress.md`, code/tests within WIP = 1.

## Stack & Architecture

- Follow [ARCHITECTURE.md](ARCHITECTURE.md) (layers, DI, folder map).
- Obey `specs/contracts/*` (definition-of-done, test-tiers, ui-contract, architecture-layers, domain-invariants).
- Verify:

```bash
bash scripts/init.sh
bash scripts/verify.sh
bash scripts/verify.sh --fast
```

## Domain knowledge

Per-feature knowledge is packed as `.agents/skills/feature-<name>/` (points at
`specs/features/<name>/`). Cursor loads the matching skill when that feature is in scope —
then Grep if needed. Cross-cutting: `specs/features/common-experience.md`. Ignore `specs/_old/`.

## Rules

Always-on: `.cursor/rules/` (harness core, session load map, contract pointers).

1. **WIP = 1** — one `feature_list.json` task (or one enhance checkbox) at a time.
2. **Human-owned** — do not edit ARCHITECTURE, contracts, or approved SPEC/IMPLEMENTATION unless instructed.
3. **Minimal diff** — only files required for the active task.
4. **No unverified claims** — `"verified"` / done only after DoD (`scripts/verify.sh` + proofs when required).

## Git & safety

- Do not commit secrets (`.env`); do not force-push main or skip hooks unless asked.
- Do not run destructive migrations / wipe storage without asking.
- Do not edit human-owned core unless the user explicitly instructs.
