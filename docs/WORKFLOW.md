# How we develop (humans + agents)

Short how-to. Agent index: [AGENTS.md](../AGENTS.md). First-init / tech packs: [README.md](../README.md).

**`docs/` vs `specs/`:** `docs/` = human background. `specs/` = harness material (contracts, feature packs, plans, fix todos). Agents follow `specs/contracts/` and [ARCHITECTURE.md](../ARCHITECTURE.md).

## 1. Ownership

| Artifact | Owner | Agents may |
| --- | --- | --- |
| `specs/todo-plan.md` | Human | Read; clear after successful `/create-spec draft` |
| Plan `SPEC.md` while `status: draft` | Agent drafts, human reviews | Rewrite via `/create-spec draft\|respec` |
| Plan `SPEC.md` when `status: approved` | Human | Not edit (propose delta in `progress.md`) |
| Plan `IMPLEMENTATION.md` while `status: draft` | Agent drafts, human reviews | Rewrite via `/spec-implementer` path\|respec |
| Plan `IMPLEMENTATION.md` when `status: approved` | Human | Not edit (propose delta in `progress.md`) |
| `specs/features/<name>/` knowledge pack | Shared | Read always; update on plan merge / enhance done |
| `ARCHITECTURE.md`, `specs/contracts/*` | Human | Not edit unless instructed |
| `feature_list.json`, `progress.md`, app code, tests | Agent (per task) | Update within WIP=1 |
| `artifacts/proofs/` | Generated | Create; gitignored |

## 2. New work (create-spec + spec-implementer)

1. Write intent in `specs/todo-plan.md`.
2. `/create-spec draft` → review SPEC → set `status: approved`.
3. `/spec-implementer specs/plans/NNN-slug/SPEC.md` → review IMPLEMENTATION → set `status: approved`.
4. `/spec-implementer do` (WIP = 1).
5. Merge into `specs/features/<name>/` when the queue finishes.
6. Mid-flight changes: Proposed delta in `progress.md` → human edits → `/create-spec respec` and/or `/spec-implementer respec`.

Product SPECs can be drafted before a tech pack; do not implement until a pack is plugged in (see README).

## 3. Bug / enhancement list

Checklists in `specs/fixes-and-enhancements/<feature>/todo.md` or `todo-common.md`.

```
/enhance-and-fixbug
```

Tier tokens and proof rules: [specs/contracts/test-tiers.md](../specs/contracts/test-tiers.md).

## 4. Definition of Done

Before `"verified"` / done: [specs/contracts/definition-of-done.md](../specs/contracts/definition-of-done.md) and `/test-proof`.

## 5. Commands

```bash
bash scripts/init.sh
bash scripts/verify.sh
bash scripts/verify.sh --fast
```

Exact stack gates come from the plugged-in tech pack’s scripts and contracts.

## 6. Folder map

See [AGENTS.md — Directory map](../AGENTS.md#directory-map) and [README.md](../README.md).
