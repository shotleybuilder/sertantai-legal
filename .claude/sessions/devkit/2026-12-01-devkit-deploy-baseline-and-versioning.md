---
session: 'Devkit: deploy and versions'
type: feature
status: closed
opened: '2026-12-01'
closed: '2026-12-02'
plan: .claude/plans/devkit-deploy-and-versions.md
issues: [204, 220]
outcome: success
topics: [deploy, devkit]

summary: >
  Legal is not deployed: DEPLOY is not applicable (hub fleet.conf deploy=none roadmap=none) and the deploy scripts,
  skill and command are retired. The toolchain is pinned from .tool-versions (CI and Dockerfiles read it) and the
  backend is at the floors (Phoenix 1.8.17, Ash 3.38.1, AshPostgres 2.16.0, Req 0.7.5, JOSE 1.11.13); #204 closed,
  #220 left open for the frontend half.

decisions:
  - what: Legal is not deployed; DEPLOY not applicable (deploy=none, with roadmap=none)
    why: the stack dropped legal's prod services on 2026-11-27; reference data reaches prod by the delta sync
    result: drift DEPLOY and ROADMAP read "-"; 6 deploy scripts, a skill and a command retired
  - what: Versions split, backend here, frontend (Kit 3, Vite 8, npm audit) in its own session
    why: Kit 3 needs Vite 8, Svelte 5.57 and TypeScript 6 together, a separate risk from the backend
    result: VERSIONS BEHIND only on the 5 npm floors
  - what: Ash default_string_length_count :mixed
    why: keeps legal's pre-upgrade validation; :codepoints would change max_length checks inside an upgrade
    result: compiles, no behaviour change
  - what: AshPostgres 2.16's ash-functions v7 migration generated and applied (Jason)
    why: ash_required raises the same error text directly; no table change; compliance on v6 sees the same error
    result: ash.codegen --check clean

metrics:
  push: { commits: 12, range: "76052062..ce71d1c3", hook_wall: "2m57s" }
  targeted_tests: { passed: 323, skipped: 2 }

lessons:
  - title: A full-suite pre-push turns one slow corpus test into a blocked release
    detail: The upgrade push was refused by a single store-reading checked row timing out under load (Water Industry Act 1991, 60 s), unrelated to the upgrade. Fixed by the streamline-testing session (store tests opt-in, pre-push scoped).
    tag: tooling
  - title: Req 0.7 refuses finch options alongside connect_options
    detail: the connect timeout moves to finch conn_opts transport_opts; pool_timeout under finch.
    tag: infrastructure

artifacts:
  - .tool-versions
  - .github/workflows/ci.yml
  - .github/workflows/backend-ci.yml
  - .github/workflows/frontend-ci.yml
  - backend/Dockerfile
  - frontend/Dockerfile
  - backend/mix.exs
  - backend/config/config.exs
  - backend/lib/sertantai_legal/auth/jwks_client.ex
  - backend/priv/repo/migrations/20261201213424_upgrade_ash_functions_v7_extensions_1.exs
  - .claude/sessions/devkit/2026-12-01-devkit-frontend-kit-3-and-audit.md
  - .claude/sessions/devkit/2026-12-01-devkit-index-master-update.md

depends_on:
  - 2026-12-01-devkit-session-plugin-agents-and-index.md
  - 2026-12-01-devkit-auth-keys-and-error-tracking.md

enables:
  - 2026-12-01-devkit-frontend-kit-3-and-audit.md (closes #220)
---

# Session: Devkit: deploy and versions (CLOSED)

## Problem

Drift shows legal's DEPLOY and VERSIONS MISSING (#204's deploy and versioning comments; #220's pinned toolchain, library floors and advisories). Jason decided (2026-12-01) that legal is not deployed: the stack dropped its prod services on 2026-11-27 (sertantai-stack 5d4509b), so DEPLOY becomes not applicable (`deploy=none` in the hub's fleet.conf) and the old deploy scripts and skill retire. Versions are split (Jason): this session takes the toolchain pin, CI, Dockerfiles and the backend upgrades; the frontend's SvelteKit 3, Vite 8 and `npm audit` go to a new pending session, after which #220 closes.
Plan: `.claude/plans/devkit-deploy-and-versions.md` (from `~/.claude/plans/gleaming-doodling-matsumoto.md`), approved 2026-12-01.

## Todo

- ✅ Build: resume the session doc with the decision and the split; the hub's `fleet.conf` `deploy=none` line (Jason's go) and drift DEPLOY reads `-` (hub c854d05, with `roadmap=none`)
- ✅ Build: retire `scripts/deployment/`, the `production-deployment` skill and the `deploy` command; repoint the references; the profile's "Not deployed" line; commit (dff6a763)
- ✅ Build: toolchain — `.tool-versions`, the three workflows reading it, the four Dockerfiles; commit (6e3e7ab1)
- ✅ Build, test first: backend upgrades (phoenix, ash, ash_postgres, req, jose), `mix deps.update`; deprecations and Req 0.7 options (JwksClient to SIF's form); targeted tests, code commit (7fe84048; Ash functions v7 migration applied on Jason's go)
- ✅ Test: compile, format, Credo diff, `ash.codegen --check` (no migration), targeted tests; full suites in pre-push
- ✅ Verify: `drift.sh --repo legal` DEPLOY `-`, ERRORS PASS, VERSIONS only the npm floors left; `audit.sh --repo legal` only npm advisories (DEPLOY `-` waits on the hub line, todo 1)
- ✅ Build: pending stub "Devkit: frontend SvelteKit 3 and audit" from #220's npm lines
- ✅ Close: session doc; #204 comment and close; #220 comment (backend half), left open; on Jason's go (pushed ce71d1c3 2026-12-02)

## Pass rule (fixed)

