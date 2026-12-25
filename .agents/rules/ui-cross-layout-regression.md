---
description: When a UI change for one layout (desktop or mobile) must be tested on the other.
alwaysApply: true
---

# UI cross-layout regression

The app has separate desktop and mobile layouts. A change meant for one can break the other.

- **Check shared code first.** Before changing UI for one layout, find out whether the widget, screen or style is also used by the other layout. Look at the feature's `IMPLEMENTATION.md` (Entry and Coupled sections) and `experience.md`, then Grep for other users of the widget.
- **If it is shared, test both.** Write or run a test at the other layout's screen size, along with the test for the layout you changed. This applies in both directions: desktop change → check mobile, mobile change → check desktop.
- **If it is not shared** (the code is only reachable from one layout), skip the other-layout test and say so in the final report.
- **Pick the tier for the other layout** with "Choosing a tier when none is given" in [specs/contracts/test-tiers.md](../../specs/contracts/test-tiers.md). A small change needs a widget test at the other layout's size. A medium or large change escalates (integration journey on the other layout, and a proof screenshot that you Read). This waives the usual `p` suffix for that screenshot. When checking mobile from a desktop change and no emulator is online, use the tech pack's no-device layout backup if it has one (`flutter-getx`: `flutter-mobile-test-on-macos`).
- **If a device the escalation needs is unavailable,** follow the device rules in [specs/contracts/test-tiers.md](../../specs/contracts/test-tiers.md). Do not silently fall back to a widget test.
- **Report the result.** State which tier you ran on the other layout and why. Do not claim the other layout is fine without a test or a code-level reason.

An explicit tier from the user still wins; mention in the report what was skipped on the other layout.
