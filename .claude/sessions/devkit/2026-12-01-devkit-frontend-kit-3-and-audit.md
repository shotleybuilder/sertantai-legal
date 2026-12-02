---
session: 'Devkit: frontend SvelteKit 3 and audit'
type: feature
status: active
opened: '2026-12-01'
plan: .claude/plans/devkit-frontend-kit-3-and-audit.md
issues: [220]
depends_on:
  - 2026-12-01-devkit-deploy-baseline-and-versioning.md
---

# Session: Devkit: frontend SvelteKit 3 and audit (ACTIVE)

## Problem

The frontend half of #220 (split off by Jason, 2026-12-01). Drift VERSIONS is BEHIND on five npm floors: svelte 5.56.10 (floor 5.57.1), @sveltejs/kit 2.70.3 (3.1.1), vite 5.4.21 (8.3.3), devalue 5.9.1 (5.9.3), source-map-js 1.2.1 (1.2.2). `devkit/versions/audit.sh --repo legal` names 8 high or critical npm advisories (kit, vite, cross-spawn, brace-expansion, devalue, js-yaml, source-map-js, ws). Kit 3.1.1 is the floor because GHSA-3r8g affects every Kit 2.x from 2.42; Kit 3 needs Vite 8, Svelte 5.57 and TypeScript 6. The backend half is done (`2026-12-01-devkit-deploy-baseline-and-versioning.md`).

## Todo

Plan: `.claude/plans/devkit-frontend-kit-3-and-audit.md`, approved 2026-12-02 (the hub's ebf3271 is the pattern; hub#44's Node 26.14.0 added).

- ✅ Build: resume the session doc (active, with this plan, hub#44 added); `.tool-versions` nodejs 26.14.0; commit
- ✅ Build: `package.json` majors as the hub's ebf3271; regenerate the lockfile
- ✅ Build: Kit 3 config into `vite.config.ts`; Tailwind through `@tailwindcss/vite`; `hooks.client.ts` import; remove `svelte.config.js` and `postcss.config.js`
- ✅ Build: fix what `npm run check`, tests, lint and format report
- ✅ Build: `npm audit fix` for remaining advisories
- ✅ Test: check, test:run, build, lint, format:check; commit the code
- ✅ Verify: dev server on :5175 serves the admin pages against the backend; `drift.sh`, `audit.sh`
- ⬜ Close: session doc; push and #220 closed with a comment, on Jason's go

## Pass rule (fixed)

1. `npm run check` 0 errors.
2. `npm run test:run` all pass, same count (137; assertions unchanged).
3. `npm run build` succeeds, `build/index.html` the fallback.
4. `npm run lint` and `npm run format:check` clean.
5. Dev: :5175 serves `/`, `/admin`, `/admin/scrape`, `/admin/graph` (200) against the backend on :4003, no console errors.
6. `drift.sh --repo legal` VERSIONS PASS (npm floors, Node 26.14.0); `audit.sh --repo legal` no high or critical.
7. Commit hooks pass; no `--no-verify`.

**The stop:** a shotleybuilder grid package breaks under Kit 3 or Vite 8 needing that package changed; an advisory needing `npm audit fix --force`; still red after ~2 hours.

## Baseline (before, 2026-12-02)

- Tests 137 passed (9 files); `npm run check` 0 errors, 4 warnings; format clean; lint 1 error (`__APP_VERSION__` not defined, `src/lib/errorTracking/index.ts:115`: the build-time define, no eslint global), 27 warnings.

## Dependencies

- ✅ `2026-12-01-devkit-deploy-baseline-and-versioning.md` (toolchain pinned, Node 26)

## Results

- **Node (bd4e5240):** `.tool-versions` nodejs 26.14.0, the hub master's byte for byte (hub#44); Dockerfiles say `node:26-alpine`, unchanged.
- **Frontend (56ddae0f):** Kit 3.4.1, Vite 8.4.1, Svelte 5.59.2, vite-plugin-svelte 7.3.2, adapter-static 4, TypeScript 6.0.3, vitest 5.1.2, Tailwind via `@tailwindcss/vite`. The Kit 3 changes, as the hub's ebf3271: config into `sveltekit()` (svelte.config.js gone; its node_modules `onwarn` filter dropped, plugin 7 logs those at debug); postcss.config.js gone; `$app/environment` → `$app/env` (10 files and the test mock), `$app/stores` → `$app/state` (2), goto `noScroll` → `reset: false`, `replaceState` → `replace`; `HandleClientError` from `@sveltejs/kit/hooks`; the grid kit's `./styles` declared (`src/vendor.d.ts`, TypeScript 6 checks side-effect imports); eslint knows `__APP_VERSION__`. prettier-plugin-svelte 4.2 rewrapped 21 files: whitespace only (each file compared with all whitespace removed: only the 13 deliberately edited differ).
- **Checks:** `npm run check` 0 errors, 4 warnings (as before); 137 tests pass (as before); lint 0 errors (1 before), 27 warnings; format clean; build writes `build/index.html`.
- **Dev:** backend :4003 `/health` 200; Vite :5175 serves `/`, `/admin`, `/admin/scrape`, `/admin/graph`, `/admin/lat`, `/admin/lrt`, `/admin/zenoh`, `/admin/sync`, `/auth/callback` (200) and compiles all 62 route and lib modules (200). No browser tool in this session: console errors left to Jason's look.
- **Drift:** VERSIONS PASS (INDEX DRIFT is the pending index-master-update session). **Audit:** mix clean; npm 0 high/critical, 2 moderate (postcss-selector-parser via `@tailwindcss/typography`, build-time; the only fix is a `--force` downgrade, the plan's stop — left, as the hub did).

