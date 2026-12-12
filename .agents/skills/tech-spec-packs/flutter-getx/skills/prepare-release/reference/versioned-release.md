# Versioned release (`prepare_release <version>`)

Detailed procedure behind [SKILL.md](../SKILL.md) → "Option: `<version>`". Based on how v2.0.0 was prepared. Every **GATE** is a hard stop: finish the stage, report, and wait for the user before the next one.

Inputs: `<version>` such as `v2.1.0` (a leading `v` is optional; a `+build` suffix is allowed), optional `--from <tag>` to override the previous tag, optional `app_store`.

## 0. Resolve the two versions

`<version>` may already be tagged or not (still being prepared). Compare the previous release tag against `<version>`:

```bash
NEW=v2.1.0
if git rev-parse -q --verify "refs/tags/$NEW" >/dev/null; then
  NEW_REF=$NEW
  PREV=$(git tag --sort=v:refname | grep -x -B1 "$NEW" | head -1)   # tag just before $NEW
else
  NEW_REF=HEAD
  PREV=$(git tag --sort=-v:refname | head -1)                       # latest tag
fi
```

- `PREV` empty or equal to `$NEW` → no earlier tag: treat as a first release (full feature flow, no diff).
- Warn if `pubspec.yaml` `version:` at `$NEW_REF` does not match `<version>`; do not edit it.
- Tags can carry a build number (`v1.1.0+4`); sort with `--sort=v:refname`, never alphabetically.

## 1. Find what changed (read-only)

Start from the spec change-logs, which are append-only (`specs/features/<feature>/change-log.json`, `entries[]` with `type` = `feature-impl` | `update` | `bugfix`, `title`, `description`, `spec_impact`):

```bash
git diff --stat "$PREV" "$NEW_REF" -- 'specs/features/*/change-log.json'
git diff "$PREV" "$NEW_REF" -- 'specs/features/*/change-log.json'   # the new entries
git diff --name-status "$PREV" "$NEW_REF" -- specs/plans            # plans added since PREV
git log --oneline "$PREV..$NEW_REF"
```

- If a feature's change-log did not exist at `PREV`, `git show "$PREV:<path>"` fails: treat all its entries as new.
- Read new plan `SPEC.md` files only when a change-log line is unclear about what the user sees.
- Only changes a user can see or do matter for the listing. Ignore tests, refactors, tooling.

Produce a **change summary** table: feature → entry type → one-line user-visible effect → affects (description / screenshots / both / neither).

### Classify the release

