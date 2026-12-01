---
session: 'Devkit: deploy and versions'
type: feature
status: active
opened: '2026-12-01'
plan: .claude/plans/devkit-deploy-and-versions.md
issues: [204, 220]
---

# Session: Devkit: deploy and versions (ACTIVE)

## Problem

Drift shows legal's DEPLOY and VERSIONS MISSING (#204's deploy and versioning comments; #220's pinned toolchain, library floors and advisories). Jason decided (2026-12-01) that legal is not deployed: the stack dropped its prod services on 2026-11-27 (sertantai-stack 5d4509b), so DEPLOY becomes not applicable (`deploy=none` in the hub's fleet.conf) and the old deploy scripts and skill retire. Versions are split (Jason): this session takes the toolchain pin, CI, Dockerfiles and the backend upgrades; the frontend's SvelteKit 3, Vite 8 and `npm audit` go to a new pending session, after which #220 closes.
Plan: `.claude/plans/devkit-deploy-and-versions.md` (from `~/.claude/plans/gleaming-doodling-matsumoto.md`), approved 2026-12-01.

## Todo

- ⬜ Build: resume the session doc with the decision and the split; the hub's `fleet.conf` `deploy=none` line (Jason's go) and drift DEPLOY reads `-`
- ⬜ Build: retire `scripts/deployment/`, the `production-deployment` skill and the `deploy` command; repoint the references; the profile's "Not deployed" line; commit
- ⬜ Build: toolchain — `.tool-versions`, the three workflows reading it, the four Dockerfiles; commit
- ⬜ Build, test first: backend upgrades (phoenix, ash, ash_postgres, req, jose), `mix deps.update`; deprecations and Req 0.7 options (JwksClient to SIF's form); targeted tests, code commit
- ⬜ Test: compile, format, Credo diff, `ash.codegen --check` (no migration), targeted tests; full suites in pre-push
- ⬜ Verify: `drift.sh --repo legal` DEPLOY `-`, ERRORS PASS, VERSIONS only the npm floors left; `audit.sh --repo legal` only npm advisories
- ⬜ Build: pending stub "Devkit: frontend SvelteKit 3 and audit" from #220's npm lines
- ⬜ Close: session doc; #204 comment and close; #220 comment (backend half), left open; on Jason's go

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

## Agent use

| Date | Agent | Model | Task | Tokens | Outcome |
|---|---|---|---|---|---|
