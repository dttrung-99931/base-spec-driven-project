# AGENTS.md — Harness index

Spec-driven repo. Human how-to: [docs/WORKFLOW.md](docs/WORKFLOW.md).
Stack & layout: [ARCHITECTURE.md](ARCHITECTURE.md). Conventions: [README.md](README.md).

## Overview

Product SPECs and plans live under `specs/`. Agents implement one task at a time
against [ARCHITECTURE.md](ARCHITECTURE.md) and `specs/contracts/*`. First-time project setup
(including tech pack) is human-owned — see [README.md](README.md).

## Directory map

| Path | Role |
| --- | --- |
| `ARCHITECTURE.md` | Stack / layers |
| `specs/todo-plan.md` | Raw intent → `/create-spec` |
| `specs/plans/` | Plan queues (`tasks_tracking.json`, `progress.md`; update plans also hold raw SPEC + plan IMPLEMENTATION). When the queue finishes, `todo-adjustments.md` is the human inbox. `ADJUSTMENTS.md` records shipped adjustments after an adjust prompt |
| `specs/features/` | Living feature packs. A pack is the folder with `SPEC.md`: `specs/features/<name>/` or `specs/features/<group>/<name>/` (`SPEC.md`, `IMPLEMENTATION.md`, `change-log.json`, `experience.md`). The group folder has no `SPEC.md`. |
| `specs/features/todo-cross-feature.md` | Follow-ups one feature needs from another that is not built yet, one section per trigger feature. `/spec-implementer` and `/implementer` write it and move entries to `todo-adjustments.md` when the trigger ships |
| `specs/contracts/` | DoD, test tiers, UI, layers, domain |
| `specs/fixes-and-enhancements/` | Bug / enhance checklists |
| `design/` | Docs for `/ui-design` (`README.md`, `_template/design-notes.md`). The workspace itself comes from the tech pack (e.g. Flutter `lib/design/`) |
| `docs/` | Human background (WORKFLOW, …) |
| `scripts/` | `init.sh`, `verify.sh` (from the tech pack). `check_specs.py` checks plans against SPECs; `hooks/` holds the Claude Code verify reminder; `tests/` tests both |
| `qc_test/` | QC campaign history (`/qc-test` only). Mirrors the pack: `qc_test/<name>/` or `qc_test/<group>/<name>/`. |
| `artifacts/proofs/` | Screenshots / verify logs |
| `.agents/rules/` | Always-on rules, `.md` (source of truth). `.claude/rules` is a symlink to it; `.cursor/rules/` holds one `.mdc` symlink per rule file |
| `.agents/references/` | Steps shared by several skills (adjustment, git checkpoint). Read only when a skill says so |
| `.agents/skills/` | Workflow + `feature-<name>` (Cursor loads when needed) |
| `.agents/skill-templates/feature-<leaf>/SKILL.md` | Template for a feature knowledge skill. Not loaded by Cursor. Copied to `.agents/skills/feature-<leaf>/` when a spec-implementer queue is finished |

## Workflow

Humans + agents develop in this loop (detail: [docs/WORKFLOW.md](docs/WORKFLOW.md)):

0. **UI design (optional, first step)** — `/ui-design` designs screens and keeps the design notes (intent, behavior, changes). Standalone: no other skill reads it. After the design is approved, `/ui-design update-prd` updates the PRD feature doc.
1. **Intent** — write `specs/todo-plan.md`
2. **Product SPEC** — `/create-spec draft` writes `specs/features/<name>/SPEC.md` → human sets `status: approved`
3. **Implementation plan** — `/spec-implementer specs/features/<name>/SPEC.md` writes living IMPLEMENTATION + a plan queue → human approves IMPLEMENTATION
4. **Build** — `/spec-implementer do` (all tasks, one at a time, one report at the end; `do-one` for a single task; verify via `/test-proof`; append `change-log.json`). Tasks end as `implemented`
   - **Independent check** — `do` ends with `/verify-implementation`: a fresh sub-agent grades every AC, up to 3 fix rounds. Only its passes make a task `verified`. The user can turn it off per plan with `verify_implementation: false` in IMPLEMENTATION; tasks then end at `implemented`
5. **Existing behavior** — `/mirror-spec` writes a living SPEC from a screen that already exists, then a reference-match IMPLEMENTATION. It does not rebuild the screen. `do` runs only when you say to finish.
6. **Common change** — `/implementer` (plan-folder SPEC + IMPLEMENTATION) → approve → `do`. No new feature folder unless a feature changes.
7. **Fixes / enhances** — checklists in `specs/fixes-and-enhancements/` → `/enhance-and-fixbug` (`bugfix` or `update` by intent, `plan: null`). A checkbox that changes product behavior updates living SPEC and IMPLEMENTATION, then the code.
8. **QC** — optional `/qc-test` for deeper integration campaigns. Fail-fix matches the current SPEC; it does not rewrite it.
9. **Manual edits** — `/test-manual-changes` inventories the user's uncommitted hand edits, pins their values with the lowest tier that proves them, and reports. It never reverts or restyles those edits.
10. **Unattended run** — `/autowork [tasks | @file | /skill args]` does the task list alone with proof for each task, keeps the Mac awake, and sleeps it when finished. It picks the recommended option for ambiguities and logs them. In a clean git repo it works on its own branch with one commit per task, and never pushes.

