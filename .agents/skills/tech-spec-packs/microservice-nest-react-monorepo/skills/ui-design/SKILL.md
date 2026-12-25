---
name: ui-design
description: >
  microservice-nest-react-monorepo implementation of /ui-design: the React + Vite + Tailwind design
  workspace at design/, its rules, commands, and how a feature's screens move
  into a web app. Load with the workflow skill .agents/skills/ui-design when
  the user invokes /ui-design on this stack.
---

# ui-design on microservice-nest-react-monorepo

The workflow (inputs, process, `design-notes.md` format, `update-prd`) is in [.agents/skills/ui-design/SKILL.md](../../../../ui-design/SKILL.md). This file is only the stack part: where the workspace is, what it is built from, and how to run it. For visual quality, also load [frontend-design](../frontend-design/SKILL.md).

## Workspace

`design/` at the repo root is a Turborepo monorepo with its own pnpm workspace. The root holds no app; each design app lives in `design/apps/<app>/` (see [design/README.md](../../../../../../design/README.md)). The shell ships in this pack's `base-project/design/`, with a starter app at `apps/web/`.

```
design/
  package.json, turbo.json, pnpm-workspace.yaml   # root: turbo only, no app code
  apps/<app>/                # one design app per storefront or admin (port per app; starter `web` is 5180)
    index.html, vite.config.ts, tsconfig.json, package.json
    src/
      App.tsx                # app gallery shell; lists feature screens
      main.tsx, index.css
      features/<feature>/
        design-notes.md            # the notes file for /ui-design
        <Screen>.tsx (+ parts.tsx) # feature-local helpers are fine
```

- Standalone React 19 + Vite + Tailwind 4 apps. `@packages/ui` is a `file:../../../packages/ui` dependency (from `design/apps/<app>/`).
- Outside the repo workspace: `design/` has its own `pnpm-workspace.yaml` (`apps/*`) and `turbo.json`, so the repo's root `pnpm dev`, turbo, and `scripts/verify.sh` do not run it. The root ESLint config ignores `design/**`.

## Run

```bash
cd design
pnpm install                              # one lockfile for the whole folder
pnpm dev                                  # every app through turbo (from the repo root: pnpm design)
pnpm build                                # typecheck + production build for every app
pnpm --filter web-design dev              # one app (starter: http://localhost:5180)
```

Give each new app its own port in its `vite.config.ts`, and its own `name` in its `package.json`.

## Rules

1. Import atoms from `@packages/ui` (Button, Card, Badge, Input, Table, Switch, …). Do not add local tables, toggles, or buttons.
2. Tailwind utilities; merge classes with `cn` from `@packages/ui`. Use theme colors where they exist (`primary` is `#07aea3`). `src/index.css` imports `@packages/ui/global.css`.
3. Mock arrays inside the file. No gateway or service calls.
4. Each screen file names its source in a top comment, for example `specs/features/merchant/product-management/SPEC.md §3 Product form`, and the AC ids it covers.
5. Register each screen in `src/App.tsx`.
6. Missing atom: from the repo root run `make add-comp name=<component>` (shadcn into `packages/ui`), then add `export * from './<file>';` to the barrel `index.ts` in the folder that `aliases.ui` in `packages/ui/components.json` points to (`#components` → `packages/ui/src/components/` here; `#atoms` → `src/atoms/` in the pack's base-project). The command does not add it. After adding or changing an atom, in `design/` run `pnpm install` (the `file:` dependency is copied) and, in the app you are running, `pnpm dev --force` (clears Vite's pre-bundled cache; without it the page stays blank with a missing-export error). `packages/ui` has no build step.
7. A custom component built in a `design/apps/<app>/` moves to `packages/ui` only when a shipping app also needs it. That move is a human decision.

## Proof screenshots

Whether to save an image proof is decided by the workflow skill (first design of a screen: required; later simple adjustments: no file by default). When a proof is required:

1. Start the app's sandbox (`pnpm --filter <app-package-name> dev` in `design/`; the starter `web` is port 5180).
2. Capture each screen and state built or changed in this iteration with the Playwright MCP: open that app's URL (for example `http://localhost:5180`), select the feature screen in its gallery, then take a screenshot.
3. Save the PNGs as `artifacts/proofs/design_<feature>/NN-<screen>-<state>.png` and Read each one before reporting.

## Notes path

`design/apps/<app>/src/features/<feature>/design-notes.md` (for the starter app, `design/apps/web/src/features/<feature>/design-notes.md`). `<feature>` is the feature slug (the leaf folder of its `specs/features/` pack).

## Integration (into a web app)

Copy the feature folder to the real app's `apps/<app>/src/features/<feature>/` (the repo's app, not `design/apps/`), keep the `@packages/ui` imports as they are (the app depends on it with `workspace:*`), and resolve each PRD/SPEC impact entry in `design-notes.md` first. If the app lacks an atom the design added, add it there too.

## Other stacks

Another pack puts the workspace where its stack expects it (for example Flutter: a `lib/design/` folder). Only this section's paths and commands are specific to this pack.
