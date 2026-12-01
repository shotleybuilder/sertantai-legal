# Plan: Devkit: auth keys and error tracking

**Type:** feature. **Session:** `.claude/sessions/devkit/2026-12-01-devkit-auth-keys-and-error-tracking.md` (pending, resumed). **Issues:** #213, #211.

## Context

The hub raised two devkit briefs for legal's backend request path:
- **#213 (auth's security audit, Finding 9).** `backend/lib/sertantai_legal/auth/jwks_client.ex` keeps only the first JWKS key (`"keys" => [key | _]`) and ignores the token's `kid`. In a key rotation, users are signed out. `auth_plug.ex` calls `JwksClient.refresh_sync()` on every bad signature, with no floor, and the fetch runs inside the GenServer.
- **#211.** Legal has no error tracking; drift ERRORS is MISSING.

**Scope decided (Jason 2026-12-01): both, wired but dormant.** The error tracking is copied and wired, so ERRORS passes. With no DSN set, nothing is sent. The GlitchTip project and the stack DSN wait for the deploy session's answer on whether legal deploys.

**Aim:** legal verifies auth's tokens by `kid` through a rotation, without a refetch storm. Its errors are ready to report, scrubbed, once a DSN is set.

## Scope

- **In:**
  - `backend/lib/sertantai_legal/auth/jwks_client.ex`;
  - `backend/lib/sertantai_legal_web/plugs/auth_plug.ex`;
  - `backend/test/support/auth_helpers.ex` (test tokens carry the kid);
  - `backend/test/sertantai_legal/auth/jwks_client_test.exs` and `backend/test/sertantai_legal_web/plugs/auth_plug_test.exs`;
  - `backend/config/{config,runtime,test}.exs`;
  - `backend/mix.exs` and `mix.lock` (`{:sentry, "~> 13.5"}`, plus `{:bypass, "~> 2.1", only: :test}`);
  - `backend/lib/sertantai/error_tracking.ex` and its test, byte-identical copies;
  - `endpoint.ex` and `application.ex`;
  - a request test, `backend/test/sertantai_legal_web/error_reporting_test.exs`, after the hub's;
  - `backend/Dockerfile` (the CMD only);
  - in `frontend/`:
    - `src/lib/errorTracking/index.ts` and its test (copies);
    - `src/hooks.client.ts` (new);
    - `vite.config.ts` and `app.d.ts` (`__APP_VERSION__`);
    - `package.json` and its lock (`@sentry/svelte@^11`).
- **Out:**
  - #220's version upgrades (Elixir and OTP, Phoenix, Ash, Vite, `npm audit`): the deploy and versioning session's;
  - source maps;
  - `glitchtip.sh setup legal`;
  - the stack's DSN line;
  - the `purpose` check on session tokens (K14), unless the SIF port carries it as a one-line refusal. If it does, it comes along and is named in the session.
- **Cross-repo:**
  - none written;
  - auth's JWKS (`:4000/.well-known/jwks.json`) is read as today;
  - compliance is untouched, because the dev DB is not written.

## How (reuse, not new code)

- **JwksClient:** port SIF's `backend/lib/sertantai_sif/auth/jwks_client.ex` (commit `04255fd`, itself ported from enforcement), renamed to `SertantaiLegal`:
  - an ETS kid→key map, so a held kid never waits on a fetch;
  - an unknown kid refetches once, single-flight through the process, at most once per 60 s, then fails closed;
  - one timer chain;
  - 2 s connect, pool and receive timeouts;
  - the log line "JWKS fetched: N key(s)".
  - Legal keeps its degraded mode with no `auth_url` (admin-only), its `test_mode`, its `jwks_req_plug` `Req.Test` stub (already in `config/test.exs`), and `set_test_key` (now per kid).
- **AuthPlug:**
  - SIF's: read the kid from the token header, pick the key by kid, refuse a token with no kid, and no refetch on a bad signature;
  - legal's claims and assigns stay as they are;
  - add `Sentry.Context.set_user_context(%{id: user_id})` and the `organization_id` tag, never the email.
