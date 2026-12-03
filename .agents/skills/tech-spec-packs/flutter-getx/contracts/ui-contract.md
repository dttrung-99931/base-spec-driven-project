# UI Contract

Normative UI rules for this Flutter + GetX stack. Visual principles: pack skill
`clean-ui-ux`. Widget conventions: project README after plug-in.

## Must

1. **Shared widgets first:** Prefer `lib/shared/widgets` (`AppButton`, forms, …). Use the `shadcn-ui-flutter` pack skill only when adding a missing base widget.
2. **Localization:** Every displayed string has keys in both `en.dart` and `vi.dart`. Check layout in both languages.
3. **Four UI states** for data-driven screens/components: Loading (prefer skeleton), Empty (brief message + one action if applicable), Error (human message + Retry), Success/Data.
4. **One primary CTA** per screen/modal/form; secondary actions use outlined / ghost / text styles.
5. **Touch targets:** Interactive controls ≥ 48×48 dp.
6. **Spacing:** Multiples of 4/8; section gaps 24–32; within-group 8–16; ≥ 16 internal padding on cards/screens.
7. **Theme tokens only:** Prefer theme / design tokens — avoid one-off brand hardcodes when a token exists.
8. **Responsive:** Use existing `responsive_framework` breakpoints; custom multi-breakpoint layouts go through `lib/shared/widgets/adaptive_layout.dart`.
9. **Overflow:** At least one long-name / long-label case on touched screens; no yellow/black overflow stripes.
10. **Immediate feedback:** Taps that save/delete/start show loading or snackbar/toast feedback.

## Must not

- Invent a dialog for create UX when sibling types use inline create.
- Assume every surface that shows an item has the same controls.
- Fix a named widget/file by only editing a sibling view that shares the feature name.
