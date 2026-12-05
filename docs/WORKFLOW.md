# How we develop (humans + agents)

Short how-to. Agent index: [AGENTS.md](../AGENTS.md). First-init / tech packs: [README.md](../README.md).

**`docs/` vs `specs/`:** `docs/` = human background. `specs/` = harness material (contracts, feature packs, plans, fix todos). Agents follow `specs/contracts/` and [ARCHITECTURE.md](../ARCHITECTURE.md).

## 1. Ownership

| Artifact | Owner | Agents may |
| --- | --- | --- |
| `specs/todo-plan.md` | Human | Read; clear after successful `/create-spec draft` or `/implementer` |
| Living `specs/features/<name>/SPEC.md` while `draft` | Agent drafts, human reviews | Rewrite via `/create-spec draft\|respec` |
| Living SPEC when `approved` | Human | Not edit (propose delta in `progress.md`) |
| Living `IMPLEMENTATION.md` while `draft` | Agent drafts, human reviews | Rewrite via `/spec-implementer` path\|respec |
| Living IMPLEMENTATION when `approved` | Human | Not edit (propose delta in `progress.md`) |
| Update-plan `IMPLEMENTATION.md` | Same draft/approved split | `/implementer` path\|respec; patch living IMPLEMENTATION on `do`, do not replace it |
| `specs/features/<name>/change-log.json` | Agent | Append-only (`feature-impl` / `update` / `bugfix`); last entry editable in the session that wrote it |
| `ARCHITECTURE.md`, `specs/contracts/*` | Human | Not edit unless instructed |
| `tasks_tracking.json`, `progress.md`, app code, tests | Agent (per task) | Update within WIP=1 |
| `artifacts/proofs/` | Generated | Create; gitignored |

## 2. New work (create-spec + spec-implementer)

1. Write intent in `specs/todo-plan.md`.
2. `/create-spec draft` → review `specs/features/<name>/SPEC.md` → set `status: approved`.
3. `/spec-implementer specs/features/<name>/SPEC.md` → review living IMPLEMENTATION → set `status: approved`.
4. `/spec-implementer do` (WIP = 1). Each verified task appends `change-log.json` (`type: feature-impl`).
5. Mid-flight changes: Proposed delta in `progress.md` → human edits → `/create-spec respec` and/or `/spec-implementer respec`.
6. Same-session adjust (queue already finished in this chat): implement in that turn (no extra `do`). `ADJUSTMENTS.md` has one heading per concern; further tweaks on that concern append or update bullets. Approved SPEC / IMPLEMENTATION stay frozen. `progress.md` gets one pointer only: `### YYYY-MM-DD — adjustments at ADJUSTMENTS.md`. Each tweak re-runs the full plan gate before `verified`. A small UI tweak does not capture screenshots; a big change or an explicit proof ask does. The original UI queue still has one proof task. A later session is a new plan.

Product SPECs can be drafted before a tech pack; do not run `do` until a pack is plugged in (see README).

## 3. Common change (`/implementer`)

One review, for a complex change to an existing feature or for repo work that is not a feature (app icon, enable a platform, tooling). Quick checklists stay on `/enhance-and-fixbug`.

1. Write the change in `specs/todo-plan.md`.
2. `/implementer` → review plan-folder `IMPLEMENTATION.md` → set `status: approved`.
3. `/implementer do`. No new feature folder unless a feature changes. When it does, patch living IMPLEMENTATION (and SPEC + version when product ACs change) and append `change-log.json` (`type: update`).
4. Same-session adjust: implement in that turn. One `ADJUSTMENTS.md` heading per concern; later tweaks on it append or update bullets and add a task. Do not edit the approved plan IMPLEMENTATION. `progress.md` points once at `ADJUSTMENTS.md`. Before `verified`, re-run `scripts/verify.sh` and the plan’s existing tests. Screenshot only when the adjustment is a big UI change or you asked for proof; the original UI queue still has one proof task.

## 4. Bug / enhancement list

Checklists in `specs/fixes-and-enhancements/<feature>/todo.md` or `todo-common.md`.

```
/enhance-and-fixbug
```

On done: remove the todo line; append `change-log.json` with `plan: null` and `type` by intent — `bugfix` when correcting broken behavior, `update` for enhances / desired-new-behavior (same rule as harness-core). Do not default every enhance-and-fixbug item to `bugfix`.

Tier tokens and proof rules: [specs/contracts/test-tiers.md](../specs/contracts/test-tiers.md).

## 5. Definition of Done

Before `"verified"` / done: [specs/contracts/definition-of-done.md](../specs/contracts/definition-of-done.md) and `/test-proof`.

## 6. Commands

```bash
bash scripts/init.sh
bash scripts/verify.sh
bash scripts/verify.sh --fast
```

Exact stack gates come from the plugged-in tech pack’s scripts and contracts.

## 7. Folder map

See [AGENTS.md — Directory map](../AGENTS.md#directory-map) and [README.md](../README.md).
