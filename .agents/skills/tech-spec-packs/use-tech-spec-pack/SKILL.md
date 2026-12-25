---
name: use-tech-spec-pack
description: >
  Plug a tech spec pack into the current repo: copy base-project/* into the harness
  root, overwrite ARCHITECTURE.md, specs/contracts/*, scripts/init.sh + verify.sh,
  and specs/features/common-experience.md from
  .agents/skills/tech-spec-packs/<pack-id>/. Does not hoist pack skills to core.
  Preserves harness-owned files. Explicit invocation: /use-tech-spec-pack <pack-id>.
  First-init only (README).
disable-model-invocation: true
---

# Use tech spec pack

Activate a pack already present under `.agents/skills/tech-spec-packs/<pack-id>/`.

```
/use-tech-spec-pack flutter-getx
```

Schema: [../PACK_STRUCTURE.md](../PACK_STRUCTURE.md).

## Steps

1. Resolve `.agents/skills/tech-spec-packs/<pack-id>/`. If missing, stop — tell the user to
   add the pack or run `/extract-tech-spec-pack` first. Require `base-project/` to exist.
2. **Materialize base project:** copy `<pack>/base-project/*` → **harness repo root**
   (`lib/`, `pubspec.yaml`, platforms, `test/`, `assets/`, `.fvmrc`, …).
3. **Preserve harness-owned** — never overwrite these from `base-project/` (skip if present
   in the tree):
   - `AGENTS.md`
   - starter `README.md`
   - `docs/`
   - `specs/` (**except** contract overlays and `common-experience.md` in step 4)
   - `.agents/`
   - `.claude/`
   - `.cursor/`
   - `scripts/check_specs.py`, `scripts/hooks/`, `scripts/tests/`
   - `qc_test/`
   - `artifacts/`
   - `design/README.md` and `design/_template/` (harness design docs; see step 4, last bullet)
4. **Stack overlays:**
   - Copy `<pack>/ARCHITECTURE.md` → project root `ARCHITECTURE.md` (overwrite stub).
   - Copy `<pack>/contracts/*` → `specs/contracts/` (overwrite matching files). Leave
     product-only files the pack does not provide untouched; if the pack includes them,
     overwrite.
   - Copy `<pack>/scripts/init.sh` and `verify.sh` → `scripts/`; `chmod +x`. Prefer pack
     PACK_STRUCTURE `scripts/` over any `scripts/` that came from `base-project/`.
   - Copy `<pack>/common-experience.md` → `specs/features/common-experience.md` (overwrite).
     If the pack omits the file, leave the harness stub untouched and note in the handoff.
   - **Design docs:** the pack's `base-project/design/` (if present) is the stack's design
     workspace shell (at the path the pack's `SKILL.md` records: root `design/` or `lib/design/`)
     and is copied with step 2. Harness docs `design/README.md` and `design/_template/` stay at the
     repo root for every stack and are not in the pack: if `design/README.md` is missing at the root,
     copy `design/README.md` and `design/_template/` from the base spec repo's `design/`
     (sibling `../base-spec-driven-project/design/`). Never overwrite an existing file. If that
     folder is not found, note in the handoff that the design docs must be copied by hand.
5. Do **not** copy or symlink `skills/` into `.agents/skills/` root — agents load from the
   pack path (see pack `SKILL.md` / ARCHITECTURE).
6. Handoff: pack plugged (incl. common-experience); suggest `bash scripts/init.sh`;
   day-to-day via [AGENTS.md](../../../../AGENTS.md) and
   [docs/WORKFLOW.md](../../../../docs/WORKFLOW.md).

Idempotent: re-running the same `pack-id` overwrites the same app/stack targets again.

## Do not

- Edit AGENTS.md to mention the pack
- Invent stack files not in the pack
- Implement product features in this skill
- Overwrite harness-owned paths listed above (other than the explicit overlays)
- Dump product-domain experience into `specs/features/common-experience.md` — that file
  comes from the pack’s filtered `common-experience.md` only
