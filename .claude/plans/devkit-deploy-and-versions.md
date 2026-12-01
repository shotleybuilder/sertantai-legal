# Plan: Devkit: deploy and versions (legal)

**Type:** feature. **Session:** resume `.claude/sessions/devkit/2026-12-01-devkit-deploy-baseline-and-versioning.md` (pending). Retitle it "Devkit: deploy and versions"; the file name stays. **Issues:** #204 (its deploy part), #220.

## Context

The drift check shows legal's DEPLOY and VERSIONS columns MISSING. Two hub briefs ask for them:
- **#204 deploy part:** the fleet deploy baseline and versioning.
- **#220:** the pinned toolchain, the library floors and the advisories.

The session's first todo was a decision. **Jason decided on 2026-12-01: legal is not deployed.** The evidence: the stack removed legal's prod services on 2026-11-27 (sertantai-stack 5d4509b, "legal is a local app"), and legal's deploy scripts were last changed in February.

So DEPLOY becomes not applicable: `deploy=none` for legal in the hub's `devkit/fleet.conf`, which is how the stack is marked. The old deploy scripts and the deploy skill retire.

**Versions are split (Jason):**
- **This session:**
  - the toolchain pin, CI and the Dockerfiles;
  - the small bumps;
  - the backend major upgrades: Phoenix 1.8, Ash 3.38, AshPostgres 2.16, Req 0.7 and JOSE.
- **A new pending session:** the frontend's SvelteKit 3, Vite 8, Svelte 5.57 and TypeScript 6, plus `npm audit`. That is what clears the high and critical advisories.
- **#220** closes after the second session.

**Aim:** legal reads DEPLOY not applicable and builds on the fleet's pinned toolchain, with its backend libraries at or above the floors. The frontend half is set up as its own session.

## Scope

- **In: deploy retired.**
  - `scripts/deployment/`, all 6 files: `build-backend.sh`, `build-frontend.sh`, `push-*.sh`, `deploy-prod.sh` and `README.md`.
  - `.claude/skills/production-deployment/` and `.claude/commands/deploy.md`.
  - The references to them:
    - `README.md:228-229`;
    - `.claude/skills/lat-parse-session/SKILL.md:669-671, 803`;
    - `.claude/skills/lrt-scrape-session/SKILL.md:531`;
    - `.claude/skills/prod-data-sync/SKILL.md:286`.
  - `prod-data-sync` itself stays. It pushes reference data to compliance's prod, which is not a deploy of legal.
