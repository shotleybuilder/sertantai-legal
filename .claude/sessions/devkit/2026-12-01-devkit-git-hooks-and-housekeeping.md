---
session: 'Devkit: shared git hooks and housekeeping'
status: pending
opened: '2026-12-01'
issues: [204]
---

# Session: Devkit: shared git hooks and housekeeping (PENDING)

## Problem

Tenant names must never reach GitHub, but only the hub's hooks scan for them. The hub keeps one shared light-check script (`.env` files, secrets, tenant names) for every repo (#204, the hub's priority). The drift check on 2026-12-01 reads LIGHT MISSING, CALLS MISSING and HOUSEKEEPING MISSING; HOOKS passes.

## Todo

- ⬜ Copy `~/Desktop/sertantai-hub/devkit/githooks/sertantai-light.sh` fresh (it has the docs-only rule, hub `c10749c`) to `.githooks/`; never edit the copy
- ⬜ pre-commit: call the light script at the end of `main()`, and optionally the docs-only early exit
- ⬜ pre-push: `REFS=$(cat)` at the top of `main()`; `check_effect_keys <<< "$REFS"` and the light script `pre-push <<< "$REFS"`. The effect-key check must still get its stdin
- ⬜ New `.githooks/commit-msg`; `.githooks/sertantai-light.conf` with `ENV_ALLOW=(.env.development)`; `setup.sh` installs commit-msg
- ⬜ Add `.claude/commands/housekeeping.md` with the required step `hooks-installed` (hub's as the example)
- ⬜ Proof: a fake tenant in a file and in a commit message is refused (`SERTANTAI_TENANT_NAMES=<throwaway>`), then reverted; the effect-key hook still refuses a test id; `devkit/drift.sh --repo legal` shows LIGHT, CALLS, HOOKS and HOUSEKEEPING PASS
- ⬜ Close #204's hook part with the commit (its deploy and versioning comments are `2026-12-01-devkit-deploy-baseline-and-versioning.md`)

## Dependencies

- ✅ `~/.config/sertantai/tenant-names` exists on this machine
- ⬜ None blocking. Run first: the hub marks it priority, and every later session's commits pass through it
