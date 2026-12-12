---
name: ui-design
description: >
  flutter-getx implementation of /ui-design: the Flutter design sandbox at
  lib/design/, its run and overflow-gate commands, rules, and how a feature's
  screens move into lib/features/. Load with the workflow skill
  .agents/skills/ui-design when the user invokes /ui-design on this stack.
---

# ui-design on flutter-getx

The workflow (inputs, process, `design-notes.md` format, `update-prd`) is in [.agents/skills/ui-design/SKILL.md](../../../../ui-design/SKILL.md). This file is the Flutter part: where the sandbox lives, how to run it, and how to port it. For visual quality, also load `clean-ui-ux`; for shared shadcn-style widgets, `shadcn-ui-flutter`.

## Sandbox

`lib/design/` in the app (the stack decides this path; the harness docs stay in the repo's root `design/`).

```
lib/design/
  main.dart                  # DesignApp: GetMaterialApp + AppColors theme (no App, no Hive, no GlobalBinding)
  design_home_screen.dart    # placeholder home
  <feature>/
    design-notes.md          # notes for /ui-design (see workflow skill)
    <screen>.dart, widgets/  # mock data inside the feature folder
test/design/
  design_shell_overflow_test.dart   # overflow gate
```

## Commands

```sh
fvm flutter run -t lib/design/main.dart -d <device-id>      # run the sandbox
fvm flutter test test/design/design_shell_overflow_test.dart # overflow gate; run after each UI change
```

Do not rely on screenshots alone for overflow. A failing gate means the widget is not done.

Run target: check designs on an **Android emulator / iOS simulator by default** (mobile layout, fonts and touch match the real app). Use a device already online; if none is, say so rather than falling back silently. Flutter web is a fallback only when the user asks or no device exists, because its rendering and input differ. Drive and screenshot the emulator with Mobile MCP.

## Rules

1. Mock data only, inside the design folder. No Hive, no services, no controllers.
2. Use the shared atoms the app already has (shadcn_ui and the app's shared widgets). Do not copy them into `lib/design/`.
3. Labels: use the PRD/SPEC wording. Hard-coded English mock strings must have en / vi keys when ported.
4. Show every state the feature needs (loading, empty, error, populated).
5. Each screen file names its source (PRD/SPEC section) and the AC ids it covers in a top comment.
6. Web debug note: the first read of a large icon library (e.g. `LucideIcons`) can overflow the JS stack when it happens inside the first build. Touch it once in `main()` before `runApp`, as the planner sandbox does.

## Porting into the app

1. Keep the widget API (or move the file to `lib/features/<feature>/screens/widgets/`).
2. Pass real model fields instead of mock types.
3. Add en / vi keys for hard-coded strings.
4. Wire selection into the feature's controller instead of local `setState`.
5. Resolve each PRD/SPEC impact entry in `design-notes.md` first.

## Other stacks

Other packs use their own path (for example React: a `design/` project at the repo root).
