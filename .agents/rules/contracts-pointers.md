---
description: Obey specs/contracts — domain, UI, DoD, test tiers (pointers only).
alwaysApply: true
---

# Contracts (read the files — do not invent)

When implementing or verifying, obey:

- [specs/contracts/domain-invariants.md](specs/contracts/domain-invariants.md)
- [specs/contracts/ui-contract.md](specs/contracts/ui-contract.md)
- [specs/contracts/definition-of-done.md](specs/contracts/definition-of-done.md)
- [specs/contracts/test-tiers.md](specs/contracts/test-tiers.md)
- [specs/contracts/architecture-layers.md](specs/contracts/architecture-layers.md)

Do not paste or shadow these into new docs. If a fix would contradict an AC or invariant, stop and ask — except a finished-plan **Adjustment** or a human `/enhance-and-fixbug` checkbox, which updates the living AC to match the ask instead of stopping. QC fail-fix still matches the current SPEC. A contradiction with a domain invariant in `specs/contracts/*` still stops and asks.
If a contract file is still the unconfigured stub, stop implement/verify and tell the user to plug a tech pack (README).
