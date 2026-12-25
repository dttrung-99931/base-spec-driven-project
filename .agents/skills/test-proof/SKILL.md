---
name: test-proof
description: >
  Verification and screenshot proof gate for this repo. Run after a
  /spec-implementer or /implementer task (or when enhance-and-fixbug
  token has trailing p). Runs scripts/verify.sh, optional integration,
  screenshot proofs into artifacts/proofs/, and Read-inspects PNGs. Explicit
  or called from AGENTS.md / implementer do / enhance-and-fixbug proof steps.
---

# Test proof

Verification and screenshot proof gate for this repo. Run after a `/spec-implementer` or `/implementer` task (or when `/enhance-and-fixbug` token has trailing `p`).

## Stack gate (before implement / verify)

If [ARCHITECTURE.md](../../../ARCHITECTURE.md) (or `scripts/verify.sh` / stack contracts) still says **not configured**, **stop**. Tell the user to `/use-tech-spec-pack <pack-id>` (see [README.md](../../../README.md)). Do not invent a stack.

## Usage

```
# Default gate (stack lint/typecheck + unit/component tests + contract checks; see scripts/verify.sh)
bash scripts/verify.sh

# Quick gate (lint + typecheck only) — draft/respec or when running targeted test_refs separately
bash scripts/verify.sh --fast

# Higher tiers: run the test command the active tech pack names for that tier
# (see specs/contracts/test-tiers.md), e.g. BE/FE integration or e2e.

# Screenshot proof: capture command per the active tech pack / ARCHITECTURE
# output: artifacts/proofs/<group>/<task>/01-<short-name>.png
```

Tiers, run targets, and when proof is required: [specs/contracts/test-tiers.md](../../../specs/contracts/test-tiers.md).
Done criteria: [specs/contracts/definition-of-done.md](../../../specs/contracts/definition-of-done.md).

## Steps

1. Ensure env: `bash scripts/init.sh` if deps/run targets are uncertain (session-startup rule).
2. Run `bash scripts/verify.sh`. On failure, fix and re-run from this step.
3. If the task/item tier is above the verify gate's reach: set up the run target per the pack contract and run the pack's test command for that tier. If the target is unavailable, stop and tell the user.
4. If `requires_screenshot` / trailing `p`:
   - Create `artifacts/proofs/<group-or-feature-id>/<task-id>/` if missing.
   - Put the UI on screen the way the pack says; app running. You may start dev servers in background terminals for self-check when nothing usable is up.
   - Capture numbered PNGs with the pack's capture command (not an MCP session as the camera).
   - **Read** each PNG; fix code and re-capture if visuals fail.
   - **Cleanup:** when the task finishes (or proof is done), stop any servers/terminals **you** started. Do not leave agent-owned servers running.
5. Record proof paths in `tasks_tracking.json` `proof` (plan tasks) or show them before removing an enhance todo with `p`. Also copy proof paths onto the feature `change-log.json` entry when appending/updating that task’s log.
6. This gate lets a plan task become `implemented`. `verified` comes from [`/verify-implementation`](../verify-implementation/SKILL.md).
7. Never claim verified/done while verify fails or unread/failed proofs remain.

## Paths

- Logs: `artifacts/proofs/latest-verify.log`
- Shots: `artifacts/proofs/{feature-or-fix-group}/{task}/NN-….png`