Ownership: human owns ARCHITECTURE, contracts, and **approved** SPEC/IMPLEMENTATION, and writes asks in `todo-adjustments.md` and `specs/fixes-and-enhancements/`.
Agents own `tasks_tracking.json`, `progress.md`, `change-log.json`, code/tests, one task at a time. The agent creates the `todo-adjustments.md` note when a queue finishes and clears it back to that note after a successful adjust. A finished-plan adjust, and an `/enhance-and-fixbug` checkbox that changes product behavior, are explicit instructions to update living SPEC and IMPLEMENTATION (show the delta, then implement). Mid-flight `do` changes only the ACs listed in the approved plan's **Spec delta**; for any other AC it proposes a delta.

## Stack & Architecture

- Follow [ARCHITECTURE.md](ARCHITECTURE.md) (layers, DI, folder map).
- Obey `specs/contracts/*` (definition-of-done, test-tiers, ui-contract, architecture-layers, domain-invariants).
- Verify:

```bash
bash scripts/init.sh
bash scripts/verify.sh
bash scripts/verify.sh --fast
python3 scripts/check_specs.py                 # plans vs SPECs (verify.sh runs it too)
python3 scripts/check_specs.py --delta NNN-slug # how the ACs changed since approval
```

## Domain knowledge

Per-feature knowledge is packed as `.agents/skills/feature-<name>/` (points at that
feature’s pack). The leaf folder name is `<name>`. A pack is `specs/features/<name>/` or
`specs/features/<group>/<name>/`. Search both; if two packs share the same leaf name, stop
and ask. Cursor loads the matching skill when that feature is in scope — then Grep if needed.
When `/spec-implementer do` finishes and every task is closed (`verified`, or `implemented` when `verify_implementation: false`), copy
`.agents/skill-templates/feature-<leaf>/SKILL.md` to `.agents/skills/feature-<name>/SKILL.md`
(`<leaf>` is that leaf name), point it at the pack, and leave an existing skill file in place.
Skip the copy when the queue stopped on `blocked`.
Cross-cutting: `specs/features/common-experience.md`. Ignore `specs/_old/`.

`experience.md` is agent knowledge (recurring mistake, best practice, or easy-to-miss feature behavior). It is not a second copy of a SPEC/AC change — those stay in the living SPEC and `change-log.json` `spec_impact`. Skip a note when the SPEC already says the same thing.

## Rules

Always-on: `.agents/rules/` (harness core, session load map, contract pointers).

1. **One task `in_progress` at a time** — one `tasks_tracking.json` task (or one enhance checkbox).
2. **Human-owned** — do not edit ARCHITECTURE, contracts, or approved SPEC/IMPLEMENTATION unless instructed. A finished-plan `todo-adjustments.md` ask and an `/enhance-and-fixbug` checkbox that changes product behavior count as that instruction.
3. **Minimal diff** — only files required for the active task.
4. **No unverified claims** — the builder marks a plan task `"implemented"` (`scripts/verify.sh` + proofs when required); `"verified"` only after a `/verify-implementation` pass. `scripts/check_specs.py` rejects it otherwise.
5. **Rules & skills live in `.agents/`** — edit only `.agents/rules/` and `.agents/skills/`. `.claude/rules` and `.claude/skills` are symlinks to them, and `.cursor/skills` is a symlink. `.cursor/rules/` holds only `<name>.mdc` symlinks to `.agents/rules/<name>.md`, one per rule file (`ln -s ../../.agents/rules/<name>.md .cursor/rules/<name>.mdc`). When you add a rule file, add its link too. Never write rule content under `.cursor/`.
6. **Follow-ups go to `todo.md`** — open decisions and deferred work from implementing go in the feature pack's `todo.md` as `- [ ]` bullets, not only in chat. See `.agents/rules/harness-core.md`.
7. **Cross-feature follow-ups go to `specs/features/todo-cross-feature.md`** — what a feature mocks or lacks because another feature is not built. Only `/spec-implementer` and `/implementer` read and write it. See `.agents/rules/harness-core.md`.

## Git & safety

- Do not commit secrets (`.env`); do not force-push main or skip hooks unless asked.
- Do not run destructive migrations / wipe storage without asking.
- Do not edit human-owned core unless the user explicitly instructs.
