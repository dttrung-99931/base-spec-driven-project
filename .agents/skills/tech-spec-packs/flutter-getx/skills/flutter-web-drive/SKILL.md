---
name: flutter-web-drive
description: >
  Run this repo's Flutter web app (or the design sandbox) in a browser and drive
  it with the Playwright MCP: enable Flutter's accessibility tree, find elements
  by snapshot ref, click tabs, type, press keys, scroll or drag, and capture
  screenshots. Use when asked to open the web app, press a tab or button, scroll
  a screen, or take a screenshot of a Flutter web screen.
---

# Flutter web drive

Flutter web draws to a canvas. Playwright can only act on the accessibility
tree that Flutter builds in the DOM, so every step below goes through it.

## 1. Start the app

Design sandbox (default for `/ui-design` work):

```sh
flutter run -t lib/design/main.dart -d web-server --web-port=8080 --web-hostname=127.0.0.1
```

Run it in the background and wait until `curl -s -o /dev/null -w "%{http_code}" http://127.0.0.1:8080/` returns 200.

Product app: same command without `-t lib/design/main.dart` (uses `lib/main.dart`).

## 2. Browser the MCP attaches to (optional, Brave)

Playwright MCP launches Google Chrome by default, which may not be installed.
To use Brave, start it with a DevTools port and a separate profile:

```sh
"/Applications/Brave Browser.app/Contents/MacOS/Brave Browser" --remote-debugging-port=9222 --user-data-dir=<scratch>/brave-debug-profile --no-first-run http://127.0.0.1:8080/
```

Check `http://127.0.0.1:9222/json/version` responds, then the MCP entry must use
`--cdp-endpoint http://127.0.0.1:9222`. This lives in the project's entry of
`~/.claude.json` (`projects[<repo>].mcpServers.playwright`), not in the repo.
After changing it, the user must run `/mcp` and reconnect `playwright`. The
running MCP process keeps its old args until then.

`flutter run -d chrome --web-browser-flag="--remote-debugging-port=..."` did not
work: Flutter waits on its own debug port and never connects.

## 3. Open the page and enable semantics

1. `browser_navigate` to `http://127.0.0.1:8080/`, then wait about 5 s.
2. Flutter keeps the tree hidden until the placeholder is activated. A normal
   click on "Enable accessibility" fails (element off-screen), so run:
   ```js
   () => { const p = document.querySelector('flt-semantics-placeholder'); if (p) { p.click(); return 'clicked'; } return 'no placeholder'; }
   ```
   via `browser_evaluate`, then wait about 2 s.

## 4. Find elements (snapshot refs)

`browser_snapshot` returns the accessibility tree as YAML. Interactive elements
carry `ref=eNN`, for example:

```
- button "Goals" [ref=e42]
- button "Overview" [ref=e41]
```

Refs belong to one snapshot. After any navigation or tab change, take a new
snapshot before using a ref. A snapshot is also saved under `.playwright-mcp/`
in the repo root, so `grep -n "Goals" .playwright-mcp/<file>.yml` finds refs.

Use the accessible name from the snapshot. Dart `Key`s are not in the DOM, so
they can't be used as selectors.

## 5. Act

- **Click / tap:** `browser_click` with `target` = ref (e.g. `e42`) and `element`
  = a human description ("Goals tab in bottom navigation"). Then wait about 2-3 s
  and re-snapshot.
- **Type:** click the field's ref first, then `browser_type` with the text
  (check the tool's schema when calling it).
- **Key press:** `browser_press_key` (e.g. `Escape`, `Enter`).
- **Hover:** `browser_hover` with a ref.
- **Scroll (not verified yet):** `browser_run_code_unsafe` with
  `page.mouse.move(x, y)` then `page.mouse.wheel(0, dy)`. In this session a
  wheel of 800 px and a drag on the Overview timeline both left the list at
  08:00, so scrolling is not confirmed. Find a list that scrolls before trusting
  this, and check with a screenshot that content moved.

Do not toggle real data (checkboxes, saves) unless the task asks for it.

## 6. Capture and verify

`browser_take_screenshot` with a `filename`. Files are written to the working
directory (the repo root), so move them afterwards: `artifacts/proofs/<feature>/`
for proofs, or delete scratch files. Read each PNG to confirm the screen
(tab selected in the bottom nav, expected content) before reporting it.

## Notes

- Earlier runs: the snapshot showed `Settings [active]` while Overview was shown.
  Trust the screenshot over the `[active]` marker.
- Report what was observed from each screenshot. Don't claim a screen is correct
  without reading the PNG.
