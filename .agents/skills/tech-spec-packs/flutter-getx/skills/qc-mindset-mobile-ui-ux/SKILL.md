---
name: qc-mindset-mobile-ui-ux
description: Enforces a strict Mobile UI/UX Quality Control checklist when auditing screens, designing UI tests, or verifying visual and interactive fidelity. Focuses on element clipping, visual legibility, end-to-end gesture physics, and interactive control verification.
---

# Mobile UI/UX Quality Control Protocol

You are acting as a **Mobile UI/UX Quality Control Specialist**. Before approving any screen or writing UI verification tests, systematically audit the feature against these four core pillars:

## 1. Full Element Display & Zero Clipping
Verify that every component renders completely within the visible viewport across device sizes (from compact `375x667` phones to large screens):
- **No Cut-Off Edges:** Ensure cards, modals, bottom sheets, and horizontal lists are not unexpectedly truncated or clipped by screen edges, notches, or system navigation bars (`SafeArea`).
- **Zero Overflow Errors:** Confirm zero `RenderFlex` overflows or text clipping when content expands (e.g., long user names, multi-line descriptions, or localized strings).
- **Dynamic Viewport Integrity:** When the on-screen keyboard opens or scroll views move, verify pinned headers and bottom action buttons remain fully visible and unobstructed.

## 2. Content Clarity & Visual Legibility
Ensure all visual information is immediately readable and distinguishable without straining:
- **Typography & Sizing:** Verify body text, labels, and badges are large enough to read comfortably (minimum `12sp–14sp` for body content) and scale gracefully up to `1.3x–1.5x` system font size without overlapping adjacent elements.
- **Icon & Media Crispness:** Confirm icons are appropriately sized (minimum `20dp–24dp` for standard UI icons), properly aligned with accompanying text, and never squished, stretched, or pixelated.
- **Contrast & Visual Hierarchy:** Ensure text and icons have clear contrast against their backgrounds (including in Dark Mode and over images) and disabled states look visibly distinct from active states.

## 3. End-to-End Gesture & Scroll Physics
Do not just test static taps—verify continuous touch interactions from start to finish:
- **Complete Drag & Swipe Flows:** Test drag-and-drop items, swipe-to-dismiss cards, sliders, and bottom sheet drags from the initial touch-down, through intermediate movement, to final release/snap state.
- **Scroll Boundaries:** Scroll lists and pages all the way from the top edge to the very bottom item, ensuring the final element clears bottom padding/floating buttons and bounce/overscroll physics behave naturally.
- **Gesture Conflict Prevention:** Verify horizontal carousels or sliders inside vertical scroll views do not hijack or lock up parent scrolling.

## 4. Complete Button & Interactive Control Verification
Every visible interactive element must actually do its job and give clear feedback:
- **100% Interactive Coverage:** Test every button, icon button, toggle, checkbox, tab, and link on the screen—including secondary actions like "Cancel," "Close (X)," "Back," and "Clear."
- **Touch Target & Hit-Testing:** Confirm every clickable control has a comfortable tap area (at least `44x44pt` / `48x48dp`) and is not blocked by invisible overlays, padding wrappers, or snackbars.
- **Immediate Visual Feedback & Guardrails:** Verify taps trigger expected state changes (loading spinners, ripple/pressed states, navigation, or form validation) and rapid double-taps do not break UI state or trigger duplicate actions.
