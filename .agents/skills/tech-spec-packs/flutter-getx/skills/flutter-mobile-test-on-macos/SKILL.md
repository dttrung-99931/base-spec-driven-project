---
name: flutter-mobile-test-on-macos
description: >
  Check this app's mobile layout without an emulator: run an integration test on
  the macOS app at phone size (420x820) and render the app to a PNG. Use when a
  desktop UI change may affect mobile (or the reverse), when a task needs the
  mobile layout or a mobile screenshot but no emulator or device is online, or
  from /autowork and /test-proof as the no-device backup. Layout and flow only:
  not touch gestures, safe areas, keyboard insets or Android behavior.
---

# Flutter mobile test on the macOS app

An emulator or device is always preferred. This is the backup when none is online, and a cheap way to check the mobile layout after a desktop change (see rule `ui-cross-layout-regression`).

## How

Helper: `integration_test/support/mobile_render_capture.dart` (shipped in this pack's `base-project/`).

1. In the test, call `pumpMobileApp(tester)`. It sets the view to 420×820 (mobile is below the app's mobile breakpoint; check `ResponsiveBreakpoints` in `lib/app.dart`) and pumps the whole app inside a `RepaintBoundary`. Seed data first as the other integration tests do (`prepareIntegrationServices` and the other helpers in `test/shared/widget_test_app.dart`).
2. Assert the mobile layout and walk the flow (taps, scrolls, overflow). A layout exception fails the test.
3. Screenshot: `saveRenderPng(tester, key, '<name>')` renders the app's render tree to a PNG with real fonts and prints `RENDER_PNG <path>`. Copy that file to `artifacts/proofs/<group>/<task>/NN-<name>.png` and Read it.
4. Run (sandbox disabled, see the run-time limits rule): `fvm flutter test integration_test/<file>.dart -d macos`. No extra permission is needed.

## Why it works this way

- `tester.view.physicalSize` changes what the framework sees, so the app switches layout, but the real macOS window is not redrawn: a window capture (`flutter-screenshot`) shows "Test starting...". Capture the render tree instead.
- `binding.takeScreenshot` is not implemented on macOS (`MissingPluginException`).
- The sandboxed macOS app can only write inside its container (`~/Library/Containers/<bundle id>/Data/tmp/`), so the helper writes there and the PNG is copied out from the shell.
- Resizing the real window with `osascript` needs Accessibility permission for the app that runs the shell. Do not rely on it.

## Label and limits

Label the proof "mobile layout on macOS (backup, no emulator)". It is a render of the Flutter UI: no status bar, safe areas or native keyboard, and it does not cover touch gestures or Android behavior. A task that depends on those stays `blocked: no device`.

## Verified

(Verified in the source product app; the pack copy only has its package import changed to `flutter_getx_base` and was not compiled here.)

- Size override gives width 420 and the mobile layout (bottom navigation); control run gives desktop at 1600.
- Render to PNG at 420×820 shows real fonts and icons. Only the first screen was captured; dialogs and pushed routes were not tried.
