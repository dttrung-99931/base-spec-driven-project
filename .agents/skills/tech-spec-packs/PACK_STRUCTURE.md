# Tech spec pack file structure

Every pack under `.agents/skills/tech-spec-packs/<pack-id>/` (except the meta skill
`extract-tech-spec-pack`) must include:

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
  placement.json           # optional: pack skills that go to .agents/skills/ in projects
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

**How a project gets a pack** (`/base-spec init <pack-id>`; the mapping is in `skills/base-spec/scripts/base_spec.py`):

| In the pack | In the project | Synced later |
| --- | --- | --- |
| `base-project/*` | repo root, empty projects only | no |
| `ARCHITECTURE.md` | `ARCHITECTURE.md`; a repo with code gets a stub to fill in | no |
| `contracts/*` | `specs/contracts/` | yes, except `domain-invariants.md` |
| `scripts/*` | `scripts/` | yes |
| `common-experience.md` | `specs/features/common-experience.md` | yes, both sides' lessons are kept |
| `SKILL.md`, `MANIFEST.md`, `skills/*` | same path | yes |
| `skills/<name>` listed under `outside` in `placement.json` | `.agents/skills/<name>`, where agents trigger it on their own | yes |

So a project has no second copy of the pack's app, contracts, or scripts. Refer to them in pack skills by their project path (`specs/contracts/test-tiers.md`), not relative to the pack.
