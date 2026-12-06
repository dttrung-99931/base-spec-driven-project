---
name: feature-_template
description: >
  Template for feature knowledge packs. Copy to feature-<name>/SKILL.md and
  point at that pack (specs/features/<name>/ or specs/features/<group>/<name>/).
  Cursor loads when that feature is in scope.
---

# Feature: <name>

Fast overview start — not an exhaustive map of the app source tree.

## Load first (this session, once)

The pack is the folder that contains `SPEC.md`: `specs/features/<name>/` or `specs/features/<group>/<name>/`. Point the copied skill at the real pack. The leaf folder name is `<name>`.

1. `<pack>/SPEC.md` — product truth / ACs
2. `<pack>/IMPLEMENTATION.md` — how this feature is built
3. `<pack>/change-log.json` — recent changes (skim latest entries)
4. `<pack>/experience.md` — recurring traps (incl. `## Source discovery`)

Skim `specs/features/common-experience.md` when the work is shared/cross-feature.

## Then search

After the pack, use Grep/Glob as needed. Prefer lessons in this feature’s `experience.md`.

## Do not

- Treat the pack as a full file tree
- Skip the pack and rediscover from scratch on first touch
