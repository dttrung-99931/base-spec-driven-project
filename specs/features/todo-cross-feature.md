# Cross-feature follow-ups

Work one feature needs from another feature (or part of one) that is not built yet. Agents write and clear this file (`/spec-implementer`, `/implementer`); a human may edit it.

One `##` section per **trigger feature** (the slug of the feature whose implementation unblocks the work). Keep only sections with entries.

When the trigger feature is implemented, the agent moves its entries into each dependent plan's `todo-adjustments.md` and removes them here. See the **Cross-feature close-out** in `/spec-implementer`.

Entry format:

```md
- [ ] **<dependent-slug>** — pack: <path to the dependent pack>; plan: specs/plans/NNN-slug/. Now: <what is mocked or missing>. Needs from <trigger>: <what it must provide>. Touches: <SPEC section or AC>.
```