1. Drift DEPLOY `-`; VERSIONS no toolchain need and no mix package below its floor (only npm floors left); every column that passed still passes.
2. `.tool-versions` identical to the master; CI reads it; the Dockerfiles name Elixir 1.20.5, OTP 29, node 26.
3. `mix compile --warnings-as-errors`, `mix format --check-formatted`, `scripts/maintenance/credo-diff.sh`, `mix ash.codegen --check` clean, with no new migration.
4. Targeted tests pass before each commit; the full suites in the pre-push hook.
5. No live file references `scripts/deployment/`, `production-deployment` or `/deploy` (closed and archived sessions and plans excepted).
6. Hooks pass on every commit; no `--no-verify`.

**The stop:** an Ash migration needed; Phoenix 1.8 or Req 0.7 changing a reader's or scraper's behaviour beyond an option rename; still red after ~2 hours; another repo needing a change.

## Dependencies

- ✅ `2026-12-01-devkit-session-plugin-agents-and-index.md`
- ✅ `2026-12-01-devkit-auth-keys-and-error-tracking.md`

## Parking list

- Devkit: index-master-update — the hub's `session_index.py` master changed (e34bf73, reads `.claude/versions` roadmaps); drift INDEX DRIFT. → pending session `devkit/2026-12-01-devkit-index-master-update.md`.
- Devkit: roadmap — drift's new ROADMAP column (59fb50b) asks for `.claude/versions/vX.Y.md`; whether a not-deployed, unversioned app needs one is the hub's call (ask with the `fleet.conf` line). Done: `roadmap=none` with `deploy=none` (hub c854d05, Jason).
- Devkit: streamline testing — the push of the upgrades was refused by one store-reading checked-row timeout (Water Industry Act 1991, 60 s); pre-push runs everything regardless of what changed. Done: `devkit/2026-12-01-devkit-streamline-testing.md` (closed 2026-12-02).

## Agent use

| Date | Agent | Model | Task | Tokens | Outcome |
|---|---|---|---|---|---|

## Decision 1: Ash string length count (2026-12-01)

Ash 3.38 refuses to compile without `default_string_length_count`. Chosen `:mixed` (enforcement's), which keeps legal's pre-upgrade validation; `:codepoints` (hub, compliance) would change `max_length` checks, which the plan's stop keeps out of an upgrade.

## Decision 2: Ash functions v7 migration (Jason 2026-12-01: generate and apply)

AshPostgres 2.16 generates `20261201213424_upgrade_ash_functions_v7_extensions_1.exs`: `ash_required` raises `'ash_error: %'` directly instead of through `ash_raise_error`, which raised the same text. No table changes; compliance (AshPostgres 2.13, v6, same DB) sees the same error. Applied with `mix ash_postgres.migrate` (nothing else pending). Rollback: recreate the v6 body (`IF value IS NULL THEN RETURN ash_raise_error(payload, value); END IF; RETURN value;`, plpgsql, STABLE, `SET search_path TO ''`).

## Results

- **Deploy retired (dff6a763):** `scripts/deployment/` (6 files), the `production-deployment` skill and `/deploy`; README's Deployment section now says not deployed; `lat-parse-session` 9a points migration parity at compliance's deploy; three skills' links dropped; the profile's Stack says not deployed. No live reference left (grep).
- **Toolchain (6e3e7ab1):** `.tool-versions` identical to the master; the three workflows read it (`version-type: strict`, `node-version-file`), with `.tool-versions` added to the CI path triggers and the dialyzer key; `backend/Dockerfile` `elixir:1.20.5-otp-29-alpine` / `alpine:3.24` (the fleet's pair), `frontend/Dockerfile` `node:26-alpine`, both `Dockerfile.dev` likewise.
- **Backend (7fe84048):** Phoenix 1.8.17, Ash 3.38.1, AshPostgres 2.16.0, Req 0.7.5, JOSE 1.11.13 (plus ecto_sql, postgrex, bandit, plug, finch, spark, igniter …). `mix compile --force --warnings-as-errors` clean (757 files), format clean, Credo diff no new issues, `ash.codegen --check` clean after Decision 2. Req 0.7: only the JwksClient used a deprecated option (`pool_timeout`), now under `finch:`. Targeted tests 323 passed, 2 skipped (auth, web, error tracking, the legislation.gov.uk client and scraper tests). `mix phx.server` boots on Bandit 1.15, `/health` and `/health/detailed` 200.
- **Drift:** DEPLOY MISSING until the hub's `fleet.conf` line; ERRORS PASS; VERSIONS BEHIND:5, the npm floors only (the frontend session); INDEX DRIFT and ROADMAP MISSING are new hub columns (parking list). `audit.sh`: mix clean; npm 8 high or critical (the frontend session).

## Outcome

Pushed 2026-12-02 (76052062..ce71d1c3, the pre-push hook's every check passed). #204 closed with a comment; #220 commented (backend half), open for the frontend session.

1. PASS — drift DEPLOY `-` (and ROADMAP `-`); VERSIONS only the 5 npm floors; ERRORS PASS.
2. PASS — `.tool-versions` identical to the master; CI reads it; Dockerfiles Elixir 1.20.5 / OTP 29 / node 26.
3. PASS — compile `--warnings-as-errors`, format, Credo diff, `ash.codegen --check` clean (after Decision 2, Jason's go).
4. PASS — targeted tests before each commit; the full suites in the pre-push hook.
5. PASS — no live reference to the retired deploy paths.
6. PASS — hooks on every commit, no `--no-verify`.

Docs changed: README (Deployment), CLAUDE.md untouched for deploy (it already said local only), the profile's Stack, three skills' links. Knowledge: deploy — legal is `deploy=none roadmap=none` (for a hub session to note).

