---
name: flutter-fix-and-verify
description: >
  Flutter + GetX notes for the core workflow skills (/enhance-and-fixbug,
  /test-proof, /qc-test). Tiers, device targets, Mobile MCP, proof, strings and
  test commands live in contracts/test-tiers.md; this skill adds QC lessons.
  Load when a task runs on the flutter-getx pack.
---

# Flutter fix & verify

Tier meaning, device suffixes and resolution, Mobile MCP, screenshot proof, test locations/commands and the en/vi strings rule are in [contracts/test-tiers.md](../../contracts/test-tiers.md) (copied to `specs/contracts/test-tiers.md` when the pack is plugged in). Follow it.

## Integration journeys and QC

Do not write N thin one-action integration cases for N ACs. Prefer one primary journey plus side variants, shaped to the implementation. Flow documents stay in product language; only the campaign Dart file uses finders. Prefer scripted device tests; use Mobile MCP only for visual/layout risk.

## QC experience from the original Flutter app

Lessons the core `/qc-test` skill used to carry; apply them for planning/calendar style UIs:

- **Axis / zoom:** an empty or default multi-day sub-goal must not blow the axis to days and zoom out; short unfilled tasks stay on a short hour range with zoom-in so cards fit. Zoom is pixels-per-hour: switching hour→day duration must grow card height and show day labels without changing zoom density.
- **Spacing:** the gap between sequential roots = break-buffer minutes (not a visual min-card gap). A new FAB root / sub-goal appends after last end + break; assert time offset and on-screen order.
- **Today start:** the schedule/axis start for "today" is now + break buffer, not the configured workday start hour.
- **Schedule:** nested optional empty sub-goals must not hang Create schedule; offsets and parallel packing must match the draft axis.
