# Tech spec pack file structure

Every pack under `.agents/skills/tech-spec-packs/<pack-id>/` (except meta skills
`extract-tech-spec-pack` and `use-tech-spec-pack`) must include:

```text
<pack-id>/
  SKILL.md                 # pack entry: stack, activate notes, skill index, verify/IT recipes
  ARCHITECTURE.md          # stack architecture (authored into this schema; no product SPECs dump)
  MANIFEST.md              # pack id, stack tags, source kind, included/excluded
  common-experience.md     # stack-general cross-cutting lessons only (no app-domain notes)
  contracts/               # overlays copied into project specs/contracts/ on use
    architecture-layers.md
    definition-of-done.md
    test-tiers.md
    ui-contract.md         # when UI stack applies
    domain-invariants.md   # only if stack-level; else omit
  scripts/
    init.sh
    verify.sh
  skills/                  # stack-specific agent skills only (not feature-*)
  base-project/            # portable app tree (base shell + one template feature)
                           #   + optional design workspace shell (no features). Its path is set by
                           #   the stack: root design/ (React) or lib/design/ (Flutter); record it
                           #   in SKILL.md
```

**Pack = `base-project/` + PACK_STRUCTURE meta files** (ARCHITECTURE, contracts, scripts,
skills, SKILL.md, MANIFEST.md, `common-experience.md`). Do not ship `BASE_PROJECT.md` as the
scaffold source of truth — the tree under `base-project/` is the scaffold.

**`scripts/verify.sh`** must run `python3 scripts/check_specs.py` (harness-owned, do not copy it into the pack) and,
after a green full run, delete `artifacts/proofs/.verify-nudge-pending`.

**`common-experience.md`:** only **general / stack** lessons (layout, shared handlers, Rx,
tests, i18n patterns, …). Drop product-domain notes (feature names as the lesson, domain
invariants, product-only schedule/goal rules). Same writing style as harness
`specs/features/common-experience.md`.

**Plug-in** (`/use-tech-spec-pack <pack-id>`):

1. Copy `base-project/*` → harness **repo root** (app tree).
2. Copy `ARCHITECTURE.md`, `contracts/*`, and pack `scripts/*` into the project root /
   `specs/contracts/` / `scripts/`.
3. Copy pack `common-experience.md` → `specs/features/common-experience.md` (overwrite).
4. Leave `skills/` under the pack path.
5. Design docs: if the root has no `design/README.md`, copy harness `design/README.md` and
   `design/_template/` from the base spec repo (never overwrite). The pack's `base-project/design/`
   shell is copied with the rest of `base-project/`.
6. Never overwrite harness-owned files from `base-project/` (`AGENTS.md`, starter
   `README.md`, `docs/`, product `specs/` except the overlays above, `.agents/`, `.claude/`,
   `.cursor/`, `scripts/check_specs.py`, `scripts/hooks/`, `scripts/tests/`,
   `qc_test/`, `artifacts/`).
