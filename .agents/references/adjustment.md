# Adjustment

Part of `/implement`. Paths are from the repo root.

When the user asks to adjust a finished plan. The queue has no runnable `todo` or `in_progress`. This can be a later chat. A different plan, or a tiny checklist, is a new `/plan-change` or `/quick-fix`.

The loop is: the user writes asks in `todo-adjustments.md` and prompts, you implement, they check, they write the next ask and prompt again. An ask is an explicit product request. Do not stop because the ask conflicts with the current approved AC. Do not rewrite a closed task.

1. Read `specs/plans/NNN-slug/todo-adjustments.md`. If it is only the note, stop and ask the user to write the adjustments there. Do not invent them from the chat. Do not create `ADJUSTMENTS.md`.
2. If the asks change product behavior, write a new spec delta for this batch: `SPEC-DELTA.md` when the plan has none, else the next `SPEC-DELTA-2.md`, `-3`, … from the template, with `base_version` set to the SPEC's current `version`. The ask is the approval, so do not wait for one. Do **not** edit the feature SPEC. Record how it is built in the IMPLEMENTATION at `implementation_path` (for a feature plan that file is the feature's own). Show the user the delta, then run `python3 scripts/check_specs.py --start NNN-slug`, which writes `SPEC-NEXT.md`. No delta for asks that change no AC and no other SPEC section.
3. Implement in this turn. Do not wait for `/implement`. One concern in the inbox is one task. If the inbox lists several concerns, implement them one at a time.
4. `ADJUSTMENTS.md`: one `###` heading per concern, not per request.
   - Same concern (same screen or thread): keep that heading. Append a bullet for the new ask, and extend the task-id range. If the new ask replaces an earlier bullet (weight, padding, copy), update that bullet so the entry matches the current result.
   - A different concern: append a new heading. Do not rewrite an earlier concern.
5. Append the next task ids to `tasks_tracking.json`, with `acceptance_ref` naming every AC the ask adds or changes. `notes` name the adjustment entry. Leave every closed task frozen. Set `requires_screenshot` here — it is not a free choice:
   - Small UI tweak (copy, alignment, spacing, color, a single class): `false`. `bash scripts/verify.sh` and existing `test_refs` are enough. Do not capture proof PNGs.
   - Big change (new screen, layout restructure, new flow, several surfaces): `true`.
   - User explicitly asks for a screenshot, proof, or visual check: `true`, even if the tweak is small.
6. Progress: if `progress.md` does not already contain `adjustments at ADJUSTMENTS.md`, append exactly one section and nothing else:

```
### YYYY-MM-DD — adjustments at ADJUSTMENTS.md
```

Later adjustments in that plan do not add another progress entry. Detail stays in `ADJUSTMENTS.md`.

7. Implement the new task now (one `in_progress` at a time). Fail-first applies as in the main loop. Before `implemented`, re-run the **whole plan** gate, not only the new task’s tests: `bash scripts/verify.sh`, plus the plan’s existing `test_refs` and §7 affected suites (original tasks and earlier adjustments). Run only those suites: never a whole app's e2e/Playwright suite or suites of unrelated features. If an unrelated suite fails, add a `todo.md` bullet and leave its tests, proofs and todo untouched. A later adjustment does this again. Do not mark `implemented` if an earlier plan test fails. Then, when the task cites ACs, run `/verify-implementation NNN-slug --only <those ACs>`; its verdicts set `verified`. A tweak that cites no AC goes to `verified` on the gate alone. In a plan with `verify_implementation: false`, skip the skill and leave the task `implemented`. If a task ends `blocked`, do not merge, leave `todo-adjustments.md` as written, and stop.
8. After every ask from that inbox is closed (`verified`, or `implemented` when `verify_implementation: false`), run `python3 scripts/check_specs.py --merge NNN-slug` and **Merge into feature knowledge**. Then rewrite `todo-adjustments.md` back to the template note. Leave `ADJUSTMENTS.md` in place. Then run **Cross-feature close-out** again when a living feature is affected.
