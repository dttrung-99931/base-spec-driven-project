---
name: autowork
description: >
  Autonomous run: the user is away and cannot answer. The agent works through
  the task list alone, chooses the recommended option for every issue, logs it,
  and keeps going without asking. It proves every task (scripts/verify.sh + screenshots via /test-proof),
  keeps the Mac awake with `caffeinate -disum` while it works, then stops
  caffeinate and sleeps the Mac with `pmset sleepnow` when truly finished.
  Explicit invocation only (it sleeps the machine): `/autowork`,
  `/autowork <task text | @task-file>`, `/autowork /implement`.
disable-model-invocation: true
---

# Autowork

The user will not be watching. Work the whole list alone, leave proof for every task, and put the Mac to sleep only when there is nothing left to do. Proof matters more than usual here: the user reviews afterward, so "done" has to be checkable without you.

The default is to keep going. One blocked task never ends the run. The run ends only in the **Stop conditions** listed in section 3.

```
/autowork                          # tasks already clear in this chat (e.g. a list read from Notion)
/autowork <task text>              # inline tasks
/autowork @path/to/tasks.md        # tasks from a file
/autowork /implement     # run another skill as the work driver
```

## 1. Resolve the task list

| Invocation                  | Task source                                                                         |
| --------------------------- | ----------------------------------------------------------------------------------- |
| no argument                 | The tasks already settled in this chat. If none are clear, take the most reasonable reading and log it. |
| text or `@file`             | That content. Split into one-line tasks.                                            |
| `/<skill> [args]`           | Let that skill drive (its own queue, e.g. `tasks_tracking.json`). Its rules still apply: WIP = 1, approved documents, no merge while a task is `blocked`, etc. Autowork's section 3 overrides the driver's "stop the loop on a blocked task" rule. |

**Notion link:** if the argument is a Notion link, fetch it once with the Notion MCP (`mcp__notion__notion-fetch`) at the start and turn its checklist into the numbered list. Do not re-fetch during the run unless a task says to.

Echo the numbered task list in one block, then start (after the question batch, if there was one). Do not wait for a "go".

**Ask everything once, before you start.** Read the list once, then ask all open questions in a single batch (one message or one AskUserQuestion call) before caffeinate starts, and wait for the answers. If there are no questions, skip the batch and start. Once caffeinate is running, nobody answers: for any other ambiguity, pick the recommended option, record it under "decisions" in the final report, and continue. Skip only the affected task, and only for a scope, cost, or tool-install decision, or when the task would contradict an AC / invariant.

## 2. Keep the Mac awake

Start caffeinate in the background and keep its PID so you can stop exactly this process later:

```bash
nohup caffeinate -disum -t 43200 >/dev/null 2>&1 &
echo $! > "${TMPDIR:-/tmp}/autowork-caffeinate.pid"
```

`-t 43200` (12 h) is a safety cap so a crashed session cannot hold the Mac awake forever. Check the PID file first; if a previous run left one, `kill` that PID before starting a new one.

**Git checkpoint.** Follow `.agents/references/git-checkpoint.md`: a branch for this run and one commit per finished task, so the user can roll back one task. Invoking `/autowork` is the permission to commit on that branch, never to push. If the tree has uncommitted changes, include them in the question batch.

**Baseline check.** Before the first task, run `bash scripts/verify.sh` once (with full shell permissions, see the environment rule below). Record the result. A failure that was already there is not caused by a task, so note it and do not chase it as a block.

## 3. Work, one task at a time (WIP = 1)

For each task: do it following the repo's normal rules (`AGENTS.md`, `harness-core`, minimal diff), then **prove it** with `/test-proof`:

- `bash scripts/verify.sh` green for every task.
- UI-touching task: also screenshot proof under `artifacts/proofs/<group>/<task>/` (flutter-screenshot skill), and Read each PNG to confirm it shows what the task claims.
- Tier ≥ 2 work: the integration run per `specs/contracts/test-tiers.md`. If no device is online, do not launch an emulator. Use the **mobile layout backup** below when the need is only to see or check the mobile layout. Otherwise mark only that task `blocked: no device`, and run the device-free tasks first. Come back to device tasks at the end.

**Mobile layout backup (no emulator online).** An emulator or device is always preferred. When none is online and the task only needs the mobile layout checked (overflow, responsive branch, a flow at phone width, a mobile screenshot), use the tech pack's no-device layout backup if it has one (`flutter-getx`: `flutter-mobile-test-on-macos`). Label the proof "mobile layout on macOS (backup, no emulator)". A task that depends on touch gestures, safe areas, keyboard insets or Android behavior stays `blocked: no device`.

