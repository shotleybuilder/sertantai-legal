---
session: 'Devkit: session plugin, profile, agents and index'
status: pending
opened: '2026-12-01'
issues: [205]
---

# Session: Devkit: session plugin, profile, agents and index (PENDING)

## Problem

The repos' session commands have drifted. The hub serves one shared `session-start` and `session-close` (plugin `sertantai`), five shared agents, and one `session_index.py`. Each repo keeps its differences in `.claude/session-profile.md` and `session-index.conf` (#205 and its two comments). The drift check on 2026-12-01 reads PLUGIN MISSING, START DRIFT:1, CLOSE DRIFT:4, AGENTS MISSING and INDEX DRIFT. This lands before round 4, because every round 4 step session starts from these commands.

## Todo

- ⬜ Install the plugin, scope project (`claude plugin marketplace add …/devkit --scope project`, then `install sertantai@sertantai-devkit`); commit `.claude/settings.json`
- ⬜ Write `.claude/session-profile.md` (Sessions, Scope, Agents, Checks, Docs, Extras, Stack, Secrets, Agent limits, Local agents). Take it from the local `session-start.md` and `session-close.md`, nothing lost. Extras carries:
  - step sessions (plan mode, parked bugs from gh and the index, pass rule, ≤8 todos by phase);
  - the round 4 rules and the Sources sweep todo (added 2026-12-01);
  - step close 6b (fetch-only Sources failures are the closing step's own) and the four-table step report;
  - lanes, the bugs block, resume by index query, `--no-verify` only for docs and sessions
- ⬜ Delete the local `session-start.md` and `session-close.md`; point CLAUDE.md, the READMEs and the skills (`bug-raise`, step skills, WORKFLOW) at `/sertantai:session-start` and `/sertantai:session-close`; keep `deploy`, `lrt-scrape`, `github-create-issue` and both `session-definition-*`
- ⬜ Agents (decision for Jason): `summariser` moves to `sertantai:summariser`. `clerk`: ours commits and rebuilds the index, and the fleet's never touches git, so either move (the session commits, by path) or keep it as a local agent with the reason. `fixer` and `reviewer` are listed as local agents
- ⬜ Session index: copy the hub's master `session_index.py` byte-identical; `session-index.conf` with `max_lines=300`; run `--check` and fix its list (unquoted `: ` in artifacts and enables items, `depends_on` not a list, a closed session missing `closed` and `outcome`)
- ⬜ Proof: a fresh session's `/sertantai:session-start` shows the profile; the agent list shows `sertantai:*` with no plain copies of the five; `devkit/drift.sh --repo legal` shows PLUGIN, START, CLOSE, AGENTS and INDEX PASS
- ⬜ Close #205 with the commits

## Dependencies

- ⬜ `2026-12-01-devkit-git-hooks-and-housekeeping.md` first (the hub's order; its commits go through the new hooks)
