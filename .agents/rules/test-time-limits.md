---
description: Hard time limits for test, build and proof runs, and what to do when one is hit.
alwaysApply: true
---

# Test time limits

A test or build run must never wait forever. Use these limits and enforce them with a real timeout, not by waiting.

| Run type | Limit | How it's enforced |
| --- | --- | --- |
| Single unit or widget test (reproduce / fail-first) | 2 min total | the stack's per-test timeout flag (see the tech pack `SKILL.md`), foreground, Bash timeout 2 min |
| Coupled regression (a feature's test folder) | 5 min | Foreground, Bash timeout 5 min |
| `scripts/verify.sh` (full) | 10 min | Foreground with the 10 min maximum; no background run |
| Integration test on an online emulator | 10 min after the build | Wrap in `timeout 600` |
| Mobile MCP or screenshot proof | 5 min | One bounded attempt, no retry loop |

## When a limit is hit

- **Stop and report.** Do not extend the limit, rerun the same command unchanged, or poll a background task. Report what ran, the last output, and the suspected cause (unbounded `pumpAndSettle`, endless animation, a stream that never completes, a hung build).
- **Isolate first.** For a `pumpAndSettle` hang, switch to `pump(Duration)` before retrying.
- **One retry at most** after a timeout, and only after changing something. A test that finishes and fails is not a timeout: keep fixing it (`/autowork` allows 3 attempts).
- **Background runs need a hard `timeout`.** Anything that may exceed the 10 min Bash cap must be wrapped in `timeout`. Do not wait on it in a loop.
