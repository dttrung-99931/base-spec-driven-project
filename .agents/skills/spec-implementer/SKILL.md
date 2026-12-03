---
name: spec-implementer
description: >
  From an approved abstract SPEC.md, write IMPLEMENTATION.md + feature_list.json
  (calls /qc-gen-full-test-flows for IT; authors unit/widget itself), then execute
  the queue with do (WIP=1). Modes: <path-to-SPEC>, do, respec <slug>. Prefer
  over legacy /planner for new work after /create-spec. Explicit invocation.
disable-model-invocation: true
---

# Spec Implementer

Turn an approved product SPEC into a concrete implementation plan and execute it. Modes: `<path-to-SPEC.md>`, `do`, `respec` <slug>.

```
/spec-implementer specs/plans/NNN-slug/SPEC.md   # write IMPLEMENTATION + feature_list (no app source tree (per ARCHITECTURE))
/spec-implementer do                            # implement / verify queue (WIP=1), loop until done/blocked
/spec-implementer respec <slug>                 # refresh IMPLEMENTATION + non-verified tasks
```

Aliases for `do`: `do all`, `run all tasks`, `finish all` — still **WIP = 1** per task.

Requires explicit invocation. Product SPEC comes from **`/create-spec`**. Bug/enhance checklists use **enhance-and-fixbug**, not this skill.

**Artifacts:** `IMPLEMENTATION.md` (concrete) + `feature_list.json` (executable todos) + `progress.md`. Do **not** write `.cursor/plans/{slug}.plan.md`. Does not use feature-plan-scaffold or CreatePlan.


## Stack gate (before implement / verify)

If [ARCHITECTURE.md](../../../ARCHITECTURE.md) (or `scripts/verify.sh` / stack contracts) still says **not configured**, **stop**. Tell the user to `/use-tech-spec-pack <pack-id>` (see [README.md](../../../README.md)). Do not invent a stack.

## Paths

| Role | Path |
| --- | --- |
| Product SPEC (input) | `specs/plans/NNN-slug/SPEC.md` |
| Implementation plan | `specs/plans/NNN-slug/IMPLEMENTATION.md` |
| Tasks | `specs/plans/NNN-slug/feature_list.json` |
| Progress log | `specs/plans/NNN-slug/progress.md` |
| Raw intent | `specs/plans/NNN-slug/plan.md` |
| Templates | `specs/plans/_template/{IMPLEMENTATION.md,feature_list.json}` |
| Living feature knowledge | `specs/features/<feature>/` |
| Proofs | `artifacts/proofs/<feature-id>/<task-id>/` |
| Contracts | `specs/contracts/*`, `ARCHITECTURE.md` |

## Session start

Apply **session-startup loading rules** (conditional).

- **On path / respec:** read approved SPEC; load affected feature packs; explore via `IMPLEMENTATION.md` then Grep.
- **On `do` / each loop item:** read SPEC + IMPLEMENTATION + `feature_list.json`; load a feature pack only if not already loaded this session.

## Work proofs marker (`[need-work-proofs]`)

If `plan.md` or the user marks `[need-work-proofs]` (or asks for the same in chat):

1. List proof beats under IMPLEMENTATION **§8.4**.
2. Set `requires_screenshot: true` on the relevant integration/visual tasks in `feature_list.json`.
3. On `do`, capture under `artifacts/proofs/<feature-id>/<task-id>/` via `screenshot capture (per tech pack / ARCHITECTURE)`, **Read** PNGs, fix if visuals fail. Use the **test-proof** skill. Do not mark those tasks `verified` until proofs pass.

## Test ownership

| Layer | Who plans it | Who writes it on `do` |
| --- | --- | --- |
| Integration journeys | **`/qc-gen-full-test-flows`** (SPEC-only QC sub-agent) | Implementer (from §8.3; do not invent a parallel thin-IT list) |
| Unit | Implementer (§8.1) | Implementer |
| Widget | Implementer (§8.2) | Implementer |
| Regression (§7 suites) | Listed in IMPLEMENTATION | Run on `do` per [test-tiers](../../../specs/contracts/test-tiers.md) |

