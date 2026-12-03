# Domain Invariants (stack-level)

Stack-level rules for Flutter + GetX apps on this pack. Product-specific
invariants belong in living feature SPECs after plug-in — do not invent them here.

1. **Local-first persistence:** Feature/config writes go through abstract services into Hive (or a future sync-backed impl). Controllers do not open boxes directly.
2. **Either at the service edge:** Services return `Either<AppError, T>`; controllers map failures via `BaseController.handleServiceResult` / defaults.
3. **Identity + sync seam:** Persisted entities keep `id`, `updatedAt`, and `isDirty` (or equivalent) where the box already stores them. Do not strip that seam casually.
4. **Rx list mutation:** When awaiting inside a loop over a live `RxList` / list that other code can mutate, iterate a snapshot (`List.of(...)`). When filtering an `RxList`/`RxSet` into itself via `assignAll`, snapshot first.
5. **Persist reload vs in-memory fields:** If a listener reloads list state from the store on every write, snapshot in-memory-only fields before `await` persist and write them through explicitly.
6. **Shared handler scope:** Before changing a shared save/update/handler, list every caller and confirm the change is correct for each; otherwise scope the change to one path.
7. **Authorization / multi-user:** TODO(human) — pack base is single-user local-first; revisit if accounts / sync land.

Flag product gaps with `TODO(human)` rather than inventing product rules in this file.
