---
name: ui-design
description: >
  Design UI screens and record the design information (feature intent, behavior,
  notes, changes) in a design workspace, before or alongside the PRD feature doc.
  Used when the user invokes /ui-design with a description, a PRD feature, or an
  existing SPEC. Standalone: no other workflow skill reads its output. The tech
  pack owns the workspace location and tooling.
---

# UI design

Design is the **first** step of a feature. The human drafts a PRD feature, designs the UI here, looks at it, adjusts it, and only then asks to update the PRD from the design notes. The SPEC is written or updated afterward through `/spec-feature` or `/plan-change`.

```
PRD feature draft  →  /ui-design (iterate)  →  design OK  →  /ui-design update-prd  →  PRD updated  →  SPEC later
```

This skill is **standalone**. `/spec-feature`, `/plan-feature`, `/plan-change`, and `/mirror-feature` do not read design output. The human links it by hand (for example a SPEC's `source:` or a `REQUEST.md` can point at a design-notes file).

## Stack gate

The tech pack decides where the design workspace lives and how it runs (a web project, a `lib/design/` folder, and so on). Follow the active tech pack's `skills/ui-design/` and [ui-contract.md](../../../specs/contracts/ui-contract.md). If the pack has no `ui-design` skill, or [ARCHITECTURE.md](../../../ARCHITECTURE.md) still says **not configured**, **stop** and tell the user to `/use-tech-spec-pack <pack-id>` (see [README.md](../../../README.md)). Do not invent a stack or a workspace.

## Usage

Free-form arguments:

| Call                                               | Meaning                                                                                                    |
| -------------------------------------------------- | ---------------------------------------------------------------------------------------------------------- |
| `/ui-design <description>`                         | Design from a description. Ask for the feature name if it cannot be derived.                              |
| `/ui-design @docs/PRD/<actor>/<feature>.md [notes]` | New feature: design from a PRD feature draft.                                                              |
| `/ui-design @<SPEC.md> [notes]`                    | Existing feature: also read its `IMPLEMENTATION.md`, `experience.md`, and the existing design notes.     |
| `/ui-design update-prd @<design-notes or PRD>`     | Only after the user says the design is okay: write the design decisions back into the PRD feature doc.   |

Trailing text is the user's notes for this iteration ("make the SKU table denser", "add an empty state").

## Process

1. **Resolve** the feature slug (the leaf name used by `specs/features/` and `design-notes.md`) and read the inputs: the PRD feature, plus SPEC, IMPLEMENTATION, and prior design notes when the call names a SPEC. Read the matching `feature-<name>` skill if one exists. Skip ARCHITECTURE and the contracts unless the workspace needs them.
2. **Build or adjust** screens in the pack's design workspace. Rules:
   - Use the shared UI building blocks the pack names. Do not copy them into the workspace.
   - Mock data only. No service or network calls.
   - Take labels and messages from the PRD/SPEC text. Mark wording you had to invent as new in the notes.
   - Show every state the feature needs: loading, empty, error, populated.
   - One screen per file; each file names its source (PRD/SPEC section) in a top comment.
3. **Record** the design in the feature's `design-notes.md` on **every** iteration, not only at the end (format below). The code shows how it looks; the notes keep what the code cannot: why, how it behaves, what changed.
4. **Show and prove.** Tell the user how to see the result (the pack's run command), and iterate on their feedback. When the design work for this iteration is done, run the workspace (starting a server is fine) and check the design on it. Saved image proofs depend on the iteration:
   - **First design of a screen or feature: required.** Capture a proof screenshot of every screen and state built, save them under `artifacts/proofs/design_<feature>/`, and Read each PNG to check it before reporting. List the paths in the reply.
   - **Later adjustments: only when the user asks for proof, or when the change is big** (a new screen or state, a layout rework, or a flow that changes how the user moves through the feature). Simple fixes need no image proof by default: spacing, size, wording, an icon, one control moved, or removing an element (a count, badge, label, bar, or a value that repeats one shown nearby). Check them on the running workspace but do not save a proof file; say in the reply that no proof was saved.
   - If a required screenshot cannot be captured, say why and what is missing. Do not touch the PRD, `specs/`, or the app source while iterating.
5. **Update the PRD** only when the user says so (`update-prd`): show the delta, apply it to the PRD feature doc, mark those entries applied in the notes, and remind that the SPEC is a separate step.
6. Never edit an approved SPEC or IMPLEMENTATION, `ARCHITECTURE.md`, or `specs/contracts/*`.

## `design-notes.md` format

One file per feature, at the path the pack names. Keep each section short and written so a SPEC author can lift it.

- **Feature:** one paragraph on intent and who uses it.
- **Screens & states:** screen file, states covered, source (PRD/SPEC section).
- **Behavior:** what each action does, validation, empty and error handling, rules the UI implies.
- **Notes & decisions:** why a layout or wording was chosen; open questions.
- **Changes:** dated list of iterations (`2026-12-09 v2: moved SKUs under Variants`).
- **PRD/SPEC impact:** each divergence from the PRD or SPEC, with line references, and whether it is applied to the PRD yet.
- **Integration:** what to resolve when the screens move into the real app.

Extend the existing notes file; do not start a second one. If the file uses an older layout, map its sections into these (for example "Notices" into Notes & decisions, "SPEC impact" into PRD/SPEC impact) and keep their content. A notes-only iteration (the user asks to record or plan a change without building it) is fine: write it under Changes as "designed, not built" and name the planned screen file. Changes entries start with the date; a version label is optional.

## Boundaries

- A design may go beyond the PRD or SPEC to prepare a new feature or change. Record it under PRD/SPEC impact; it is accepted as design exploration, not as a product change.
- Moving a custom component from the workspace into shared UI is a human decision.
- No `change-log.json` entry and no `todo.md` checkbox: this skill ships no feature behavior.
