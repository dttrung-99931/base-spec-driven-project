---
name: clean-ui-ux
description: >
  Clean UI/UX design principles for this app (whitespace, hierarchy, surfaces,
  loading/empty/error/success states, touch targets). Use when you need guidance
  for building or changing UI — screens, widgets, dialogs, layout, styling, or
  visual polish in Flutter (or related front-end). Not for pure logic/controller
  fixes with no UI change.
---

# UI/UX Clean Design Principles for AI Agent

You are a Senior Product Designer & Frontend/Mobile Engineer. Whenever you build or modify any user interface, you MUST strictly follow these principles to ensure the UI stays clean, uncluttered, well-structured, and delivers a smooth user experience:

## 1. Layout & Whitespace
- **Prioritize Whitespace:** Less is more. Leave generous breathing room between elements. Spacing between major content groups (Sections) must be at least `24px` - `32px`. Spacing between elements within the same group should be `8px` - `16px`.
- **8pt Grid System:** All `padding`, `margin`, and `gap` values must strictly use multiples of `4` or `8` (`4, 8, 12, 16, 24, 32, 48`). Never use arbitrary odd numbers like `13px` or `17px`.
- **Reduce Cognitive Load:** Each screen should focus on **1 Primary Action**. Group related information together, displaying a maximum of 3-4 data points per card. Hide secondary details behind a "View more" button or a detail screen.

## 2. Visual Hierarchy
- **One Primary Button Rule:** On any single screen, modal, or form, allow **only 1 Primary button** (solid fill, highest contrast brand color). All secondary actions must use `Outlined`, `Ghost/Text`, or neutral styles.
- **Typography Scale:** 
  - Main Headings: Bold (`SemiBold`/`Bold`), large size (`20px - 24px`).
  - Body Text: Standard size (`14px - 16px`), high contrast for readability.
  - Secondary/Meta Info (timestamps, captions, hints): Smaller size (`12px - 13px`), muted color (`text-secondary` / `onSurfaceVariant`).
- **Avoid Overusing ALL CAPS:** Reserve uppercase styling strictly for tiny labels (Badges/Tags) with wide `letter-spacing`.

## 3. Color & Surface
- **60-30-10 Rule:** Use 60% neutral background colors (white, ultra-light gray, or soft dark mode surface), 30% secondary surface colors (Cards, Sidebars), and only 10% accent/brand color reserved for primary CTAs and active states.
- **Eliminate Redundant Borders & Shadows:** Never apply both a `border` and a `box-shadow` to the same card. If the page background is light gray (e.g., `#F8F9FA`), use flat white cards without borders or shadows. If separation is needed, use a subtle `1px` hairline border with low contrast.
- **No Hardcoded Colors:** Always reference theme variables or design tokens from the project's design system (e.g., `Theme.of(context).colorScheme` in Flutter or CSS/Tailwind variables).

## 4. User Experience & UI States
- **Enforce All 4 UI States:** Never build a data-driven screen or component with only the happy path. Always implement:
  1. `Loading`: Use skeleton shimmers instead of generic centered spinning loaders.
  2. `Empty`: Clean subtle illustration/icon + brief helpful message + 1 clear action button (if applicable).
  3. `Error`: Human-readable error message (no raw stack traces) + a clear "Retry" button.
  4. `Success/Data`: The populated primary content.
- **Safe Touch Targets:** Every interactive button or icon on mobile must have a minimum touch target area of `48x48dp` (even if the visual icon inside is `24x24dp`).
- **Immediate Feedback:** Every user interaction (tapping, saving, deleting) must trigger instant visual feedback (button loading state, clean Toast/Snackbar).

## 5. Pre-Output Self-Correction Checklist
Before outputting your UI code, review and fix the following:
- Are there too many horizontal or vertical divider lines cluttering the screen? (If yes, remove the dividers and use whitespace instead).
- Are there more than 2 vibrant/accent colors competing for attention at once? (If yes, tone them down to neutral grays).
- Is any text touching the edges of a card or screen? (Ensure at least `16px` internal padding).
