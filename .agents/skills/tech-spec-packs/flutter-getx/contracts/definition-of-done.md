# Definition of Done

A task in `tasks_tracking.json` may be set to `"status": "implemented"` only when **all** of the following hold:

1. **Verify gate:** `bash scripts/verify.sh` exits 0 (`fvm flutter analyze`, `fvm flutter test`, `python3 scripts/check_specs.py`). For tier ≥ 2, also run the named integration file(s) via `bash scripts/verify.sh --integration <file> -d <device>`.
2. **AC coverage:** Each `acceptance_ref` on the task has at least one test (unit / widget / integration per [test-tiers.md](test-tiers.md)) that would fail without the change. Write it first and record the failing line in the task's `red` (`n/a: <reason>` when it cannot fail first). Do not weaken assertions to match broken UI.
3. **Regression:** Suites named under the feature SPEC's **Affected features** (and any `test_refs` on the task) re-run green. Fix failures in the same pass. Run only those suites: never a whole app's e2e/Playwright suite or suites of unrelated features. If an unrelated suite fails, add a `todo.md` bullet and leave its tests, proofs and todo untouched.
4. **UI / l10n (when the task touches UI):** en + vi strings added; overflow checked with long text; shared widgets reused; loading / empty / error / data states present where the screen is data-driven ([ui-contract.md](ui-contract.md)). Set `vi_checked` on the task when done.
5. **Proof (when `requires_screenshot` is true):** Capture with `flutter screenshot -d <device-id> -o artifacts/proofs/{feature-id}/{task-id}/NN-….png`, then **Read** each PNG and confirm the expected UI. Fix and re-capture if visuals fail. Record paths in the task's `proof` array.
6. **Bookkeeping:** Update `tasks_tracking.json` (`status`, `test_refs`, `red`, `proof`, `notes`), append a session line to `progress.md`, and append the feature `change-log.json` entry (`feature-impl`, `update`, or `bugfix`). Touch README/docs only if structure or public workflow changed.

Until these pass, the task stays `in_progress` or returns to `todo` / `blocked`.

## From `implemented` to `verified`

The agent that built the task never sets `"verified"` on its own judgment. `/verify-implementation` has a separate evaluator grade every AC; the task becomes `verified` only when each AC it cites has a `pass`. `scripts/check_specs.py` enforces this. A task with no `acceptance_ref` becomes `verified` on the build gate alone. In a plan with `verify_implementation: false` (set by the user only), tasks stay `implemented` and the report says **not independently verified**.
