# Contributing

## Where things are

| Path | What |
| --- | --- |
| `.agents/skills/` | Workflow skills, one folder each |
| `.agents/rules/` | Always-on rules |
| `.agents/skills/tech-spec-packs/` | [Tech packs](.agents/skills/tech-spec-packs/README.md) |
| `skills/base-spec/` | The `/base-spec` skill and its sync script |
| `scripts/check_specs.py` | Checks plans against specs |

[AGENTS.md](AGENTS.md) has the full directory map. Edit rules and skills only under `.agents/`; `.claude/` and `.cursor/` hold links to them.

## Send a workflow fix from a project

Run `/base-spec push` in that project. It commits to a branch of the base; open a pull request from there.

## Add a tech pack

In this repo: `/extract-tech-spec-pack /path/to/app --pack-id <name>`. The layout is in [PACK_STRUCTURE.md](.agents/skills/tech-spec-packs/PACK_STRUCTURE.md).

## After you change a script

```bash
python3 -m unittest discover -s scripts/tests
python3 -m unittest discover -s skills/base-spec/tests
```
