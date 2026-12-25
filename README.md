# Base spec

**You own `SPEC.md`. Agents own `IMPLEMENTATION.md` and the code.**

A spec-driven workflow for coding agents, in plain Markdown inside your repo. After building a login feature, it looks like this:

```
your-app/
├── docs/PRD/login.md             🧑 you write what you want
├── specs/
│   ├── features/login/
│   │   ├── SPEC.md               🧑 what it does      agent drafts, you approve
│   │   ├── IMPLEMENTATION.md     🤖 how it is built   agent writes, you approve
│   │   ├── experience.md         🤖 lessons for the next agent
│   │   └── change-log.json       🤖 what changed and when
│   └── plans/001-login/
│       ├── tasks_tracking.json   🤖 tasks and their status
│       └── verification.json     🔍 a separate agent's grade for each requirement
├── artifacts/proofs/login/       (local only, not committed)
│   ├── T-04/01-login.png         🤖 screenshot of the finished screen
│   └── verify/01-locked.png      🔍 what the separate agent saw
└── src/, test/                   🤖 code and tests, test first
```

🧑 you own it · 🤖 the building agent · 🔍 an agent that never saw the build

## Example workflow: login feature

You write what you want, for example in `docs/PRD/login.md`:

```markdown
# Login
Users sign in with email and password.
- Wrong password: show an error, keep the email
- 5 wrong tries: lock the account for 15 minutes
```

Then, in your agent (output shortened, for illustration):

```
> /spec-feature @docs/PRD/login.md
  ✓ created specs/features/login/SPEC.md
      AC-1  correct password → home screen
      AC-2  wrong password → error, email kept
      AC-3  5 wrong tries → locked for 15 minutes

  You: read it, set status: approved

> /plan-feature @specs/features/login/SPEC.md
  ✓ test flows designed by a QC agent (sees the SPEC, not the code)
  ✓ created specs/features/login/IMPLEMENTATION.md
  ✓ created specs/plans/001-login/ (4 tasks)

  You: read it, set status: approved

> /implement
  ✓ T-01 … T-04   failing test → code → green
  ⟳ checked by a separate agent
      AC-1  pass
      AC-2  pass
      AC-3  FAIL  still able to log in after 5 tries
  ✓ fixed, checked again: 3 of 3 pass

  Done: login is verified
```

To change the feature later, run `/plan-change`. You approve a short list of the ACs it adds, modifies, or removes, not the whole SPEC again.

## Why use it

- **No self-approval.** The agent that builds can't mark its work `verified`. A separate one runs the tests and the app, and grades every acceptance criterion (AC).
- **Tests follow the spec.** A QC agent designs the test flows from `SPEC.md` alone. It never sees the code.
- **New chats start informed.** What a feature does, how it is built, and what went wrong before all stay in the repo.
- **Small reviews.** For a change, you approve a short list of what is added, modified, or removed.
- **Enforced by scripts.** Skipped steps fail a check, so it doesn't rely on the agent remembering the rules.
- **Improve once, use everywhere.** Send a workflow fix to the base, and pull it into your other projects.

## Quick start

You need `git`, `python3` (3.9+), and a coding agent.

**1. Install, once per machine**

```bash
npx skills add dttrung-99931/base-spec-driven-project --skill base-spec -g
```

<details>
<summary>Without Node.js</summary>

```bash
git clone https://github.com/dttrung-99931/base-spec-driven-project ~/.base-spec
~/.base-spec/install.sh
```

</details>

**2. Add it to a project.** In your agent, inside the project folder, run one of:

```
/base-spec init flutter-getx                        # Flutter, GetX
/base-spec init microservice-nest-react-monorepo    # NestJS, React
/base-spec init                                     # any other stack
```

Your existing files are never overwritten. An empty folder also gets a starter app when you name a stack. For any other stack, you fill in the architecture and test commands before the first build.

**3. Build a feature.** Describe it in a file, as in the login example, and run `/spec-feature @<file>`.

**Which agents?** It works fully in Claude Code. Cursor and other agents that read `AGENTS.md` and `.agents/skills/` can run the workflow too. If yours can't start sub-agents, run `/verify-implementation` in a new chat.

## Which command?

| You want to | Run |
| --- | --- |
| Build a new feature | `/spec-feature` → `/plan-feature` → `/implement` |
| Change a feature | `/plan-change` → `/implement` |
| Fix a bug or make a small tweak | `/quick-fix` |
| Write the spec of a feature that already exists | `/mirror-feature` |
| Test a feature in depth | `/qc-test` |

More in the [workflow guide](docs/WORKFLOW.md).

## Share improvements between projects

Each project has its own copy of the workflow, so you can tune it there and teammates install nothing.

```
/base-spec status   # what differs from the base
/base-spec pull     # get the newest base, keeping your edits
/base-spec push     # send an improvement back
```

## Tech packs

A tech pack fits the workflow to one stack: architecture, definition of done, test commands, agent skills, and a starter app. The two above are included. To make one from an app you already have, see [tech packs](.agents/skills/tech-spec-packs/README.md).

## Know the limits

- **The check costs tokens and time.** Turn it off for a small change with `verify_implementation: false` in the plan.
- **It is only as good as your spec.** A vague criterion gets a vague check.
- **It checks behavior,** not code quality or security, unless the spec asks for them.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE). Bundled third-party skills keep their own licenses.
