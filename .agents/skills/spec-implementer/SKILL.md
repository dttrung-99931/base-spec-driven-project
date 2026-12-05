---
name: spec-implementer
description: >
  From an approved living feature SPEC.md, write living IMPLEMENTATION.md and a
  plan folder (tasks_tracking.json; calls /qc-gen-full-test-flows for
  IT; authors unit/widget itself), then execute the queue with do (WIP=1). Modes:
  <path-to-SPEC>, do, respec <slug>. Explicit invocation after /create-spec.
disable-model-invocation: true
---

# Spec Implementer

Turn an approved **new-feature** product SPEC into a living IMPLEMENTATION and a plan queue, then execute it. Modes: `<path-to-SPEC.md>`, `do`, `respec` <slug>.

```
/spec-implementer specs/features/<feature>/SPEC.md   # write living IMPLEMENTATION + plan queue (no app source)
/spec-implementer do                                 # implement / verify queue (WIP=1), loop until done/blocked
/spec-implementer respec <slug>                      # refresh IMPLEMENTATION + non-verified tasks
```

Aliases for `do`: `do all`, `run all tasks`, `finish all` — still **WIP = 1** per task.

Requires explicit invocation. Product SPEC comes from **`/create-spec`**. Common changes use **`/implementer`**. Bug/enhance checklists use **enhance-and-fixbug**.

**Artifacts:** living `IMPLEMENTATION.md` + `specs/plans/NNN-slug/{tasks_tracking.json, progress.md}`. Do **not** write `.cursor/plans/{slug}.plan.md`. Does not use feature-plan-scaffold or CreatePlan.

## Stack gate (before implement / verify)

If [ARCHITECTURE.md](../../../ARCHITECTURE.md) (or `scripts/verify.sh` / stack contracts) still says **not configured**, **stop**. Tell the user to `/use-tech-spec-pack <pack-id>` (see [README.md](../../../README.md)). Do not invent a stack. Drafting the plan (path / respec) may proceed before a pack is plugged; `do` may not.

## Paths

| Role | Path |
| --- | --- |
| Product SPEC (input) | `specs/features/<feature>/SPEC.md` |
| Living implementation | `specs/features/<feature>/IMPLEMENTATION.md` |
| Plan queue | `specs/plans/NNN-slug/{tasks_tracking.json, progress.md}` |
| Feature change log | `specs/features/<feature>/change-log.json` |
| Templates | `specs/plans/_template/{IMPLEMENTATION.md,tasks_tracking.json,progress.md}` |
| Living feature knowledge | `specs/features/<feature>/` |
| Proofs | `artifacts/proofs/<feature-id>/<task-id>/` |
| Contracts | `specs/contracts/*`, `ARCHITECTURE.md` |

## Session start

Apply **session-startup loading rules** (conditional).

- **On path / respec:** read approved SPEC; load affected feature packs; explore via `IMPLEMENTATION.md` then Grep.
- **On `do` / each loop item:** read SPEC + IMPLEMENTATION + plan `tasks_tracking.json`; load a feature pack only if not already loaded this session.

## Work proofs marker (`work_proofs` / `[need-work-proofs]`)

If the feature SPEC has `work_proofs: true`, or the user marks `[need-work-proofs]` / asks for the same in chat:

1. List proof beats under IMPLEMENTATION **§8.4**.
2. Set `requires_screenshot: true` on the relevant integration/visual tasks in `tasks_tracking.json`.
3. On `do`, capture under `artifacts/proofs/<feature-id>/<task-id>/` via screenshot capture (per tech pack / ARCHITECTURE), **Read** PNGs, fix if visuals fail. Use the **test-proof** skill. Do not mark those tasks `verified` until proofs pass.

## Test ownership

| Layer | Who plans it | Who writes it on `do` |
| --- | --- | --- |
| Integration journeys | **`/qc-gen-full-test-flows`** (SPEC-only QC sub-agent) | Implementer (from §8.3; do not invent a parallel thin-IT list) |
| Unit | Implementer (§8.1) | Implementer |
| Widget | Implementer (§8.2) | Implementer |
| Regression (§7 suites) | Listed in IMPLEMENTATION | Run on `do` per [test-tiers](../../../specs/contracts/test-tiers.md) |

Use stack testing skills under the active tech pack `skills/` (see pack SKILL.md / ARCHITECTURE) when writing tests.

## Mode: `<path-to-SPEC.md>` (plan)

