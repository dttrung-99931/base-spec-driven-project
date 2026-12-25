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

- **The builder can't approve its own work.** It can only say `implemented`. A separate agent runs the tests, tries the app with inputs the tests don't use, and grades each acceptance criterion (AC). Only that makes a task `verified`.
- **Test flows come from the spec, not the code.** A QC agent designs the integration flows from the SPEC alone. It never sees the implementation, so it tests what you asked for, not what was built.
- **Every feature keeps its own memory.** `SPEC.md` says what it does, `IMPLEMENTATION.md` says how it is built, and `experience.md` holds the lessons learned. A new chat starts informed instead of rediscovering the code.
- **You review only what changes.** To change a feature, you read a short `SPEC-DELTA.md`: which ACs are added, modified, or removed. It merges into the SPEC only when the work is done.
- **Rules are checked, not just written down.** A script rejects a task marked verified without a passing grade, an AC that no task covers, and a change to any AC that your approved delta doesn't list.
- **Improvements travel.** Tune the workflow in one project, `push` it to the base, and `pull` it into the others. Local edits are merged, not overwritten.

## Quick start

You need `git`, `python3` (3.9+), and a coding agent that reads `AGENTS.md` and skills. See [which agents](#which-agents).

**1. Install the skill, once per machine**

```bash
npx skills add dttrung-99931/base-spec-driven-project --skill base-spec -g
```

It asks which agents to install for.

<details>
<summary>Without Node.js</summary>

```bash
git clone https://github.com/dttrung-99931/base-spec-driven-project ~/.base-spec
~/.base-spec/install.sh
```

</details>

**2. Add it to a project.** Open your agent in the project folder:

```
/base-spec init flutter-getx
```

An empty folder also gets a starter app. A repo with code keeps its code; no file is overwritten. Teammates who clone the project need no install.

**3. Build your first feature.** Write a short file like the login example at the top, then run `/spec-feature @<your file>`.

## Which command?

| You want to | Use |
| --- | --- |
| Build a new feature | `/spec-feature` → `/plan-feature` → `/implement` |
| Change a feature, or do repo work such as an app icon | `/plan-change` → `/implement` |
| Fix a bug or make a small tweak | `/quick-fix` |
| Document a feature that has no spec | `/mirror-feature`; add `with-tests` to plan tests that lock today's behavior |
| Test a feature or flow in depth | `/qc-test` |
| Run a task list while you are away | `/autowork` (macOS) |

The full guide is in [docs/WORKFLOW.md](docs/WORKFLOW.md).

## Which agents?

Everything is in `AGENTS.md` and `.agents/`, with no copy per tool. How much runs by itself depends on the agent:

| | Claude Code | Cursor | Other agents |
| --- | --- | --- | --- |
| Skills | Yes | Yes | If it reads `.agents/skills/`; otherwise ask it to follow the `SKILL.md` |
| Always-on rules | Yes | Yes | Through `AGENTS.md`, which tells the agent to read them |
| Independent check | Yes | If it can start sub-agents | Same; otherwise run `/verify-implementation` in a new chat |
| Reminder to run `verify.sh` | Yes | No | No |

The checks in `scripts/` work with any agent. Some agents call a skill in another way than `/name`.

## Tech packs

The workflow fits any stack. A **tech pack** adds what is specific to one: architecture, definition of done, test commands, agent skills, and a starter app.

| Pack | Stack |
| --- | --- |
| `flutter-getx` | Flutter, GetX, hive_ce, shadcn_ui |
| `microservice-nest-react-monorepo` | NestJS microservices, React, Vite, Turborepo |

For another stack, run `/base-spec init` without a pack and fill in `ARCHITECTURE.md`, `specs/contracts/`, and `scripts/verify.sh`. Or build a pack from an app you already have, inside this repo: `/extract-tech-spec-pack /path/to/app --pack-id <name>`. See [pack structure](.agents/skills/tech-spec-packs/PACK_STRUCTURE.md).

## Keep projects in sync

```
/base-spec status   # what differs
/base-spec pull     # base → project, merged on a new branch
/base-spec push     # project → a branch of the base
```

Already cloned this repo the old way? Run `/base-spec pull` in that project. It finds the version you started from, and leaves your specs and plans as they are.

## Know the limits

- **The check costs tokens and time.** For a small change or a prototype, turn it off in the plan: `verify_implementation: false`.
- **It is only as good as your ACs.** A vague criterion gets a vague check.
- **It checks behavior,** not code quality, architecture, or security, unless an AC covers them.
- **Your review still matters.** The two approvals are where you catch the wrong feature.

## Contributing

Workflow skills are in `.agents/skills/`, always-on rules in `.agents/rules/`, and the sync skill in `skills/base-spec/`. [AGENTS.md](AGENTS.md) has the full directory map. After you change a script:

```bash
python3 -m unittest discover -s scripts/tests
python3 -m unittest discover -s skills/base-spec/tests
```
