# Definition of Done

A task in `tasks_tracking.json` may be set to `"status": "implemented"` only when **all** of the following hold:

1. **Verify gate:** `bash scripts/verify.sh` exits 0 (lint, typecheck, unit tests including FE Vitest unit/component, `buf lint`, `scripts/check_specs.py`). Use `bash scripts/verify.sh --fast` only when the task is docs/contracts-only and unit suites are unaffected — still run the full gate before claiming verified for code changes.
2. **AC coverage:** Each `acceptance_ref` on the task has at least one test (unit / component / integration / e2e per [test-tiers.md](test-tiers.md)) that would fail without the change. Write it first and record the failing line in the task's `red` (`n/a: <reason>` when it cannot fail first). Do not weaken assertions to match broken behavior.
3. **Regression:** Suites named under the feature SPEC’s **Affected features** (and any `test_refs` on the task) re-run green. Fix failures in the same pass. Run only those suites: never a whole app's e2e/Playwright suite or suites of unrelated features. If an unrelated suite fails, add a `todo.md` bullet and leave its tests, proofs and todo untouched.
4. **Integration (tier ≥ 1):**
   - BE persistence/broker: `pnpm --filter @repo/<service> test:int` green (Docker / Testcontainers).
   - FE feature flows: `pnpm --filter @repo/web test:int` green (mocked HTTP / fake services).
5. **E2E (tier 2):** BE `pnpm --filter @repo/<service> test:e2e` and/or FE `pnpm --filter @repo/web test:e2e` as the task requires.
6. **Contracts (when `packages/contracts` changed):** `pnpm contracts:lint` green; prefer `pnpm contracts:breaking` against main. Proto changes must be backward compatible (add fields; never renumber or remove).
7. **Web build (when `apps/web` or FE packages changed):** `pnpm --filter @repo/web build` green. UI tasks also satisfy [ui-contract.md](ui-contract.md).
8. **Proof (when `requires_screenshot` is true):** Capture browser screenshots under `artifacts/proofs/{feature-id}/{task-id}/NN-….png`, then **Read** each PNG and confirm the expected UI. Record paths in the task’s `proof` array. Proof is separate from Playwright e2e.
9. **Bookkeeping:** Update `tasks_tracking.json` (`status`, `test_refs`, `red`, `proof`, `notes`), append a session line to `progress.md`. Touch README/docs only if structure or public workflow changed.

Until these pass, the task stays `in_progress` or returns to `todo` / `blocked`.

## From `implemented` to `verified`

The agent that built the task never sets `"verified"` on its own judgment. `/verify-implementation` has a separate evaluator grade every AC; the task becomes `verified` only when each AC it cites has a `pass`. `scripts/check_specs.py` enforces this. A task with no `acceptance_ref` becomes `verified` on the build gate alone. In a plan with `verify_implementation: false` (set by the user only), tasks stay `implemented` and the report says **not independently verified**.
