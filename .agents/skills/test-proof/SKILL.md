---
name: test-proof
description: >
  Verification and screenshot proof gate for this repo. Run after a
  /spec-implementer or /update-implementer task (or when enhance-and-fixbug
  token has trailing p). Runs scripts/verify.sh, optional integration,
  screenshot proofs into artifacts/proofs/, and Read-inspects PNGs. Explicit
  or called from AGENTS.md / implementer do / enhance-and-fixbug proof steps.
---

# Test proof

Verification and screenshot proof gate for this repo. Run after a `/spec-implementer` or `/update-implementer` task (or when `/enhance-and-fixbug` token has trailing `p`).


## Stack gate (before implement / verify)

If [ARCHITECTURE.md](../../../ARCHITECTURE.md) (or `scripts/verify.sh` / stack contracts) still says **not configured**, **stop**. Tell the user to `/use-tech-spec-pack <pack-id>` (see [README.md](../../../README.md)). Do not invent a stack.

## Usage

```
# Default gate (analyze + unit/widget tests + check_specs)
bash scripts/verify.sh

# Quick gate (analyze + check_specs) — draft/respec or when running targeted test_refs separately
bash scripts/verify.sh --fast

# + integration on a device
bash scripts/verify.sh --integration <path> -d <device-id>   # flags per tech pack scripts

# Screenshot proof (app must already be running on that device)
screenshot capture (per tech pack / ARCHITECTURE) -d <device-id> -o artifacts/proofs/<group>/<task>/01-<short-name>.png
```

Tiers, device suffixes, and when proof is required: [specs/contracts/test-tiers.md](../../../specs/contracts/test-tiers.md).
Done criteria: [specs/contracts/definition-of-done.md](../../../specs/contracts/definition-of-done.md).

## Steps

1. Ensure env: `bash scripts/init.sh` if deps/devices are uncertain (session-startup rule).
2. Run `bash scripts/verify.sh`. On failure, fix and re-run from this step.
3. If the task/item is tier ≥ 2: resolve device per test-tiers, then
   `bash scripts/verify.sh --integration <file> -d <device-id>`.
4. If `requires_screenshot` / trailing `p`:
   - Create `artifacts/proofs/<group-or-feature-id>/<task-id>/` if missing.
   - Land the UI on the same device; app running.
   - Capture numbered PNGs with `screenshot capture (per tech pack / ARCHITECTURE)` (not Mobile MCP as camera).
   - **Read** each PNG; fix code and re-capture if visuals fail.
5. Record proof paths in `tasks_tracking.json` `proof` (plan tasks) or show them before removing an enhance todo with `p`. Also copy proof paths onto the feature `change-log.json` entry when appending/updating that task’s log.
6. Never claim verified/done while verify fails or unread/failed proofs remain.

## Paths

- Logs: `artifacts/proofs/latest-verify.log`
- Shots: `artifacts/proofs/{feature-or-fix-group}/{task}/NN-….png`
