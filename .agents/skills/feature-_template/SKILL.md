---
name: feature-_template
description: >
  Template for feature knowledge packs. Copy to feature-<name>/SKILL.md and
  point at specs/features/<name>/. Cursor loads when that feature is in scope.
---

# Feature: <name>

Fast overview start — not an exhaustive map of the app source tree.

## Load first (this session, once)

1. `specs/features/<name>/SPEC.md` — product truth / ACs
2. `specs/features/<name>/IMPLEMENTATION.md` — how this feature is built
3. `specs/features/<name>/change-log.json` — recent changes (skim latest entries)
4. `specs/features/<name>/experience.md` — recurring traps (incl. `## Source discovery`)

Skim `specs/features/common-experience.md` when the work is shared/cross-feature.

## Then search

After the pack, use Grep/Glob as needed. Prefer lessons in this feature’s `experience.md`.

## Do not

- Treat the pack as a full file tree
- Skip the pack and rediscover from scratch on first touch