A plan task also needs `/verify-implementation` (unless the plan has `verify_implementation: false`), which the driver runs when its queue is built. For ad-hoc tasks, spawn one fresh sub-agent at the end with the task list and the diff, and have it try to disprove each "done"; list its findings in the report.

A task is done only with proof on disk. Record proof paths where the driver skill says (`tasks_tracking.json`, `change-log.json`), or in the final report for ad-hoc tasks. Never mark something done to keep moving.

**Notion write-back** (only for tasks that came from a Notion link). Right after each task ends, update its item on that page through the Notion MCP (`mcp__notion__notion-update-page` for the checkbox, `mcp__notion__notion-create-comment` for notes; load them with ToolSearch first):

- **Done (with proof):** tick the task's checkbox. If there are notes (decisions made, proof paths, follow-ups), add them as a comment on that task.
- **Blocked or not started:** leave the checkbox unticked and add the reason as a comment on that task: the block reason, the attempts made, and what is needed.

A failed Notion update does not stop the run. Record it in the final report and continue.

### Failures: classify first, then act

| Failure type | Examples | What to do |
| --- | --- | --- |
| **Environment** | Dart/Flutter VM abort (`cpuinfo_macos`, Abort trap), stale deps, missing pod/gradle cache, sandbox denial | Run `bash scripts/init.sh` if deps look stale. Rerun with full shell permissions. This is not a task block. |
| **Device** | No device online, emulator not booted | Use the mobile layout backup for layout-only checks. Defer the other device-only tasks (see above). Do not launch an emulator. |
| **Code** | Test fails, analyzer error, screenshot shows wrong UI | Fix and rerun. Make up to **3 attempts**, each with a one-line note of what changed. If still red, mark the task `blocked` with the last error and the 3 attempts. |
| **Contract** | The task would contradict an AC or invariant in a big way with no reasonable fix, or the plan is not approved | Skip the task and name the conflict. Small mismatches that leave every AC's meaning intact follow the triage in `/implement` (decide, note in `progress.md`, list in the final report). |

Before you call something a block, ask: would a fresh rerun with full permissions, or a different fix, pass? If yes, you have not finished trying.

### Blocks: effect on the run

- **Small effect** (the default): mark the task `blocked` with reason and what is needed. Skip only tasks that depend on it. Continue with everything else.
- **Stop conditions** (the only reasons to end the run early):
  1. Shared setup is broken after one environment fix attempt: `verify.sh` cannot run at all, or the baseline check was green and is now red for every task.
  2. Every remaining runnable task depends on a blocked task.
  3. Every remaining runnable task needs a device, and no device is online.
  4. The driver's plan (SPEC or IMPLEMENTATION) is not `approved`, so the queue cannot start.
  5. The user has sent a message (they are back).
  6. The task list cannot be read at all (Notion fetch fails, file missing). End before starting caffeinate and report.

Any other block is small. A blocked task is not a reason to stop, and neither is a long failure investigation.

### Keep going until done

Do not end your turn while a runnable task remains. A text-only message ends the unattended run, so keep working through tool calls until the Finish conditions hold. Do not write a progress note in place of doing the next task.

## 4. Finish

"Finished" means every task is either done with proof, or blocked with a stated reason, and nothing else is workable. A stop condition also ends the run: list the tasks you did not start as "not started (stopped: <condition>)".

1. Stop servers / terminals you started (the `/test-proof` cleanup rule).
2. Stop caffeinate: `kill "$(cat "${TMPDIR:-/tmp}/autowork-caffeinate.pid")"` and remove the PID file. Do this on **every** exit path, including all-blocked.
3. Write the report as normal text (not a tool call), because the user reads it on return:
   - done tasks, each with its proof path
   - blocked tasks, each with the reason, the number of attempts, and what is needed
   - tasks not started, with the stop condition that ended the run
   - the branch, the starting commit, and the commit per task (or why there are no checkpoints)
   - `/verify-implementation` verdicts per AC, and the AC delta if any AC changed
   - decisions you made for the user (minor ambiguities), and the baseline `verify.sh` result
4. Last action: `pmset sleepnow`.

Skip the sleep only if the user has sent a message mid-run (they are back); then just stop caffeinate and report.