- **In: toolchain.**
  - `.tool-versions`: a byte-identical copy of the hub's `devkit/versions/.tool-versions` (erlang 29.1.3, elixir 1.20.5-otp-29, nodejs 26.13.1). This is what runs locally already.
  - `.github/workflows/{ci,backend-ci,frontend-ci}.yml`:
    - setup-beam reads `version-file: .tool-versions` with `version-type: strict`;
    - setup-node reads `node-version-file: .tool-versions`;
    - the literal `ELIXIR_VERSION`, `OTP_VERSION` and `"20"` are dropped (enforcement's workflows are the example);
    - the dialyzer cache key hashes `.tool-versions` instead.
  - `backend/Dockerfile` stays, because ERRORS reads its `unset SENTRY_DSN`. Its builder becomes `elixir:1.20.5-otp-29-alpine`, and its runtime `alpine:` matches that image's Alpine.
  - `frontend/Dockerfile` moves to `node:26-alpine`.
  - `backend/Dockerfile.dev` and `frontend/Dockerfile.dev` move to the same versions, so the dev compose does not lag.
- **In: backend libraries** (`backend/mix.exs` and `mix.lock`):
  - phoenix `~> 1.8.17`, ash `~> 3.38`, ash_postgres `~> 2.16`, req `~> 0.7.5`, jose `~> 1.11.13`;
  - whatever follows from those through `mix deps.update` (ash_phoenix, phoenix_live_view, igniter and the rest).
  - Code changes go only where the upgrade forces them: deprecations under `--warnings-as-errors`, and Req 0.7's option changes in the 7 Req callers (the JwksClient's timeouts go back to SIF's Req 0.7 form).
- **In: the paperwork.**
  - `.claude/session-profile.md` Stack: "Not deployed (deploy=none in the hub's fleet.conf, Jason 2026-12-01)".
  - CLAUDE.md: point the Quick Reference and Related Projects at that note, if they still name deploying.
  - A pending stub, `.claude/sessions/devkit/2026-12-01-devkit-frontend-kit-3-and-audit.md`.
- **Out:**
  - the frontend major upgrades and `npm audit fix` (the stub's work);
  - `release.sh` and `CHANGELOG.md`, because versioning is part of DEPLOY, which is now not applicable;
  - GlitchTip setup, since error tracking stays dormant;
  - any DB write.
- **Cross-repo:**
  - **the hub:** one line in `devkit/fleet.conf`, `legal sertantai-legal deploy=none`, committed by path in the hub (Jason's go);
  - **compliance:** none (no shared table touched);
  - **fractalaw:** none, though the Zenoh listener runs in the upgraded Phoenix and its tests cover it.

## Pass rule (fixed)

1. `drift.sh --repo legal` shows DEPLOY `-` (not applicable). VERSIONS shows no toolchain need and no mix package below its floor; only the npm floors remain, left for the frontend session. Every column that passed before still passes.
2. `.tool-versions` is identical to the master. CI reads it. The Dockerfiles name Elixir 1.20.5, OTP 29 and node 26.
3. `mix compile --warnings-as-errors`, `mix format --check-formatted`, `scripts/maintenance/credo-diff.sh` and `mix ash.codegen --check` are clean. `mix ash.codegen --check` must show **no new migration**, which is the stop if it does.
4. The targeted tests pass before each commit: auth, error tracking, the Req callers' tests, the endpoint and router. The pre-push hook runs the full backend and frontend suites.
5. No file still references `scripts/deployment/`, `production-deployment` or `/deploy` (by grep). The exceptions are closed and archived session docs and plans, which are history.
6. The hooks pass on every commit, with no `--no-verify`.

**The stop:** go back to Jason if:
- the upgrade needs an Ash migration (a resource snapshot change), since generating and applying one is a DB-schema decision;
- Phoenix 1.8 or Req 0.7 forces a change to how a reader or scraper behaves, beyond renaming an option;
- the upgrades are still red after about 2 hours of fixes;
- an upgrade needs another repo changed.

## Todos (feature phases)

1. **Build:** resume the session doc with the decision and the split recorded. Make the hub's `fleet.conf` `deploy=none` line (Jason's go) and check that drift DEPLOY reads `-`.
2. **Build:** retire `scripts/deployment/`, the `production-deployment` skill and the `deploy` command, and repoint their references. Add the profile's "Not deployed" line. Commit (docs and scripts).
3. **Build:** the toolchain: `.tool-versions`, the three workflows reading it, and the four Dockerfiles. Commit.
4. **Build, test first:** the backend upgrades: phoenix, ash, ash_postgres, req and jose in `mix.exs`, then `mix deps.update`. Fix the deprecations and Req 0.7 options; the JwksClient goes back to SIF's form. Targeted tests, then a code commit.
5. **Test:** compile, format, Credo diff, `ash.codegen --check` (no migration), and the targeted tests. The full suites run in the pre-push hook.
6. **Verify:** `drift.sh --repo legal`: DEPLOY `-`, ERRORS PASS, VERSIONS with only the npm floors left. Also `devkit/versions/audit.sh --repo legal`: only npm advisories remain.
7. **Build:** the pending stub "Devkit: frontend SvelteKit 3 and audit", with its problem and draft todos from #220's npm lines.
8. **Close:** the session doc. On #204, comment that the hooks are done, deploy is not applicable, and the hub has `fleet.conf` `deploy=none`, then close it. On #220, comment on the backend half and leave it open for the frontend session. Each on Jason's go.

## Agents

None planned. `sertantai:summariser` may read a long compile or test output.

## Runs that write (each needs Jason's go)

- The hub `fleet.conf` commit (another repo).
- `mix deps.update` and `mix deps.get` change `mix.lock`. They are local, and they are approved with this plan.
- The push to GitHub, and the #204 and #220 comments and close.
- No DB write. No migration (that is the stop). No Docker build or push.

## Time box

Most of a day. The backend upgrades are the unknown, and the 2-hour stop covers them.

## Verification

1. `cd backend && mix deps.get && mix compile --warnings-as-errors && mix ash.codegen --check`.
2. `mix test test/sertantai_legal/auth test/sertantai_legal_web test/sertantai/error_tracking_test.exs`, plus the test files of the Req callers (found by grep).
3. `mix phx.server` boots, and `curl localhost:4003/health` returns OK.
4. `~/Desktop/sertantai-hub/devkit/drift.sh --repo legal` and `devkit/versions/audit.sh --repo legal`.
5. Grep for the retired paths.
