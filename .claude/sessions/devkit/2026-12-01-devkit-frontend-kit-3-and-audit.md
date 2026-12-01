---
session: 'Devkit: frontend SvelteKit 3 and audit'
type: feature
status: pending
opened: '2026-12-01'
issues: [220]
depends_on:
  - 2026-12-01-devkit-deploy-baseline-and-versioning.md
---

# Session: Devkit: frontend SvelteKit 3 and audit (PENDING)

## Problem

The frontend half of #220 (split off by Jason, 2026-12-01). Drift VERSIONS is BEHIND on five npm floors: svelte 5.56.10 (floor 5.57.1), @sveltejs/kit 2.70.3 (3.1.1), vite 5.4.21 (8.3.3), devalue 5.9.1 (5.9.3), source-map-js 1.2.1 (1.2.2). `devkit/versions/audit.sh --repo legal` names 8 high or critical npm advisories (kit, vite, cross-spawn, brace-expansion, devalue, js-yaml, source-map-js, ws). Kit 3.1.1 is the floor because GHSA-3r8g affects every Kit 2.x from 2.42; Kit 3 needs Vite 8, Svelte 5.57 and TypeScript 6. The backend half is done (`2026-12-01-devkit-deploy-baseline-and-versioning.md`).

## Todo

- ⬜ Build: Kit 3, Vite 8, Svelte 5.57, TypeScript 6 and the Svelte/Vite plugins in `frontend/package.json`; `npm install`
- ⬜ Build: fix what the majors break (Kit 3 migration notes; `hooks.client.ts` takes `HandleClientError` from `@sveltejs/kit/hooks` as the hub does; `vite.config.ts`, `svelte.config.js`, `tsconfig.json`)
- ⬜ Build: `npm audit fix` for the remaining advisories
- ⬜ Test: `npm run check` 0 errors, `npm test`, `npm run build`
- ⬜ Verify in dev: `npm run dev` on :5175 loads the admin pages against the backend
- ⬜ Verify: `drift.sh --repo legal` VERSIONS PASS; `audit.sh --repo legal` no high or critical
- ⬜ Close: #220 closed with the commits, on Jason's go

## Dependencies

- ✅ `2026-12-01-devkit-deploy-baseline-and-versioning.md` (toolchain pinned, Node 26)
