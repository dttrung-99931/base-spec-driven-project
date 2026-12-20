# Definition of Done

A task in `tasks_tracking.json` may be set to `"status": "verified"` only when **all** of the following hold:

1. **Verify gate:** `bash scripts/verify.sh` exits 0 (`fvm flutter analyze`, `fvm flutter test`, `dart run tool/check_specs.dart`). For tier ≥ 2, also run the named integration file(s) via `bash scripts/verify.sh --integration <file> -d <device>`.
2. **AC coverage:** Each `acceptance_ref` on the task has at least one test (unit / widget / integration per [test-tiers.md](test-tiers.md)) that would fail without the change. Do not weaken assertions to match broken UI.
3. **Regression:** Suites named under the feature SPEC's **Affected features** (and any `test_refs` on the task) re-run green. Fix failures in the same pass. Run only those suites: never a whole app's e2e/Playwright suite or suites of unrelated features. If an unrelated suite fails, add a `todo.md` bullet and leave its tests, proofs and todo untouched.
4. **UI / l10n (when the task touches UI):** en + vi strings added; overflow checked with long text; shared widgets reused; loading / empty / error / data states present where the screen is data-driven ([ui-contract.md](ui-contract.md)). Set `vi_checked` on the task when done.
5. **Proof (when `requires_screenshot` is true):** Capture with `flutter screenshot -d <device-id> -o artifacts/proofs/{feature-id}/{task-id}/NN-….png`, then **Read** each PNG and confirm the expected UI. Fix and re-capture if visuals fail. Record paths in the task's `proof` array.
6. **Bookkeeping:** Update `tasks_tracking.json` (`status`, `proof`, `notes`), append a session line to `progress.md`, and append the feature `change-log.json` entry (`feature-impl`, `update`, or `bugfix`). Touch README/docs only if structure or public workflow changed.

Until these pass, the task stays `in_progress` or returns to `todo` / `blocked`. Agents must not claim "done" or `"verified"` early.
