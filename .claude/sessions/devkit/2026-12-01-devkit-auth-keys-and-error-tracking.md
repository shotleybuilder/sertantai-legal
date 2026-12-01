---
session: 'Devkit: auth keys and error tracking'
type: feature
status: closed
opened: '2026-12-01'
closed: '2026-12-01'
plan: .claude/plans/devkit-auth-keys-and-error-tracking.md
issues: [213, 211]
outcome: success
topics: [session-tokens, errors, devkit]

summary: >
  Legal now verifies sertantai-auth's tokens by kid from an ETS key map, with one
  single-flight refetch at most every 60 s, so a key rotation no longer signs users out
  (#213, ported from SIF). The fleet's error tracking is copied byte-identical and wired
  in backend and frontend, dormant until a DSN is set (#211); drift ERRORS PASS.

decisions:
  - what: "Both briefs in one session, error tracking wired but dormant"
    why: "No GlitchTip project or stack DSN until the deploy session decides whether legal deploys; wiring now makes drift ERRORS pass at no cost"
    result: "No SENTRY_DSN or VITE_SENTRY_DSN set, nothing sent; ERRORS PASS"
  - what: "Port SIF's JwksClient rather than patch legal's"
    why: "SIF's (from enforcement) already holds the kid map, refetch floor, single flight and one timer, with tests"
    result: "auth tests red 31/39 before, 39/39 after"
  - what: "Refuse act tokens alongside purpose tokens (K14)"
    why: "Same claims line in the plug; legal accepted confirmation and magic-link tokens as sessions"
    result: "Not a session token for either claim"
  - what: "Targeted tests before each commit; the full suites are the pre-push hook's"
    why: "Jason 2026-12-01: don't duplicate the hook"
    result: "Full mix test and npm test run at the push"

metrics:
  auth_tests: { before_red: 31, total: 39, after_green: 39 }
  error_tracking_backend_tests: { passed: 63, total: 63 }
  frontend_tests: { passed: 10, total: 10, svelte_check_errors: 0 }
  drift: { errors: PASS, deploy: MISSING, versions: MISSING }
  code_commits: 3

lessons:
  - title: "Fleet masters assume the hub's newer library versions"
    detail: "SIF's JwksClient uses Req 0.7's finch: timeout form and the hub imports HandleClientError from @sveltejs/kit/hooks (Kit 3); legal is on Req 0.6 and Kit 2, so the timeouts use connect_options/pool_timeout and the type comes from @sveltejs/kit. The master files themselves copy unchanged; only the wiring differs until #220's upgrades."
    tag: tooling
  - title: "Don't run the full suite by hand before a commit"
    detail: "The pre-push hook runs the full mix test and frontend suites; before a commit run only the targeted tests (Jason 2026-12-01)."
    tag: tooling

bugs: []

artifacts:
  - backend/lib/sertantai_legal/auth/jwks_client.ex
  - backend/lib/sertantai_legal_web/plugs/auth_plug.ex
  - backend/test/support/auth_helpers.ex
  - backend/test/sertantai_legal/auth/jwks_client_test.exs
  - backend/test/sertantai_legal_web/plugs/auth_plug_test.exs
  - backend/lib/sertantai/error_tracking.ex
  - backend/test/sertantai/error_tracking_test.exs
  - backend/test/sertantai_legal_web/error_reporting_test.exs
  - backend/config/config.exs
  - backend/config/runtime.exs
  - backend/config/test.exs
  - backend/lib/sertantai_legal/application.ex
  - backend/lib/sertantai_legal_web/endpoint.ex
  - backend/mix.exs
  - backend/Dockerfile
  - frontend/src/lib/errorTracking/index.ts
  - frontend/src/hooks.client.ts
  - frontend/vite.config.ts
  - frontend/package.json
  - .claude/plans/devkit-auth-keys-and-error-tracking.md
  - .claude/plans/waste-water-and-climate-switch-over.md

depends_on:
  - 2026-12-01-devkit-git-hooks-and-housekeeping.md
  - 2026-12-01-devkit-session-plugin-agents-and-index.md

enables:
  - "The deploy and versioning session (#204 deploy part, #220): a GlitchTip project and DSN turn error tracking on"
---

# Session: Devkit: auth keys and error tracking (CLOSED)

## Problem

Two devkit briefs for the backend's request path. The JWKS client (#213) keeps only the first key and ignores the token's `kid`, so an auth key rotation signs users out; the auth plug refetches on every bad signature with no floor, inside the GenServer. Legal has no error tracking (#211; drift ERRORS MISSING).
Plan: `.claude/plans/devkit-auth-keys-and-error-tracking.md` (from `~/.claude/plans/gleaming-doodling-matsumoto.md`), approved 2026-12-01. Scope (Jason 2026-12-01): both, wired but dormant: no GlitchTip project or stack DSN until the deploy session decides whether legal deploys.

## Todo

- ✅ Build: open the session doc; save the earlier Switch-over plan to `.claude/plans/waste-water-and-climate-switch-over.md`
- ✅ Build, test first: #213 JwksClient by kid and AuthPlug, ported from SIF with its tests; code commit (81f87cab; red 31/39, green 39/39; `act` refused with `purpose`, the same claims line)
- ✅ Build: #211 backend: Sentry dep, master copies, config, endpoint, application, auth plug context, request test, Dockerfile CMD; code commit (6d38ec24; Sentry 13.5 resolved with no upgrades)
- ✅ Build: #211 frontend: `@sentry/svelte@^11`, master copies, `hooks.client.ts`, `__APP_VERSION__`; code commit (e79db6b4)
- ✅ Test: targeted tests per commit; the full `mix test` and frontend tests are the pre-push hook's (Jason 2026-12-01: don't duplicate the hook); Credo diff and `npm run check` run in pre-commit
- ✅ Verify: `drift.sh --repo legal` ERRORS PASS
- ✅ Close: session doc; close #213, comment #211 (wired, dormant until deployed), on Jason's go (Jason 2026-12-01: "push, close #213, comment #211")

## Pass rule (fixed)

1. JwksClient and AuthPlug tests pass: two held keys each verify by kid; an unknown kid refetches once, a second within the floor does not; no kid is refused; a bad signature does not refetch; the test-mode boot makes no network fetch.
2. Error-tracking copies byte-identical to the masters, their tests pass; the request test shows user and org ids and no token, email or IP, and no carry-over between requests.
3. Full `mix test`, `mix compile --warnings-as-errors`, `mix format --check-formatted`, `scripts/maintenance/credo-diff.sh`, `mix ash.codegen --check`.
4. `npm run check` and `npm test`.
5. `drift.sh --repo legal` ERRORS PASS; every column that passed still passes.
6. The hooks pass on every code commit.

**The stop:** `{:sentry, "~> 13.5"}` won't resolve without upgrading Phoenix, Plug or Req (#220's work), or the port needs a change outside this repo.

## Dependencies

- ✅ `2026-12-01-devkit-git-hooks-and-housekeeping.md`
- ✅ `2026-12-01-devkit-session-plugin-agents-and-index.md`

## Parking list

None.

## Agent use

| Date | Agent | Model | Task | Tokens | Outcome |
|---|---|---|---|---|---|

## Results

- **#213 (81f87cab):** JwksClient ported from SIF (ETS kid map, single-flight refetch at most once per 60 s, one timer, 2 s timeouts); Req 0.6's `connect_options`/`pool_timeout` in place of SIF's Req 0.7 `finch:` form. Legal's admin-only mode kept (no `auth_url`: no fetch, no retry, every token refused). AuthPlug picks by kid, refuses a missing or empty kid, never refetches on a bad signature, and refuses `act` and `purpose` tokens (K14; `act` is on the same claims line, so it came along). Tests red 31/39 before, 39/39 after.
- **#211 backend (6d38ec24):** copies identical to the masters; config, runtime (prod DSN, `""` as nil), test (no DSN), LoggerHandler, per-request context clear and PlugContext, user and org IDs in the auth plug, Dockerfile CMD. Request test on `PATCH /api/laws/:id`. 63/63 across the error-tracking, auth and plug tests; `mix compile --warnings-as-errors` clean.
- **#211 frontend (e79db6b4):** copies identical; 10/10 Vitest; `npm run check` 0 errors (4 old warnings). One local difference from the hub: `HandleClientError` comes from `@sveltejs/kit` (Kit 2), not `@sveltejs/kit/hooks` (Kit 3).
- **Checks:** every commit passed the pre-commit hooks (format, compile, Credo and its ratchet, Ash codegen, effect keys, light checks). The full `mix test` and frontend suites run in the pre-push hook (Jason: not duplicated by hand), so they run at the next push.
- **Drift:** ERRORS PASS; LIGHT, CALLS, HOOKS, PLUGIN, START, CLOSE, HOUSEKEEPING, INDEX, AGENTS still PASS; DEPLOY and VERSIONS MISSING (the deploy and versioning session, #204 and #220).

## Outcome

**success.** Pass rule:
1. JwksClient and AuthPlug cases: PASS (39/39).
2. Error-tracking copies byte-identical, their tests and the request test: PASS (63/63 with auth and plug).
3. Backend checks: compile, format, Credo diff, Ash codegen PASS in pre-commit on every code commit; the full `mix test` runs in the pre-push hook at this push.
4. `npm run check` PASS (0 errors); `npm test` targeted 10/10, the full run in the pre-push hook.
5. Drift ERRORS PASS; every column that passed still passes.
6. Hooks passed on every code commit, no `--no-verify`: PASS.

Docs: none changed. The masters' wiring is documented in the hub's `devkit/errors/README.md`; legal's two version departures are in this session and in #220's baseline. No compliance follow-up (no shared table or sync touched). Knowledge: none changed here.