Use stack testing skills under the active tech pack `skills/` (see pack SKILL.md / ARCHITECTURE) when writing tests.

## Mode: `<path-to-SPEC.md>` (plan)

1. Resolve SPEC path. If `status` is not `approved`, stop and ask the human to approve (or finish `/create-spec`).
2. Load living knowledge for affected features; explore `app source tree (per ARCHITECTURE)` via `IMPLEMENTATION.md` then Grep. For remakes, find the **reference** surface named in the intent/`plan.md`.
3. Ask **at most 1–2** questions only when the answer changes the task list significantly. Otherwise record assumptions under Approach / Scope mapped.
4. **Invoke `/qc-gen-full-test-flows`** on this SPEC (read that skill; spawn SPEC-only QC sub-agent). Embed the returned flows under IMPLEMENTATION **§8.3**.
5. Write `IMPLEMENTATION.md` with `status: draft` and `spec: <path>`, following [specs/plans/_template/IMPLEMENTATION.md](../../../specs/plans/_template/IMPLEMENTATION.md):
   - **1. Approach** — repo how + build order
   - **2. Scope mapped / Non-Goals**
   - **3. Codebase map**
   - **4. Interface & data** (repo-concrete)
   - **5. Implied work** (each line → task)
   - **6. Reference match** (remake only; omit greenfield)
   - **7. Affected features** (regression suite paths)
   - **8. Test plan** — §8.1 unit, §8.2 widget (self), §8.3 QC flows, §8.4 journey/intercept/proofs + regression pointer to §7
   - **9. Exit criteria**
6. Write `feature_list.json` from the template (`implementation_path` set). Build tasks from:
   - Interface / code work areas
   - Each **Implied work** line
   - Each **Reference match** row (when present)
   - Unit / widget items that need their own verification task
   - QC integration journey(s) — prefer **one** (or few) tier-2 task(s) covering primary + side variants; multiple `acceptance_ref` when ACs are asserted inside the journey
   Assign `depends_on`, `acceptance_ref`, `tier` (0–3 per [test-tiers](../../../specs/contracts/test-tiers.md)), `device`, `requires_screenshot`, `test_refs`, all `status: todo`. If `[need-work-proofs]`, set `requires_screenshot: true` on proof-bearing tasks.
7. Write empty `progress.md` from the template if missing.
8. **Stop.** Do not edit `app source tree (per ARCHITECTURE)`. Tell the user to review IMPLEMENTATION (Approach / Test plan / Exit criteria) and set `status: approved` before `do`.

While IMPLEMENTATION is `draft`, `respec` may rewrite it. After `approved`, never edit IMPLEMENTATION.md unless the user explicitly instructs (propose delta in `progress.md`).

## Mode: `do`

Follow harness-core + session-startup loading rules:

