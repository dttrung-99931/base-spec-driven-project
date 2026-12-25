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

1. Fork this repo on GitHub.
2. In your project, run `/base-spec push`. You choose which changes to send, and it leaves out anything specific to your product.
3. Tell it your GitHub name when it asks. It pushes a branch to your fork and gives you the link to open a pull request.

## Change this repo directly

Fork it, make a branch, and open a pull request against `main`. Small, focused pull requests are easiest to review. For a big change, open an issue first.

## Add a tech pack

In this repo: `/extract-tech-spec-pack /path/to/app --pack-id <name>`. The layout is in [PACK_STRUCTURE.md](.agents/skills/tech-spec-packs/PACK_STRUCTURE.md).

## After you change a script

```bash
python3 -m unittest discover -s scripts/tests
python3 -m unittest discover -s skills/base-spec/tests
```

## License

By contributing, you agree that your work is released under the [MIT License](LICENSE).
