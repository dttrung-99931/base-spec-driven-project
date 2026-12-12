---
description: Naming, comments, and generic change-handler conventions.
alwaysApply: false
---

# Code style

- Don't abbreviate names unless they are very long: `testDrive`, not `td`.
- Comment only when needed; brief and meaningful. For non-obvious code: one short line on what it is used for, then explain why it works that way. The function name already says what it does.
- Prefer one generic change handler over many per-field ones. Example: one `onDiscountChange(discount)` instead of `onDiscountApplied(name, isApplied)` plus `onDiscountValueChange(name, value)`. Applies to hooks, reducers, DTOs and APIs, not only state.
