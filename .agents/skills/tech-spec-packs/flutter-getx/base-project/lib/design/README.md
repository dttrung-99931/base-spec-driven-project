# Design sandbox

Standalone UI experiments with mock data. Not product code: no Hive, no product `App`, no controllers, no routes.

Workflow: the `/ui-design` skill (`.agents/skills/ui-design/`). Flutter rules: the pack's `skills/ui-design/`.

## Layout

| Path | Role |
| --- | --- |
| `main.dart` | Design entrypoint (`GetMaterialApp` + `AppColors` theme, `AppTranslation`) |
| `design_home_screen.dart` | Placeholder home; replace with feature screens |
| `<feature>/` | One folder per feature (slug), holding its screens, widgets, and `design-notes.md` |

## Run

```sh
fvm flutter run -t lib/design/main.dart -d <device-id>
```

Check designs on an Android emulator or iOS simulator by default. Flutter web is a fallback only (see `flutter-web-drive`).

## Overflow gate (agents)

After any design UI change:

```sh
fvm flutter test test/design/design_shell_overflow_test.dart
```

Do not mark a design change done while this fails. Overflows show as `A RenderFlex overflowed by …`; check with the test, not screenshots alone.

## Porting into the app

Widgets are presentational (labels, colors, callbacks). Keep the widget API or move the file into `lib/features/<feature>/...`; pass real models instead of mock types; add l10n keys for hard-coded strings; wire selection into the feature's controller. Do not import design mock data from feature code.
