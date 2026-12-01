---
session: 'Devkit: auth keys and error tracking'
status: pending
opened: '2026-12-01'
issues: [213, 211]
---

# Session: Devkit: auth keys and error tracking (PENDING)

## Problem

Two runtime fixes from the hub, for the backend's request path:
- **The JWKS client (#213, auth's security audit, Finding 9).** `backend/lib/sertantai_legal/auth/jwks_client.ex` keeps only the first key and ignores the token's `kid`, so an auth key rotation signs users out. `auth_plug.ex` refetches on every bad signature with no floor, inside the GenServer.
- **Error tracking (#211).** Legal has none. The fleet reports to GlitchTip from shared masters, pseudonymously (user id and org tag only).

The drift check reads ERRORS MISSING.

## Todo

- ⬜ #213, tests first: a map of all keys picked by `kid`; refetch only on an unknown kid, single-flight, with a floor (about 30 s), outside the GenServer call path; connect, receive and pool timeouts. Port enforcement's `jwks_client.ex` and SIF's `04255fd` tests (K5–K15). In tests: `test_mode: true` and a `Req.Test` stub, so the boot does not fetch over the network
- ⬜ #211 backend: copy `devkit/errors/error_tracking.ex` and its test byte-identical; `Sentry.PlugContext` in `endpoint.ex` after a per-request `Sentry.Context.clear_all()`; `Sentry.LoggerHandler` in `start/2`; the Dockerfile CMD unsets an empty `SENTRY_DSN`
- ⬜ #211 frontend: copy `index.ts` and its test; `npm install @sentry/svelte@^11`; `hooks.client.ts` calls `initErrorTracking()` and `captureError`; `__APP_VERSION__` in `vite.config.ts`
- ⬜ `mix test`, `npm test`, Credo diff; the hooks run on each code commit
- ⬜ Outside this repo, on Jason's go: the hub runs `devkit/errors/glitchtip.sh setup legal`; a sertantai-stack session passes `SENTRY_DSN=${SERTANTAI_LEGAL_SENTRY_DSN:-}`
- ⬜ Proof: `devkit/drift.sh --repo legal` shows ERRORS PASS; close #213 and #211

## Dependencies

- ⬜ `2026-12-01-devkit-git-hooks-and-housekeeping.md` (hooks in place first)
- Note: CLAUDE.md calls legal "local only, not deployed". The JWKS fix matters wherever the backend serves authenticated pages; error tracking pays only where it runs deployed. Confirm the scope with Jason at the plan
