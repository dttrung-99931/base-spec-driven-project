---
name: extract-tech-spec-pack
description: >
  Extract a tech spec pack from an existing app repo into
  .agents/skills/tech-spec-packs/<pack-id>/ following PACK_STRUCTURE.md.
  Pack = git-aware base-project/ (base + one template feature) + authored
  PACK_STRUCTURE meta including stack-general common-experience.md (no product
  domain dump). Modes: /extract-tech-spec-pack <source-repo> [--pack-id <id>]
  [--out <dir>] [--template-feature <name>]. Does not plug the pack — use
  /use-tech-spec-pack after. Explicit invocation. First-init only (README).
disable-model-invocation: true
---

# Extract tech spec pack

Build a **portable** pack: **`base-project/`** (app tree) **+ PACK_STRUCTURE meta**.

```
/extract-tech-spec-pack /path/to/existing-app --pack-id flutter-getx
/extract-tech-spec-pack /path/to/existing-app --pack-id flutter-getx --template-feature settings
/extract-tech-spec-pack /path/to/existing-app --pack-id my-stack --out /path/to/base/.agents/skills/tech-spec-packs
```

## Defaults

| Arg | Default |
| --- | --- |
| `--out` | `<this-repo>/.agents/skills/tech-spec-packs` |
| `--pack-id` | Infer from stack (e.g. `flutter-getx`) or ask once |
| `--template-feature` | Ask once if unclear; for Flutter GetX extract from smart-planner-style apps use `settings` |

Schema: [../PACK_STRUCTURE.md](../PACK_STRUCTURE.md).

## Hard rules

1. **Do not copy source product specs** (`specs/features/*` living SPECs, plans, fix todos)
   into the pack. Do **not** dump source `specs/contracts/*` as-is.
2. **Author** pack `ARCHITECTURE.md`, `contracts/*`, `scripts/*`, `SKILL.md`, `MANIFEST.md`,
   and **`common-experience.md`** into the PACK_STRUCTURE schema by **discovering** the
   source (read source `AGENTS.md`, `ARCHITECTURE.md`, README, verify scripts, and source
   `specs/features/common-experience.md` for **general** lessons only) and **restructuring**
   stack truth into the pack.
3. **`common-experience.md` — general only:** keep cross-cutting lessons that apply on this
   **stack** (shared handlers, Rx, layout reuse, IT shape, i18n helpers, …). **Drop**
   app-domain / product-only notes (feature-specific invariants, product schedule/goal rules,
   lessons that only make sense for one product surface). Prefer portable rules; `Ex:` may
   stay concrete. If the source has no useful general notes, ship the standard header stub.
4. **`base-project/`** is git-aware: copy only tracked (or ignore-respecting) files — never
   `.git`, never gitignored paths (`build/`, `.dart_tool/`, `.DS_Store`, …). Prefer
   `git ls-files` / `git archive` from the source repo.
5. **Base + one template feature only** — strip other product features. Template must be a
   **full** feature (include minimum hard deps + a minimal shell entry so the tree is coherent).
6. **Portable** — no machine-local absolute paths or private repo URLs in pack files.
7. **Stop** after writing the pack — do **not** run `/use-tech-spec-pack`.

## Include

### `base-project/`

- App shell, platform folders, `pubspec.yaml` / lock, analysis config, assets needed to run
- `lib/core`, `lib/config`, needed `lib/shared`, entry (`main_*.dart`, `app.dart`, bindings)
- **One** template feature under `lib/features/<template>/` (+ minimum coupled shared
  services/models and a minimal shell that can open that feature)
- Template-related unit / widget / integration tests that still apply after the strip
- Source `.gitignore`, `.fvmrc` (or stack pin), and similar portable tooling files
- **Design workspace shell** when the source has one, at the path the stack uses: root `design/`
  for a React web app (config, `package.json`, `src/App.tsx`, `main.tsx`, `index.css`), or
  `lib/design/` for Flutter (its shell files). Copy it into `base-project/` at that same relative
  path. Shell only: no feature folders (`design/src/features/*`, `lib/design/<feature>/`), no
  `design-notes.md`, no product screens. Tech-specified, so it lives in the pack, not in the
  harness docs.

### PACK_STRUCTURE meta