1. Resolve SPEC path (usually `specs/features/<feature>/SPEC.md`). If `status` is not `approved`, stop and ask the human to approve (or finish `/create-spec`).
2. If a living `IMPLEMENTATION.md` already exists in that feature folder, **stop** and point the user at `/implementer`.
3. Load living knowledge for affected features; explore the app source tree (per ARCHITECTURE) via Grep (and any sibling feature IMPLEMENTATION maps). For remakes, find the **reference** surface named in the intent.
4. Ask **at most 1–2** questions only when the answer changes the task list significantly. Otherwise record assumptions under Approach / Scope mapped.
5. **Invoke `/qc-gen-full-test-flows`** on this SPEC (read that skill; spawn SPEC-only QC sub-agent). Embed the returned flows under IMPLEMENTATION **§8.3**.
6. Write living `specs/features/<feature>/IMPLEMENTATION.md` with `status: draft` and `spec: <path>`, following [specs/plans/_template/IMPLEMENTATION.md](../../../specs/plans/_template/IMPLEMENTATION.md):
   - **1. Approach** — repo how + build order
   - **2. Scope mapped / Non-Goals**
   - **3. Codebase map**
   - **4. Interface & data** (repo-concrete)
   - **5. Implied work** (each line → task)
   - **6. Reference match** (remake only; omit greenfield)
   - **7. Affected features** (regression suite paths)
   - **8. Test plan** — §8.1 unit, §8.2 widget (self), §8.3 QC flows, §8.4 journey/intercept/proofs + regression pointer to §7
   - **9. Exit criteria**
7. Pick the next free `NNN` under `specs/plans/` (skip `_template`). Create `specs/plans/NNN-slug/`.
8. Write `tasks_tracking.json` from the template. Set `feature_id` to the slug, `spec_path` and `implementation_path` to the living feature files. Build tasks from:
   - Interface / code work areas
   - Each **Implied work** line
   - Each **Reference match** row (when present)
   - Unit / widget items that need their own verification task
   - QC integration journey(s) — prefer **one** (or few) tier-2 task(s) covering primary + side variants; multiple `acceptance_ref` when ACs are asserted inside the journey
   Assign `depends_on`, `acceptance_ref`, `tier` (0–3 per [test-tiers](../../../specs/contracts/test-tiers.md)), `device`, `requires_screenshot`, `test_refs`, all `status: todo`. This is the first implementation queue: if the plan changes visible UI, set `requires_screenshot: true` on one proof-bearing task (also when `work_proofs` / `[need-work-proofs]`). Non-UI work stays `false`. Do not set it on every task.
9. Write empty `progress.md` from the template if missing.
10. **Stop.** Do not edit the app source tree. Tell the user to review living IMPLEMENTATION (Approach / Test plan / Exit criteria) and set `status: approved` before `do`.

While IMPLEMENTATION is `draft`, `respec` may rewrite it. After `approved`, never edit IMPLEMENTATION.md unless the user explicitly instructs (propose delta in `progress.md`).

## Mode: `do`

Follow harness-core + session-startup loading rules:

