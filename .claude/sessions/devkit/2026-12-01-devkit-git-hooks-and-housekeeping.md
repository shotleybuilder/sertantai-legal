---
session: 'Devkit: shared git hooks and housekeeping'
status: closed
opened: '2026-12-01'
closed: '2026-12-01'
outcome: success
issues: [204]
summary: >
  The hub's shared light checks (no .env files, secrets or tenant names) now run in legal's pre-commit, pre-push and a new
  commit-msg hook, with the fleet's docs-only rule, and /housekeeping exists with hooks-installed; drift LIGHT, CALLS, HOOKS
  and HOUSEKEEPING PASS. Jason dropped --no-verify everywhere: docs commits now run the light checks alone.
decisions:
  - what: Never use --no-verify; docs-only commits run only the light checks
    why: tenant names in session notes were caught only at push while session commits skipped the hooks; the light checks take seconds
    result: CLAUDE.md, clerk agent, memories updated
  - what: '#204 commented with the hooks commit and kept open'
    why: its deploy and versioning comments belong to the deploy session
    result: issue comment posted
metrics:
  drift: { light: PASS, calls: PASS, hooks: PASS, housekeeping: PASS }
  proof: { tenant_refused: 3, clean_passed: 2, effect_key_stops_push: 1 }
lessons:
  - title: A hook that reads stdin must share it once saved
    detail: 'pre-push gets git''s ref lines on stdin once; the effect-key check and the light check both read them, so main() saves REFS=$(cat) and feeds each with <<< "$REFS", or the second check silently sees nothing'
    tag: tooling
  - title: Test hooks in a throwaway worktree, not the shared index
    detail: 'git worktree add --detach in the scratchpad gave a place to stage and commit fake tenant names and keys without touching the other lane''s index; hooksPath applies across worktrees'
    tag: tooling
artifacts:
  - .githooks/sertantai-light.sh
  - .githooks/sertantai-light.conf
  - .githooks/commit-msg
  - .githooks/pre-commit
  - .githooks/pre-push
  - .githooks/setup.sh
  - .claude/commands/housekeeping.md
  - CLAUDE.md
  - .claude/agents/clerk.md
depends_on:
  - lat-change-pipeline/2026-12-01-waste-water-and-climate-retrospective
enables:
  - devkit/2026-12-01-devkit-session-plugin-agents-and-index
---

# Session: Devkit: shared git hooks and housekeeping (CLOSED)

## Problem

Tenant names must never reach GitHub, but only the hub's hooks scan for them. The hub keeps one shared light-check script (`.env` files, secrets, tenant names) for every repo (#204, the hub's priority). The drift check on 2026-12-01 reads LIGHT MISSING, CALLS MISSING and HOUSEKEEPING MISSING; HOOKS passes.

## Todo

- ✅ Copy `~/Desktop/sertantai-hub/devkit/githooks/sertantai-light.sh` fresh (it has the docs-only rule, hub `c10749c`) to `.githooks/`; never edit the copy
- ✅ pre-commit: call the light script at the end of `main()`, and optionally the docs-only early exit
- ✅ pre-push: `REFS=$(cat)` at the top of `main()`; `check_effect_keys <<< "$REFS"` and the light script `pre-push <<< "$REFS"`. The effect-key check must still get its stdin
- ✅ New `.githooks/commit-msg`; `.githooks/sertantai-light.conf` with `ENV_ALLOW=(.env.development)`; `setup.sh` installs commit-msg
- ✅ Add `.claude/commands/housekeeping.md` with the required step `hooks-installed` (hub's as the example)
- ✅ Proof: a fake tenant in a file and in a commit message is refused (`SERTANTAI_TENANT_NAMES=<throwaway>`), then reverted; the effect-key hook still refuses a test id; `devkit/drift.sh --repo legal` shows LIGHT, CALLS, HOOKS and HOUSEKEEPING PASS
- ✅ #204: commented with the commit, kept open for its deploy and versioning comments (`2026-12-01-devkit-deploy-baseline-and-versioning.md`) (Jason: comment, keep open)

## Dependencies

- ✅ `~/.config/sertantai/tenant-names` exists on this machine
- ✅ None blocking. Run first: the hub marks it priority, and every later session's commits pass through it

## Result

- **The hooks** (4750865c):
  - `.githooks/sertantai-light.sh` is the hub's master, copied unedited.
  - **pre-commit** runs the light checks first. A change of only docs exits there, with the light checks alone.
  - **pre-push** saves git's ref lines once (`REFS`) for `check_effect_keys` and the light check. The effect-key check stays first and fatal.
  - A new **commit-msg** hook checks the message.
  - `sertantai-light.conf` holds `ENV_ALLOW=(.env.development)`, and `setup.sh`'s message names the new checks.
- **`/housekeeping`** is the repo's own version: sessions by lane, git, issues, ad hoc DB tables, NAS restore points, Credo `/tmp` clones, stray processes, and hooks and index (`hooksPath`, the drift check, tenant-names file, index warnings).
- **Proof** (a throwaway worktree, fake tenant `Zorblax` via `SERTANTAI_TENANT_NAMES`):
  - refused in a staged doc, a commit message and a pushed commit;
  - a clean docs change and a clean message passed;
  - a fake effect key stopped the full pre-push at its first check, so the saved stdin reaches it.
  - The commit 4750865c ran the new hooks itself and passed.
- **Drift** (`devkit/drift.sh --repo legal`): LIGHT, CALLS, HOOKS, HOUSEKEEPING PASS (from MISSING, MISSING, PASS, MISSING).

## Decisions

- **Never `--no-verify`** (Jason 2026-12-01). Every commit runs the hooks; a docs-only commit runs only the light checks (seconds), so a tenant name in a session note is caught at commit, not only at push. CLAUDE.md "Git Commit Rules", the clerk agent and the commit memories were updated to match.
- **#204: comment, keep open** for its deploy and versioning parts.

## Docs changed

- CLAUDE.md (Git Commit Rules), `.claude/agents/clerk.md`, `.githooks/setup.sh` message, new `.claude/commands/housekeeping.md`. No pipeline doc: this is tooling.