| Class | When | What to do |
| --- | --- | --- |
| **Fix release** | Only `bugfix` entries, or `update` entries with no new or changed screen, flow, wording or setting | Update `release/app-description.md` (What's new, plus any sentence made wrong). **Finish.** No screenshots, graphics or demo data. |
| **Feature release** | Any `feature-impl`, or an `update` that adds/changes a screen, flow, label, setting or visual identity the store shots show | Full flow below. |

Borderline: say which class you picked and why, and let the user override at the first gate. Never recapture screenshots for a fix release unprompted.

## 2. Plan (GATE 1: approve the plan)

Use plan mode if available; otherwise write the plan to the project's plan location. Content:

1. Versions compared (`PREV` → `NEW_REF`), the change summary, the class and the reason.
2. **Description changes** (EN + VI): short/full text, What's new bullets, written from the change summary. Every What's new line must trace to a change-log entry.
3. **Demo data changes**: only for changed features. Name the demo goal/entities that change, what stays, and why. If the story can stay the same and only new screens are added, say so.
4. **Shot list delta**: for each store shot: keep / replace / add / remove (with the screen and state it shows). Keep the total within the store limit (Play: 8). If shared UI changed (navigation, theme, header), say that every shot must be recaptured; otherwise keep unaffected shots.
5. Code that will change (seed data, beats, journey/unit tests) and the capture device.
6. The later stages and their gates, so the user knows what comes next.

Do not edit anything before the user approves. **STOP.**

## 3. Description + demo data (GATE 2: review demo data)

After approval:

1. Update `release/app-description.md` (EN + VI, parallel). Check: short descriptions ≤ 80 chars, no wording about removed features, both locales have the same sections.
2. If the class is a feature release: update the human demo-data inventory `release/demo-data.md` (the labels, per-shot state, EN | VI) for the changed features only.
3. Report both and **STOP**: the user reviews the demo data and description. Adjust until they approve. Do not touch Dart code yet.

## 4. Screenshot code, capture, check (GATE 3: review raw screenshots)

After the demo data is approved:

1. Update the project's screenshot code to match `release/demo-data.md` (in this repo: `lib/dev/release_demo_data.dart`, `release_demo_seed.dart`, `release_screenshot_beats.dart`, then `integration_test/release_screenshot_journey_test.dart` and `test/dev/release_demo_seed_test.dart`; the entry points are in `release/README.md`). Do not edit product code to make a screenshot look right.
2. Verify without a device first (unit test + `fvm flutter analyze`), then the journey test on the emulator.
3. Capture every changed shot × every locale with `flutter screenshot` (not Mobile MCP). Name files `NN-feature-name.png`; the number is the store order. Keep `release/README.md` and `release/demo-data.md` in sync with the beat list and numbering.
4. **Read every PNG** before reporting: overflow, truncated labels, stray keyboard, tour overlays, mixed languages, stale clock/date, confetti or dialogs covering the point of the shot. Re-tune framing (zoom, scroll, hour height, which frame of an animation) and re-shoot until clean.
5. Delete obsolete raw files by literal path. Never delete with a loop over shell variables.
6. Report and **STOP**: the user reviews and asks for adjustments. Repeat 3–5 for each adjustment.

Cosmetic problems that need a product change (not a framing change) are not fixed here. List them in the project's concern list (this repo: `specs/todo-concerns.md`) and tell the user.

## 5. Framed screenshots (GATE 4: review captions, then images)

When the user says to continue (or "gen graphic screenshots"):

1. Write `release/captions.json`: one entry per final raw shot, EN + VI. Keep `frame` from the previous release unless the user wants to compare frames (then use the frame-preview flow in SKILL.md). Show the full JSON content to the user and **STOP** if they have not approved it yet.
   - Copy rules: title about ≤ 22 chars and subtitle about ≤ 42 chars stay on one line at the frame's sizes; longer text wraps to two lines, which is acceptable only if the phone is not crowded. The VI copy may be the user's own; mirror its meaning in EN rather than rewrite it.
   - Wording must not promise what the UI does not do (for example "automatic" if the user confirms the value).
2. Generate (`scripts/generate-graphics.mjs`, see SKILL.md). **Read every output PNG**: wrapping, clipping, squeezed or stretched screenshots, bottom bars cut off.
3. After the new set passes, delete the obsolete framed files by literal path.
4. Report and **STOP**: the user reviews.

## 6. Feature graphic (GATE 5: review)

When the user says to continue (or "gen feature graphic"):

1. Update `release/feature-graphic-config.json` (back / main phone shots, headline, sub, chips, optional `logo` path). Show the content and **STOP** for approval if not yet approved.
2. Generate (`scripts/generate-feature-graphic.mjs`). Read both PNGs and check size (1024×500) and no alpha (`sips -g pixelWidth -g pixelHeight -g hasAlpha`). Check headline wrapping, chip layout, logo, and that the phones are legible.
3. Remove stray `*.opaque.png` temp files the script may leave. Report and **STOP**.

## 7. Wrap-up

Final message: what changed in each locale, anything left open (listed in the concern list), and what the user still has to do (bump `pubspec.yaml` if not done, upload to Play Console). Do not commit unless the user asks.

## Rules that apply to every stage

- Both locales (EN + VI, or the project's locales) for every asset.
- Edit only `release/`, the screenshot code listed above, and the concern list. Skill files only if the skill itself is the task.
- One stage per turn. A user message such as "ok" or "continue" releases exactly the next stage.
- If the diff shows no user-visible change at all, say so and stop: there is nothing to release in the listing.
