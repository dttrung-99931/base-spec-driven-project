---
name: verify-implementation
description: >
  Independent acceptance check of a built plan: does the code do what SPEC.md
  says? It grades the code, not the IMPLEMENTATION.md document. A fresh
  sub-agent that did not write the code grades every AC against the running app
  and real test runs, and records verdicts in verification.json. Skipped when
  the plan sets verify_implementation: false. Only these verdicts turn a task
  from implemented to verified. Called by /implement when
  the queue is built and after an adjustment; may be invoked standalone
  with a plan slug.
---

# Verify implementation

The agent that wrote the code is a poor judge of it. This skill hands the judgment to an evaluator that has never seen the build conversation.

```
/verify-implementation NNN-slug                     # grade every AC of the plan
/verify-implementation NNN-slug --only AC-2,AC-5    # after an adjustment: grade these, carry the other unchanged passes
```

## Turning it off

`verify_implementation` in the frontmatter of the plan's IMPLEMENTATION.md (the file at `implementation_path`) decides whether this skill runs. Default `true`; a missing field counts as `true`.

- Only the user sets it to `false`. The agent always writes `true` when it creates the file. It may suggest turning it off, for a small change or a prototype, but never changes the value.
- When it is `false`, tasks end at `implemented` and never become `verified`. The plan still counts as finished, and the report must say **not independently verified**. Test-first, `scripts/verify.sh`, and required screenshots still apply.
- To check the plan later, the user sets it to `true` and runs `/verify-implementation NNN-slug`. Nothing is rebuilt first.

Skip this skill also when no task of the plan cites an AC: there is nothing to grade.

## Roles

| Role | Does | Must not |
| --- | --- | --- |
| Main agent | Starts the round, spawns the evaluator, fixes code, sets task status | Write or edit a verdict |
| Evaluator (sub-agent) | Runs tests and the app, fills `verification.json` | Edit app source, tests, SPEC, or tasks |

If this environment has no sub-agent tool, stop, leave the tasks `implemented`, and ask the user to run `/verify-implementation NNN-slug` in a new chat. Do not grade your own work in the same chat.

## Steps

1. **Start the round.** `python3 scripts/check_specs.py --start-verification NNN-slug` (add `--only …` after an adjustment). It lists the ACs from the SPEC the plan is built against (`SPEC-NEXT.md` while a delta is open), writes the skeleton, and records a fingerprint of the app source. Do not write the skeleton by hand.
2. **Spawn the evaluator** with the prompt below. Pass paths only. Do not pass a summary of what you built, `progress.md`, task `notes`, or your opinion of what works.
3. **Check the result.** `python3 scripts/check_specs.py --plan NNN-slug`. "app source changed" means someone edited code during grading: discard that round and start again.
4. **Act on each verdict.**
   - `pass`: set a task to `verified` when all of its ACs pass and it meets the [definition of done](../../../specs/contracts/definition-of-done.md). A task with no `acceptance_ref` needs only the definition of done.
   - `fail`: set every task that cites the AC to `implemented`, then the one that owns the defect to `in_progress` (this applies to earlier `verified` tasks too; change only their status). Turn the finding into a failing test, fix the code, set the task to `implemented`. Then go to step 1 for the next round. In a mirror plan, only tests may change.
   - `unverifiable`: set the citing tasks to `blocked` and say what is missing (a device, a service, a clearer AC).
5. **Stop after 3 rounds.** The script refuses a fourth. Mark the tasks that still fail `blocked` and report the findings. Use `--new-cycle` only when the user asks for another try.
6. **Close.** Run `python3 scripts/check_specs.py --plan NNN-slug` again. Every verified task must hold. `/implement` then merges the spec delta.

If you think a verdict is wrong, do not overrule it. Add the missing evidence (for example a test) and run another round, or report the disagreement to the user.

## Evaluator prompt

Fill in the paths and send this as is:

```text
You are the acceptance evaluator for a feature that another agent built. Decide, for each
acceptance criterion (AC), whether the running software does what the SPEC says. Assume there
are defects and try to find them. A wrong "pass" costs far more than a wrong "fail".

Read:
- SPEC: <spec_path from verification.json>
- How to run tests and the app: ARCHITECTURE.md, specs/contracts/test-tiers.md,
  .agents/rules/test-time-limits.md
- Test files named by the builder: the test_refs in specs/plans/<NNN-slug>/tasks_tracking.json
- Your answer sheet: specs/plans/<NNN-slug>/verification.json
Do not read progress.md, IMPLEMENTATION.md, or the notes fields. They are the builder's claims.

For every result whose verdict is "pending":
1. Read the AC and write down for yourself what a user must be able to observe.
2. Find the test that covers it. Read its assertions. A test that asserts nothing, asserts a
   mock, or would still pass with the behavior removed does not count.
3. Run the test yourself. Record the exact command and exit code in "tests".
   Do not open the app source yet: judge what the software does before you see how.
4. Exercise the behavior beyond the test: at least one input or state the test does not use
   (empty, long text, repeated action, reload, wrong order). For UI, run the app the way the
   tech pack says, capture a screenshot under artifacts/proofs/<feature_id>/verify/, and look
   at it. If the app cannot run here, say so in "observed".
5. Now you may read the app source, for three purposes only: to check that the test reaches
   the real code and does not mock away the behavior; to find a suspicious branch, which you
   then try in the running app; and to locate the cause of a failure.
6. Set the verdict from what you ran and observed. "The code looks right" is never evidence
   for a pass.
   - "pass": the test is real and green, and what you observed matches the AC in full.
   - "fail": any part of the AC is missing, wrong, or covered by no real test.
   - "unverifiable": you could not run what is needed. Say what is missing.
7. Fill "observed" with what you saw, not what the code intends. For a non-pass, fill
   "finding" with steps to reproduce, expected, and actual.

If you find a defect, record it as a fail. Do not talk yourself into accepting it as minor.
Also list, in your reply only, behavior in the app that the SPEC does not ask for.

You may write only verification.json (the pending results) and files under artifacts/proofs/.
Do not edit app source, tests, the SPEC, or tasks_tracking.json, and do not fix anything.
Stop every server you started. Reply with one line per AC: id, verdict, reason.
```

## verification.json

```json
{
  "spec_path": "specs/plans/NNN-slug/SPEC-NEXT.md",
  "round": 1,
  "app_fingerprint": "…",
  "results": [
    {
      "ac": "AC-1",
      "hash": "…",
      "verdict": "pass | fail | unverifiable",
      "tests": [{ "command": "…", "exit_code": 0 }],
      "observed": "Saved an item with a 200-character name; it was listed and survived a reload.",
      "finding": ""
    }
  ]
}
```

`check_specs.py` rejects a `verified` task when an AC has no verdict, a non-pass verdict, no observation, or (tier ≥ 1) no green test run. It cannot tell whether a verdict is honest, which is why the evaluator must be a separate agent.
