# design

Design workspace for `/ui-design`. Draw feature screens and states while writing the PRD feature, so the design can be checked before the SPEC. The workflow (inputs, iteration, `update-prd`, notes format) is the skill [.agents/skills/ui-design/SKILL.md](../.agents/skills/ui-design/SKILL.md).

## Stack-neutral

This folder holds docs only. The stack decides the real workspace: the active tech pack's `skills/ui-design/` names where the design lives, how to run it, and the shared UI building blocks to use. Examples:

- A web (React) pack: a standalone project in `design/`.
- A Flutter pack: a `lib/design/` folder.

Until a pack is plugged in, `/ui-design` stops and asks you to run `/use-tech-spec-pack <pack-id>` (see [README.md](../README.md)).

## Layout

```
design/
  README.md               # this file
  _template/
    design-notes.md       # starter for a feature's notes file
  <feature>/              # created by the pack's workspace, one folder per feature
    design-notes.md
```

Copy `_template/design-notes.md` to `<feature>/design-notes.md` (or the pack's path) when a feature design starts. Do not add app code here.
