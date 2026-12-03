# Test Tiers — not configured

No tech spec pack plugged in yet.

If choosing test ceilings or device/IT recipes: **stop**.
Tell the user to run `/use-tech-spec-pack <pack-id>` (see [README.md](../../README.md)).
Do not invent a stack testing model.

## Integration journeys (product shape — always)

When planning tier-2 / integration coverage for a new or changed feature screen, prefer:

1. **Primary journey** — complex realistic fixture, mid-journey mutations, assert UI + model, natural exit
2. **Side variants** — same journey with divergences
3. **Intercept** — deep-check handoff to another surface when in scope

Stack-specific how-to-run arrives with the tech spec pack.
