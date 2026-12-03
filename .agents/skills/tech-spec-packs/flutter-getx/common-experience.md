# Common experience (whole app)

Cross-cutting lessons — reusable across features on this stack. Feature-local notes stay in
`specs/features/<name>/experience.md`.

Add one only if it would likely prevent the same mistake again. One or two lines: a
**behavior** rule, then a brief `Ex:` of the mistake that led to the lesson. Prefer extending
an existing note. Prefer a portable abstract rule when it still carries enough guidance;
keep the rule specific when abstraction would drop the info needed to avoid the mistake.
`Ex:` stays concrete either way.

- When fixing one reported issue, also check how the change affects related behavior — don’t stop at the symptom. Ex: made siblings match by changing child alignment and didn’t check parent containment until a screenshot showed children outside the parent.
- Don’t remove a deliberate layout rule to silence a drag/preview glitch — keep the rule and align the preview with it. Ex: dropped a nest-under-parent rule to avoid release snap-back, and children painted as a stair again.
- Safe extract for reuse: extract the shared widget first, re-test the **source** screen until green, then wire the consumer. Ex: extract a shared card from surface A and keep A’s tests green before surface B adopts it.
- Changing one behavior can silently break another path when both share code — before editing a shared function/handler, list every caller and confirm the change is correct for each; if not, scope it to the one path. Ex: added “clear the form” to a shared save(); Submit works, but Save Draft reuses save() and wipes the form while the user is still editing.
- Prefer widget/controller APIs over hunting UI when overlays or tab changes hide the target. Ex: after deactivate the card leaves the Active tab and toasts block taps — flush toasts, then use setActive/delete APIs.
- Don’t assume every surface that shows an item has the same controls. Ex: one surface shows the name; Done lives on another chrome for the same item.
- If a listener reloads list state from the store on every write, snapshot in-memory-only fields before await persist and write them through explicitly. Ex: shifted offsets in memory were wiped when updateItem refreshed the list from the store.
- When an async loop awaits while iterating a live list that other code can mutate, iterate a snapshot. Ex: `for (final item in itemsRx) { await … }` threw concurrent modification; use `List.of(itemsRx)`.
- When filtering an RxSet/RxList into itself via assignAll, snapshot first — assignAll clears before iterating a lazy where. Ex: `expandedIdsRx.assignAll(expandedIdsRx.where(valid.contains))` wiped every expand id after persist reload.
- Integration tests that call a controller “report size/measure” helper can pass while the real screen never measures — assert after natural pump/layout only. Ex: forcing `reportViewportHeight(500)` hid that init zoom never ran from the scroll/LayoutBuilder path.
- Integration tests for a user-visible behavior must assert both painted UI and persisted model — model-only green can hide a broken UI. Ex: IT checked model fields after release while the on-screen bar snapped back.
- Progress-style `a / b` labels usually mean completed-or-elapsed over total — do not invent `total / remaining` for the same chrome. Ex: meta was wired as total/remaining and read as double the same duration when nothing was done.
- Do not cover a multi-step user journey with only isolated one-action ITs — use one primary journey (complex fixture + mid-journey mutations + exit) plus side variants and an intercept handoff check. Ex: thin one-action ITs missed the real multi-screen create → confirm → destination match path.
- Shared wash/tint colors belong in shared color tokens (and tests assert that token), not a painter-local static or duplicated hex. Ex: a fill lived as a painter static plus a hard-coded IT `Color(0x…)`.
- Width-gated chrome tests must use items whose painted width tracks zoom — short bars with a min readable floor never enter the narrow chrome band. Ex: a timed bar stayed above the min width so edit chrome never hid.
- A `FittedBox` beside an `Expanded` in a `Row` only scales if it is itself flex-bounded (`Flexible`); otherwise it takes intrinsic width and overflows. Ex: menu-only actions on a tight duration row overflowed until wrapped in `Flexible` + `FittedBox`.
- Meta gates that use a height floor must include the compact child row height — a root-only threshold hides duration/description on nested bars. Ex: `showMeta = height >= 52` while children were shorter than the gate.
- When using `FittedBox`/scale-down to pack content, check the final on-screen size stays readable — too-tight height/width makes type illegibly small. Ex: nested rows scaled name+desc+duration to unreadable until row height and type grew.
- A “reset on return to home” behavior must live on every entry path (tab API, app-bar back, bottom nav), not only the one chrome handler you noticed — and must include the full action (e.g. scroll), not only model fields. Ex: return focused date/path but left a keep-alive scroll view away from the target.
- Locale date chrome must go through shared format helpers — hard-coded `DateFormat('M/d/…')` / intl `d/M` will ignore product locale rules. Ex: headers stayed US-style while list ranges used unpadded intl.
- For app language after GetX `updateLocale`, prefer `Get.locale` (and key/rebuild paint) over `Localizations.localeOf` alone — Material localizations can still report en while strings are already vi. Ex: axis kept painting English weekday chips under vi until it read `Get.locale` + `ValueKey` on language.
- Storage date keys (`yyyy-MM-dd` / `dateKey`) are not display strings — picker/input labels must use locale short-date helpers. Ex: labels/ranges were localized but form fields still painted ISO dates.
- Segmented / pass-through paint must not force a different title chrome than the unsplit card — reuse the same compact/font helpers for head and continuation. Ex: a split flag ORed into compact so spanning headers looked like ultra-short cards.
- Shared item-name typography across sibling surfaces should live in one token/helper; otherwise modes drift. Ex: sibling surfaces had separate hard-coded name sizes until a shared style helper.
- Compact/dense chrome may shrink padding and icons, but not the shared title size — keep the canonical name token. Ex: compact/dense was passed into the name style helper and short cards showed a smaller title than the draft-canonical size.