- Authored `ARCHITECTURE.md` (stack layers / DI / folder map; no product feature dump)
- Authored `contracts/` overlays (DoD, test-tiers, ui-contract, architecture-layers, …)
- Authored `scripts/init.sh`, `scripts/verify.sh` (adapt from source understanding)
- Authored **`common-experience.md`** (stack-general lessons only — see hard rule 3)
- **Stack skills** from source `.agents/skills/` / `.cursor/skills/` — testing, UI kit,
  QC mindset, release recipes for that stack
- `SKILL.md`, `MANIFEST.md`

## Exclude

- Other product features (screens/controllers not required by the template)
- Source product `specs/` trees (living feature SPECs, plans, fix todos); **except** reading
  `common-experience.md` to **filter** general lessons into the pack file
- QC campaign product history; release/demo seeds; product feature folders under any design
  workspace (`design/src/features/*`, `lib/design/<feature>/`); `design-notes.md` files
- `feature-*` skills; harness-core workflow skills (`spec-feature`, `mirror-feature`, `plan-feature`,
  `plan-change`, `implement`, `verify-implementation`, `gen-test-flows`, `qc-test`, `quick-fix`, `test-proof`, `ui-design`)
- **`e2e-testing`** when extracting from Flutter apps (unless the user explicitly asks)
- Gitignored / build artifacts; `.git`; machine-local paths

## Steps

1. Read [../PACK_STRUCTURE.md](../PACK_STRUCTURE.md). Resolve `source`, `pack-id`, `out`,
   `template-feature`.
2. **Discover** — open source `AGENTS.md`, `ARCHITECTURE.md`, README, `scripts/init.sh` /
   `verify.sh`, and relevant contract *concepts* (read for understanding only). Also read
   source `specs/features/common-experience.md` (if present) and mark which bullets are
   **stack-general** vs **product-domain**. Note stack tags, layer rules, verify/IT recipes. Note
   where the stack keeps its design workspace, if any: root `design/` for a React web app,
   `lib/design/` for Flutter, or none.
3. Create `out/<pack-id>/` with `contracts/`, `scripts/`, `skills/`, `base-project/`.
4. **Extract `base-project/`**
   - From source git: list tracked files (`git -C <source> ls-files`).
   - Copy allowed paths into `base-project/` (platforms, pubspec, lib core/config/shared,
     template feature, minimal shell, needed tests/assets/tooling).
   - Remove or never copy other `lib/features/*`, release/demo trees, product specs. Copy a
     design shell only as described under Include.
   - Wire a **minimal shell entry** that opens the template feature; stub or thin-wire only
     hard deps the template needs to compile/run as a demo.
   - Anonymize package/display names when the source product name would leak into a
     portable pack (document in MANIFEST).
5. **Author PACK_STRUCTURE meta** (restructure — do not paste source product specs):
   - Write pack `ARCHITECTURE.md` from discovered stack truth.
   - Write pack `contracts/*` suited to the stack (portable overlays for harness plug-in).
   - Write pack `scripts/init.sh` + `verify.sh` for the harness after plug-in.
   - Write pack **`common-experience.md`**: header + **only** general/stack bullets from
     source (rewrite wording if needed to drop product-only framing). Omit domain-only notes.
   - Copy allowed stack skills → `skills/<skill-name>/`.
   - Record the design workspace path in `SKILL.md` and `MANIFEST.md` (`design/`, `lib/design/`,
     or `none`).
   - If the pack has a design shell: write `skills/ui-design/SKILL.md` with the stack half of
     `/ui-design` (workspace path, run/build commands, shared-UI rules, how a feature moves
     into the app). The workflow half is the harness skill `.agents/skills/ui-design/`; do not copy it.
   - Write `SKILL.md` (stack summary, skill index, when to load each skill, verify/IT recipes).
   - Write `MANIFEST.md` (pack id, stack tags, anonymized source kind, date, template
     feature, include/exclude — note common-experience filter — no machine-local paths).
6. **Sanity-check** — no gitignored junk under `base-project/`; no design feature folders or
   `design-notes.md` under the design shell; only template (+ deps) under
   features; no `/Users/...` paths; no source product SPEC trees; `common-experience.md` has
   no product-domain-only lessons; `e2e-testing` absent unless requested.
7. **Handoff** — pack path + remind user to `/use-tech-spec-pack <pack-id>` (plugs
   `common-experience.md` → `specs/features/common-experience.md`).

Missing pieces → stub files + notes in MANIFEST. Do not invent product ACs.
