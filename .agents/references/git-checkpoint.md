# Git checkpoint

One commit per finished task, so an unattended run can be reviewed and rolled back task by task. Used by `/autowork`, and by `/implement` only when the user asks for commits. Paths are from the repo root.

**Start (once):**

1. Not a git repo: skip checkpoints and say so in the report.
2. `git status --porcelain` shows changes: they are the user's. Ask about them in the one question batch before the run: commit them first, or run without checkpoints. No answer means no checkpoints. Never stash, commit, or discard them on your own.
3. Create a branch from the current HEAD: `git switch -c autowork/<YYYY-MM-DD>-<slug>`. Never commit to the default branch. Note the starting commit for the report.

**After each task that reaches `implemented` or `verified`:**

1. Stage only the files that task changed, by path. Never `git add -A`.
2. Commit `<plan-slug> <task-id>: <title>`. Let the repo's hooks run. If a hook fails, fix the cause; never use `--no-verify`.

**A task that ends `blocked`:** do not leave its half-done code under the next task. Save it with `git diff HEAD > artifacts/proofs/<group>/<task>/blocked.patch` (stage new files by path first), then restore only that task's files. Keep edits to `tasks_tracking.json` and `progress.md`.

**End:** report the branch, the starting commit, and the commit per task. Do not push, merge, rebase, or open a pull request unless the user asks.
