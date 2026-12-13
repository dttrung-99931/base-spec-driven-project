# UI Contract

Normative UI rules for the Vite React SPA (`apps/web`) and `@repo/ui`.

## Must

1. **Feature folders:** One feature folder per domain capability under `apps/web/src/features/<name>/`. Keep pages thin.
2. **Shared atoms first:** Prefer `@repo/ui` (`make add-comp name=<component>` from repo root). Do not duplicate atoms in the app.
3. **Types / schemas:** Forms and API shapes use `@repo/validation-schemas` / `@repo/api-types`. Do not re-declare public REST shapes inline.
4. **Services:** Every feature service uses `*.service.ts` (interface + exported singleton) + `*.service.impl.ts`. Hooks depend on the interface singleton.
5. **Four UI states** for data-driven screens: Loading, Empty, Error (human message + retry when useful), Success/Data.
6. **User-facing errors:** toasts (or equivalent) — never `console.log` in app code.
7. **Auth / routing:** TanStack Router guards for authenticated vs guest routes; role redirects stay consistent with login response.
8. **React instance:** keep Vite `resolve.dedupe` for `react` / `react-dom` so `@repo/ui` shares one React.
9. **Env:** axios `baseURL` from `VITE_API_URL` (default `/api`); local Vite proxies `/api` to the gateway.

## Must not

- Import `@repo/contracts` or `@repo/nest-dto` from the web app.
- Call domain services directly — FE talks only to the gateway over REST.
- Put business rules that belong in hooks/services inside presentational components.
