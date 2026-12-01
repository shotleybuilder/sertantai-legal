---
session: 'Devkit: auth keys and error tracking'
type: feature
status: active
opened: '2026-12-01'
plan: .claude/plans/devkit-auth-keys-and-error-tracking.md
issues: [213, 211]
---

# Session: Devkit: auth keys and error tracking (ACTIVE)

## Problem

Two devkit briefs for the backend's request path. The JWKS client (#213) keeps only the first key and ignores the token's `kid`, so an auth key rotation signs users out; the auth plug refetches on every bad signature with no floor, inside the GenServer. Legal has no error tracking (#211; drift ERRORS MISSING).
Plan: `.claude/plans/devkit-auth-keys-and-error-tracking.md` (from `~/.claude/plans/gleaming-doodling-matsumoto.md`), approved 2026-12-01. Scope (Jason 2026-12-01): both, wired but dormant: no GlitchTip project or stack DSN until the deploy session decides whether legal deploys.

## Todo

- ✅ Build: open the session doc; save the earlier Switch-over plan to `.claude/plans/waste-water-and-climate-switch-over.md`
- ⬜ Build, test first: #213 JwksClient by kid and AuthPlug, ported from SIF with its tests; code commit
- ⬜ Build: #211 backend: Sentry dep, master copies, config, endpoint, application, auth plug context, request test, Dockerfile CMD; code commit
- ⬜ Build: #211 frontend: `@sentry/svelte@^11`, master copies, `hooks.client.ts`, `__APP_VERSION__`; code commit
- ⬜ Test: full `mix test`, Credo diff, `npm run check`, `npm test`
- ⬜ Verify: `drift.sh --repo legal` ERRORS PASS
- ⬜ Close: session doc; close #213, comment #211 (wired, dormant until deployed), on Jason's go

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

## Agent use

| Date | Agent | Model | Task | Tokens | Outcome |
|---|---|---|---|---|---|