- **Tests:** SIF's `jwks_client_test.exs` and its K5–K15 cases in `auth_plug_test.exs`, ported. `auth_helpers.ex` signs with auth's kid in the header.
- **Error tracking:** the masters in `~/Desktop/sertantai-hub/devkit/errors/`, wired as its `README.md` says, with the hub's `backend/` and `frontend/` as the example:
  - `config :sentry` with `before_send` and `release`, and no `oban` integration unless legal runs Oban;
  - `runtime.exs` takes `SENTRY_DSN` and treats `""` as nil;
  - `test.exs` sets `dsn: nil, test_mode: true`;
  - `LoggerHandler` with rate limits;
  - a clear-context plug, then `Sentry.PlugContext`, after `Plug.Parsers`;
  - the Dockerfile CMD starts `[ -n "${SENTRY_DSN:-}" ] || unset SENTRY_DSN;`.

## Pass rule (fixed)

1. The JwksClient and AuthPlug tests pass, including:
   - two held keys, where a token from each verifies by its kid;
   - an unknown kid refetches once, and a second within the floor does not;
   - a token with no kid is refused;
   - a bad signature does not refetch;
   - the boot in test mode makes no network fetch.
2. The error-tracking copies are byte-identical to the masters, and their tests pass. The request test shows a report carries the user and org ids and no token, email or IP, and that the next request carries no earlier user.
3. `mix test` (full suite), `mix compile --warnings-as-errors`, `mix format --check-formatted`, `scripts/maintenance/credo-diff.sh` clean, and `mix ash.codegen --check`.
4. In `frontend/`, `npm run check` and `npm test` pass.
5. `~/Desktop/sertantai-hub/devkit/drift.sh --repo legal` shows ERRORS PASS. Every column that passed today still passes.
6. The hooks pass on every code commit; no `--no-verify`.

**The stop:** go back to Jason if:
- `{:sentry, "~> 13.5"}` will not resolve against legal's locked Phoenix 1.7, Plug or Req without upgrading them (that is #220's work);
- or the port needs a change to auth or to another repo.

## Todos (feature phases)

1. **Build:** open the session doc. Save the earlier Switch-over plan (this file's previous content, kept in the scratchpad) to `.claude/plans/waste-water-and-climate-switch-over.md`.
2. **Build, test first:** #213, JwksClient by kid and AuthPlug, ported from SIF with its tests; then a code commit.
3. **Build:** #211 backend, with the Sentry dep, the master copies, the config, endpoint, application and the auth plug's context, the request test and the Dockerfile CMD; then a code commit.
4. **Build:** #211 frontend, with `@sentry/svelte@^11`, the master copies, `hooks.client.ts` and `__APP_VERSION__`; then a code commit.
5. **Test:** the full `mix test`, Credo diff, `npm run check` and `npm test`.
6. **Verify:** `drift.sh --repo legal` shows ERRORS PASS.
7. **Close:** the session doc, then close #213; on #211, comment that legal is wired but dormant until it is deployed. Both on Jason's go.

## Agents

None planned. `sertantai:summariser` may read a long `mix test` output.

## Runs that write (each needs Jason's go)

- `mix deps.get` and `npm install` change the lock files. They are local, approved with this plan, and committed.
- Closing #213 and commenting on #211: Jason's go.
- A push: Jason's go.
- No DB writes, no GlitchTip setup, no stack change.

## Time box

Half a day.

## Verification

1. The targeted tests: `mix test test/sertantai_legal/auth test/sertantai_legal_web/plugs test/sertantai/error_tracking_test.exs test/sertantai_legal_web/error_reporting_test.exs`.
2. The full suite.
3. With the dev server up and auth running locally (if Jason runs it), an authenticated admin page still loads. If not, the plug tests stand.
4. `drift.sh --repo legal`.