1. Locate active plan (`IMPLEMENTATION.md` + `feature_list.json` under `specs/plans/`). Prefer the plan that has `in_progress` tasks, else the latest with runnable `todo`s whose SPEC + IMPLEMENTATION are both `approved`. If IMPLEMENTATION (or SPEC) is not `approved`, stop and ask.
2. Load living feature knowledge for affected features **only if** not already loaded this session.
3. **Loop** (still WIP = 1 — never two tasks in parallel):
   1. Select next task (`in_progress`, else first `todo` whose `depends_on` are all `verified`). If none remain, exit the loop.
   2. Set that task to `in_progress`.
   3. Implement only files required for that task. Re-read SPEC Out-of-Scope / ACs and IMPLEMENTATION **Non-Goals**, **Exit criteria**, and **Test plan** so verification matches the plan.
   4. Write unit/widget as planned in §8.1–8.2. Implement integration from **§8.3 QC flows only** — do not invent a parallel thin one-action IT list. Assert **UI + model**; include **intercept** when listed.
   5. Run verification via the **test-proof** skill / `scripts/verify.sh` (and `--integration` when tier ≥ 2). Capture proofs when `requires_screenshot`. Re-run **§7 Affected features** suites when this task may affect them. For journey ITs: see [Integration journeys](../../../specs/contracts/test-tiers.md#integration-journeys).
   6. Meet [definition-of-done](../../../specs/contracts/definition-of-done.md) before setting `verified`. Do not weaken asserts to greenwash.
   7. Append `progress.md`. Summarize and name the next task.
   8. If the task ends `blocked`, **stop the loop** and report to the human.
4. When the loop ends with no runnable todos left, run **Merge into feature knowledge**, then report that the queue finished (list any remaining `blocked`). Confirm IMPLEMENTATION **Exit criteria** were covered by verified tasks.

If implementation reveals a SPEC or IMPLEMENTATION problem: write **Proposed spec delta** or **Proposed implementation delta** in `progress.md`, set task `blocked` if needed, and ask the human. Do not edit approved SPEC/IMPLEMENTATION unless instructed.

## Mode: `respec <slug>`

1. Resolve `specs/plans/*-<slug>/`. Re-read `plan.md`, SPEC, and current IMPLEMENTATION. Re-read living knowledge for affected features.
2. Only while IMPLEMENTATION is `draft`, or when the user explicitly asked to change an approved IMPLEMENTATION: refresh IMPLEMENTATION sections as needed. Re-run `/qc-gen-full-test-flows` when User Flows / ACs / edges changed materially.
3. Regenerate **only** tasks that are not `verified`. Preserve `verified` tasks and their proof/notes. Keep `in_progress` only if the user confirms. Remap tasks from Implied work + Reference match + Test plan the same way as path mode.
4. Do not implement code.

## Merge into feature knowledge

When a plan queue has no remaining runnable todos (all `verified`, or finished with only non-runnable `blocked` after human stop):

1. Identify target `specs/features/<feature>/` folder(s) from Affected features / code touched.
2. **Update** living `SPEC.md` ACs / scope / notes if product behavior changed (agent merge — do this; do not only propose unless conflict with human-owned contracts). When product behavior/ACs/flows change, **bump** living SPEC frontmatter `version:` (semver: PATCH clarify; MINOR additive/changed behavior; MAJOR breaking reshape). Skip bump for formatting-only. Note the bump in `applied-fixes-and-improvements.md` when behavior-driven. See `/create-spec` living SPEC version rules.
3. **Update** `IMPLEMENTATION.md` when entry/widget/test paths moved or new primary surfaces appeared; append navigation/lookalike lessons under `experience.md` `## Source discovery` when useful.
4. **Append** a row to `applied-fixes-and-improvements.md`: what · how (test paths) · brief why. Reference the plan id (`NNN-slug`).
5. **Append** to feature `experience.md` (or `common-experience.md` if cross-cutting) only if a lesson would help a future agent.
6. Leave `specs/plans/NNN-slug/` in place as history (do not delete).

## Anti-patterns

- Do not call CreatePlan or write under `~/.cursor/plans/` for new product plans
- Do not write a parallel `.cursor/plans/{slug}.plan.md`
- Do not invent scope beyond SPEC + IMPLEMENTATION implied work
- Do not skip `/qc-gen-full-test-flows` when writing §8.3
- Do not feed the QC sub-agent IMPLEMENTATION or `app source tree (per ARCHITECTURE)`
- Do not ship Test plan with only a single thin happy-path check
- Do not cover a multi-step journey with **only** many thin isolated IT cases
- Do not mark handoff green without **intercept** detail when that exit is in scope
- Do not require work-proof screenshots unless `[need-work-proofs]` (or the user asked)
- Do not mark `verified` without the Definition of Done
- Do not parallelize tasks under `do` (still one task at a time)
- Do not use `specs/_old/` as input for new work
