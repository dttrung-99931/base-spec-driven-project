---
name: feature-<leaf>
description: >
  Knowledge pack for <leaf>. Load when that feature is in scope.
  Points at <pack>.
---

# Feature: <leaf>

Fast overview start — not an exhaustive map of the app source tree.

## Load first (this session, once)

The pack is `<pack>`. The leaf folder name is `<leaf>`. A pack is `specs/features/<leaf>/` or `specs/features/<group>/<leaf>/`.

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
