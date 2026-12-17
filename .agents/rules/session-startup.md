---
description: Architecture, contracts, and env — load only when the work needs them.
alwaysApply: true
---

# Session startup (conditional load map)

Pointers — open files when the loading rules apply. Do **not** dump them on every new chat or every turn. Once loaded in this chat, reuse (do not re-read).

## Pointers

- Architecture: [ARCHITECTURE.md](ARCHITECTURE.md)
- Contracts: `specs/contracts/` (also **contracts-pointers** rule)
- Cross-cutting lessons: [specs/features/common-experience.md](specs/features/common-experience.md)
- Feature packs: the folder that contains `SPEC.md`, at `specs/features/<name>/` or `specs/features/<group>/<name>/`, via `feature-<name>` skills. The group folder has no `SPEC.md`. The leaf folder name is the slug (`feature_id`, `feature-<name>`). A QC campaign mirrors that pack: `qc_test/<name>/` or `qc_test/<group>/<name>/`. Search both shapes for packs and campaigns; if two share the same leaf name, stop and ask. New packs stay flat unless the todo or the user names a group.
- QC campaigns: [qc_test/README.md](qc_test/README.md) (only when `/qc-test`)

## Loading rules

- **ARCHITECTURE.md** — Designing new features, adding deps, changing folder/DI/layer structure, or cross-feature boundaries (`/create-spec`, `/spec-implementer` path|respec, `/implementer` path|respec, large refactors). If ARCHITECTURE is still the unconfigured stub, **stop** on implement/verify and tell the user to plug a tech pack (README).
- **Relevant contract file(s)** — Before changing behavior that the contract governs (domain → `domain-invariants`; UI → `ui-contract`; claiming done → `definition-of-done`; test ceiling → `test-tiers`).
- **common-experience.md** — First time in the chat you touch **shared** code or a **cross-feature** fix; skip for isolated single-feature chrome.
- **Feature pack** — First touch of that feature in the chat (or `/create-spec` / `/spec-implementer` path|respec / `/implementer` path|respec needs it). Resolve the pack by finding its `SPEC.md` (flat or one group). Prefer the matching `feature-<name>` skill.
- **Guidance skills** — On `/spec-implementer do|do-one` or `/implementer do|do-one`, before the first code edit, load each skill listed under the approved IMPLEMENTATION **Guidance skills** if it is not already loaded this session. Do not load a skill the section does not name. If the section is absent, do not invent a list.
- **`qc_test/README.md`** — Only when invoking `/qc-test` (or collecting prior `test-flows.md` for `/qc-gen-full-test-flows`).
- **`bash scripts/init.sh`** — Only if deps/env look stale before verify/implement. Use Shell permissions the active stack requires (see ARCHITECTURE / scripts header).

## Explicit skip

Isolated bug fixes, styling/padding, single-file local tweaks — do **not** load ARCH or the full contract set just because the chat is new. Still obey always-on rules (`harness-core`, `contracts-pointers`) and open a contract file only if the change actually touches that concern.
