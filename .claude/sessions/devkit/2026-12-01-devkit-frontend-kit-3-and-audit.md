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
- ⬜ Build: `package.json` majors as the hub's ebf3271; regenerate the lockfile
- ⬜ Build: Kit 3 config into `vite.config.ts`; Tailwind through `@tailwindcss/vite`; `hooks.client.ts` import; remove `svelte.config.js` and `postcss.config.js`
- ⬜ Build: fix what `npm run check`, tests, lint and format report
- ⬜ Build: `npm audit fix` for remaining advisories
- ⬜ Test: check, test:run, build, lint, format:check; commit the code
- ⬜ Verify: dev server on :5175 serves the admin pages against the backend; `drift.sh`, `audit.sh`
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