1. Locate active plan (`tasks_tracking.json` under `specs/plans/`). Prefer the plan that has `in_progress` tasks, else the latest with runnable `todo`s whose living SPEC + IMPLEMENTATION (from `spec_path` / `implementation_path`) are both `approved`. If IMPLEMENTATION (or SPEC) is not `approved`, stop and ask.
2. Load living feature knowledge for affected features **only if** not already loaded this session.
3. **Loop** (still WIP = 1 — never two tasks in parallel):
   1. Select next task (`in_progress`, else first `todo` whose `depends_on` are all `verified`). If none remain, exit the loop.
   2. Set that task to `in_progress`.
   3. Implement only files required for that task. Re-read SPEC Out-of-Scope / ACs and IMPLEMENTATION **Non-Goals**, **Exit criteria**, and **Test plan** so verification matches the plan.
   4. Write unit/widget as planned in §8.1–8.2. Implement integration from **§8.3 QC flows only** — do not invent a parallel thin one-action IT list. Assert **UI + model**; include **intercept** when listed.
   5. Run verification via the **test-proof** skill / `scripts/verify.sh` (and `--integration` when tier ≥ 2). Capture proofs when `requires_screenshot`. Re-run **§7 Affected features** suites when this task may affect them. For journey ITs: see [Integration journeys](../../../specs/contracts/test-tiers.md#integration-journeys).
   6. Meet [definition-of-done](../../../specs/contracts/definition-of-done.md) before setting `verified`. Do not weaken asserts to greenwash.
   7. Append a `feature-impl` entry to the feature `change-log.json` (`plan` = plan slug, `tier` from the task). Same-session edits of that unfinished entry use the last-entry mutability rule.
   8. Append `progress.md`. Summarize and name the next task.
   9. If the task ends `blocked`, **stop the loop** and report to the human.
4. When the loop ends with no runnable todos left, run **Merge into feature knowledge**, then report that the queue finished (list any remaining `blocked`). Confirm IMPLEMENTATION **Exit criteria** were covered by verified tasks. The folder stays as history; a same-session adjustment (below) may still append tasks.

If implementation reveals a SPEC or IMPLEMENTATION problem: write **Proposed spec delta** or **Proposed implementation delta** in `progress.md`, set task `blocked` if needed, and ask the human. Do not edit approved SPEC/IMPLEMENTATION unless instructed.

## Mode: `respec <slug>`

1. Resolve `specs/plans/*-<slug>/`. Re-read living SPEC/IMPLEMENTATION via tracker paths (and plan `tasks_tracking.json`). Re-read living knowledge for affected features.
2. Only while living IMPLEMENTATION is `draft`, or when the user explicitly asked to change an approved IMPLEMENTATION: refresh IMPLEMENTATION sections as needed. Re-run `/qc-gen-full-test-flows` when User Flows / ACs / edges changed materially.
3. Regenerate **only** tasks that are not `verified` in `tasks_tracking.json`. Preserve `verified` tasks and their proof/notes. Keep `in_progress` only if the user confirms. Remap tasks from Implied work + Reference match + Test plan the same way as path mode. Do not rewrite `ADJUSTMENTS.md` or verified adjustment tasks.
4. Do not implement code.

## Same-session adjustment

Only when **both** are true: this chat already finished that plan’s queue (no runnable `todo` / `in_progress`), and the user asks to adjust **that same plan** in this chat. Otherwise do not create `ADJUSTMENTS.md`. A later session is a new plan.

The loop is: the user adjusts, you implement, they check, they adjust again. Do not edit approved living SPEC or IMPLEMENTATION. Do not rewrite a `verified` task.

Implement in this turn. Do not wait for `/spec-implementer do`.

1. `ADJUSTMENTS.md`: one `###` heading per concern, not per request.
   - Same concern (same screen or thread): keep that heading. Append a bullet for the new ask, and extend the task-id range. If the new ask replaces an earlier bullet (weight, padding, copy), update that bullet so the entry matches the current result.
   - A different concern: append a new heading. Do not rewrite an earlier concern.
2. Append the next task ids to `tasks_tracking.json`. `notes` name the adjustment entry. Leave every `verified` task frozen. Set `requires_screenshot` here — it is not a free choice:
   - Small UI tweak (copy, alignment, spacing, color, a single class): `false`. `bash scripts/verify.sh` and existing `test_refs` are enough. Do not capture proof PNGs.
   - Big change (new screen, layout restructure, new flow, several surfaces): `true`.
   - User explicitly asks for a screenshot, proof, or visual check: `true`, even if the tweak is small.
3. Progress: if `progress.md` does not already contain `adjustments at ADJUSTMENTS.md`, append exactly one section and nothing else:

```
### YYYY-MM-DD — adjustments at ADJUSTMENTS.md
```

Later adjustments in that plan do not add another progress entry. Detail stays in `ADJUSTMENTS.md`.

4. Implement the new task now (WIP = 1). Before `verified`, re-run the **whole plan** gate: `bash scripts/verify.sh`, plus existing `test_refs` and §7 affected suites (original tasks and earlier adjustments). A later adjustment does this again. Do not mark `verified` if an earlier plan test fails.

## Merge into feature knowledge

When a plan queue has no remaining runnable todos (all `verified`, or finished with only non-runnable `blocked` after human stop):

1. Identify target `specs/features/<feature>/` folder(s) from Affected features / code touched.
2. **Update** living `SPEC.md` ACs / scope / notes if product behavior changed (agent merge — do this; do not only propose unless conflict with human-owned contracts). When product behavior/ACs/flows change, **bump** living SPEC frontmatter `version:` (semver: PATCH clarify; MINOR additive/changed behavior; MAJOR breaking reshape). Skip bump for formatting-only. Record the bump in `change-log.json` `spec_impact`. See `/create-spec` living SPEC version rules.
3. **Update** living `IMPLEMENTATION.md` when entry/widget/test paths moved or new primary surfaces appeared; append navigation/lookalike lessons under `experience.md` `## Source discovery` when useful. Record path/map changes in `impl_impact` when the SPEC is unchanged.
4. **Append** to feature `experience.md` (or `common-experience.md` if cross-cutting) only if a lesson would help a future agent.
5. Leave `specs/plans/NNN-slug/` in place as history (do not delete). Do not write `applied-fixes-and-improvements.md`.

## Anti-patterns

- Do not call CreatePlan or write under `~/.cursor/plans/` for new product plans
- Do not write a parallel `.cursor/plans/{slug}.plan.md`
- Do not invent scope beyond SPEC + IMPLEMENTATION implied work
- Do not skip `/qc-gen-full-test-flows` when writing §8.3
- Do not feed the QC sub-agent IMPLEMENTATION or the app source tree
- Do not ship Test plan with only a single thin happy-path check
- Do not cover a multi-step journey with **only** many thin isolated IT cases
- Do not mark handoff green without **intercept** detail when that exit is in scope
- Do not skip the original UI queue’s one proof task. Do not set `requires_screenshot` on a small adjustment unless the change is big or the user asked for a screenshot / proof / visual check. `work_proofs` / `[need-work-proofs]` still forces proof on the original queue.
- Do not mark `verified` without the Definition of Done
- Do not parallelize tasks under `do` (still one task at a time)
- Do not use `specs/_old/` as input for new work
