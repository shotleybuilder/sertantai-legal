# Plan: Devkit: frontend SvelteKit 3 and audit (legal), with the Node bump

**Type:** feature. **Session:** resume the pending `.claude/sessions/devkit/2026-12-01-devkit-frontend-kit-3-and-audit.md`. **Issues:** #220 (the frontend half; closes it) and hub#44 (Node 26.14.0, followed here). **Version:** none, because legal is `roadmap=none` and this is a fleet devkit change.

## Context

#220's backend half is done (pushed ce71d1c3). The drift check still shows legal's VERSIONS as BEHIND on five npm floors (`devkit/versions/floors.conf`):

| Package | Legal has | Floor |
|---|---|---|
| svelte | 5.56.10 | 5.57.1 |
| @sveltejs/kit | 2.70.3 | 3.1.1 |
| vite | 5.4.21 | 8.3.3 |
| devalue | 5.9.1 | 5.9.3 |
| source-map-js | 1.2.1 | 1.2.2 |

`audit.sh` names 8 high or critical npm advisories. Kit 3 needs Vite 8, Svelte 5.57, TypeScript 6 and vite-plugin-svelte 7.

Since then, the hub moved the fleet Node baseline to 26.14.0 (hub#44; the master `.tool-versions` on origin says `nodejs 26.14.0`). This machine runs 26.14.0, and legal still pins 26.13.1.

The hub's own frontend made this same upgrade in ebf3271. That is the pattern to follow. Legal's share is smaller:
- it already has svelte-query 6;
- it doesn't use `$app/stores` or `$app/environment`;
- it has 33 Svelte files and 9 test files.

## Approach (the hub's ebf3271, applied to legal)

- **`package.json`:**
  - `@sveltejs/kit ^3.4`, `vite ^8.4`, `svelte ^5.57.1` (or later), `@sveltejs/vite-plugin-svelte ^7.3`, `@sveltejs/adapter-static ^4`, `typescript ~6.0`;
  - `vitest`, `@vitest/ui` and `@vitest/coverage-v8 ^5` (Vite 8);
  - `svelte-check` latest, `@tailwindcss/vite`;
  - postcss, `@tailwindcss/postcss` and autoprefixer removed;
  - the lockfile regenerated (`rm package-lock.json node_modules`, then `npm install`).
- **Kit 3 config:** Kit 3 no longer reads `svelte.config.js`. Its content moves into `sveltekit({...})` in `vite.config.ts`:
  - preprocess;
  - adapter-static with legal's `fallback: 'index.html'`;
  - the `$lib` alias, since Kit 3 renamed it `#lib`;
  - legal's `onwarn` filter, which drops warnings from node_modules (Kit 3's place for it, as the hub's or the plugin's docs show).
  - `svelte.config.js` is deleted.
  - `tailwindcss()` (the Vite plugin) replaces postcss, and `postcss.config.js` is deleted.
- **`hooks.client.ts`:** `HandleClientError` is imported from `@sveltejs/kit/hooks`.
- **`vitest.config.ts`:** it keeps its aliases. It is updated only if vitest 5 or plugin 7 need it.
- **Fixes as `npm run check`, the tests and the build report them.** What the majors break:
  - prettier rewrapping (whitespace only);
  - any component-event test pattern;
  - TypeScript 6 strictness.
- **Then `npm audit fix`** for whatever remains. A `--force` (major) fix is a stop.
- **Node:**
  - `.tool-versions` becomes `nodejs 26.14.0`, a copy of the master byte for byte;
  - CI already reads `.tool-versions`;
  - the Dockerfiles say `node:26-alpine` (no patch number), so they stay unchanged.

## Scope

- **In:**
  - `frontend/package.json` and `package-lock.json`;
  - `frontend/vite.config.ts`, `svelte.config.js` (deleted), `postcss.config.js` (deleted), `vitest.config.ts`, `tsconfig.json` (if TypeScript 6 needs it), `eslint.config.js` (if it reads the svelte config);
  - `frontend/src/**` only where the majors force a change;
  - `.tool-versions`;
  - the session doc.
- **Out:**
  - the backend;
  - frontend behaviour or features;
  - moving pages to runes beyond what Kit 3 forces;
  - the GlitchTip DSN;
  - the e2e Playwright suite (`test:e2e`), unless it is already green to compare against.
- **Cross-repo:** none. Comment on hub#44 that legal follows, only if you ask.

## Pass rule (fixed)

1. `npm run check`: 0 errors.
2. `npm run test:run`: every test passes. The test count stays the same (assertions unchanged, only event wiring may change).
3. `npm run build` succeeds, with `build/index.html` as the fallback.
4. `npm run lint` and `npm run format:check` are clean.
5. In dev, `npm run dev` on :5175 serves the admin routes: `/`, `/admin`, `/admin/scrape` and `/admin/graph` return 200. The page loads against the backend on :4003 with no console errors (checked in the browser if available, otherwise by curl plus the build).
6. `drift.sh --repo legal` shows VERSIONS PASS, with the npm floors met and Node 26.14.0. `audit.sh --repo legal` shows no high or critical advisory.
7. The commit hooks pass; no `--no-verify`.

**The stop:** come back to you if:
- a shotleybuilder grid package (gridlite-kit, gridlite-views, the pglite adapter) breaks under Kit 3 or Vite 8 in a way that needs that package changed;
- an advisory needs `npm audit fix --force`;
- it is still red after about 2 hours.

## Todos (feature phases)

1. **Build:** resume the session doc (active, with this plan, and hub#44 added). Set `.tool-versions` to nodejs 26.14.0 and commit.
2. **Build:** `package.json` majors, as in the hub's ebf3271. Regenerate the lockfile.
3. **Build:** the Kit 3 config into `vite.config.ts`; Tailwind through `@tailwindcss/vite`; the `hooks.client.ts` import; remove `svelte.config.js` and `postcss.config.js`.
4. **Build:** fix what `npm run check`, the tests, lint and format report.
5. **Build:** `npm audit fix` for the remaining advisories.
6. **Test:** check, test:run, build, lint and format:check. Then commit the code.
7. **Verify:** the dev server on :5175 serves the admin pages against the backend. Then `drift.sh` and `audit.sh`.
8. **Close:** the session doc; push and close #220 with a comment, both on your go.

## Agents

None planned. `sertantai:summariser` may read long svelte-check output.

## Runs that write (your go)

- The push to GitHub.
- The #220 close and comment.
- `npm install` is local and approved with the plan.
- No DB write; no Docker build.

## Time box

Half a day, with the 2-hour stop.

## Verification

- In `frontend/`: `npm run check`, `npm run test:run`, `npm run lint`, `npm run format:check`, `npm run build`.
- `npm run dev`, then curl :5175 and the admin routes, with the backend's `/health` on :4003.
- `~/Desktop/sertantai-hub/devkit/drift.sh --repo legal` and `devkit/versions/audit.sh --repo legal`.
